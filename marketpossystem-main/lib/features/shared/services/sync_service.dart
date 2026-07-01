import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../data/local_database.dart';
import 'sync_api_client.dart';

/// Drives offline-first replication of the local outbox to the server.
///
/// Triggers (plan §10, Q5): a ~3 s debounce after writes ([kick]), an immediate
/// flush on the offline→online transition, and an exponential-backoff retry
/// after a transient failure. There is intentionally no always-on periodic
/// timer: when the till is unpaired (e.g. in tests) the service schedules no
/// timers at all.
class SyncService extends ChangeNotifier {
  SyncService({
    Connectivity? connectivity,
    LocalDatabase? database,
    SyncApiClient? api,
    this.batchSize = 200,
  }) : _connectivity = connectivity ?? Connectivity(),
       _db = database ?? LocalDatabase.instance,
       _api = api ?? SyncApiClient();

  final Connectivity _connectivity;
  final LocalDatabase _db;
  final SyncApiClient _api;
  final int batchSize;

  static const Duration debounce = Duration(seconds: 3);
  static const Duration maxBackoff = Duration(minutes: 5);

  StreamSubscription<List<ConnectivityResult>>? _connSub;
  Timer? _debounceTimer;
  Timer? _retryTimer;
  Duration _backoff = Duration.zero;

  // Loaded from SyncState once paired.
  String? _baseUrl;
  String? _deviceId;
  String? _token;

  bool isOnline = false;
  bool isSyncing = false;
  bool isPaired = false;
  int pendingCount = 0;
  DateTime? lastSyncAt;
  String? lastError;

  /// Begins observing connectivity and loads pairing state. Fully defensive —
  /// a missing connectivity platform implementation must never throw.
  Future<void> start() async {
    await loadState();
    try {
      _applyConnectivity(await _connectivity.checkConnectivity());
      _connSub = _connectivity.onConnectivityChanged.listen(_applyConnectivity);
    } catch (_) {
      isOnline = false;
    }
    await refreshPending();
    unawaited(flush());
  }

  /// Reads pairing + cursor from the local DB into memory.
  Future<void> loadState() async {
    try {
      final state = await _db.readSyncState();
      _baseUrl = state?['server_base_url'] as String?;
      _deviceId = state?['device_id'] as String?;
      _token = state?['device_token'] as String?;
      isPaired = _token != null && _baseUrl != null && _deviceId != null;
      lastSyncAt = DateTime.tryParse((state?['last_sync_at'] as String?) ?? '');
    } catch (_) {
      isPaired = false;
    }
    notifyListeners();
  }

  /// Binds this till to a market using a pairing code from the dashboard, seeds
  /// the first-pair backfill, then pushes everything up.
  Future<bool> pair({
    required String baseUrl,
    required String pairingCode,
  }) async {
    try {
      final result = await _api.pair(baseUrl: baseUrl, pairingCode: pairingCode);
      await _db.savePairing(
        serverBaseUrl: baseUrl,
        marketId: result.marketId,
        deviceId: result.deviceId,
        deviceToken: result.deviceToken,
      );
      await _db.seedOutboxBackfill();
      _baseUrl = baseUrl;
      _deviceId = result.deviceId;
      _token = result.deviceToken;
      isPaired = true;
      lastError = null;
      notifyListeners();
      await flush();
      return true;
    } on SyncException catch (e) {
      lastError = e.message;
      notifyListeners();
      return false;
    }
  }

  void _applyConnectivity(List<ConnectivityResult> results) {
    final online = results.any((r) => r != ConnectivityResult.none);
    final reconnected = online && !isOnline;
    isOnline = online;
    notifyListeners();
    if (reconnected) unawaited(flush());
  }

  /// Call after any local mutation; coalesces a flush after [debounce].
  /// No-op (no timer) when unpaired.
  void kick() {
    if (!isPaired) return;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounce, () => unawaited(flush()));
  }

  Future<void> refreshPending() async {
    try {
      pendingCount = await _db.pendingOutboxCount();
    } catch (_) {
      pendingCount = 0;
    }
    notifyListeners();
  }

  /// Drains the outbox to the server in ordered batches (plan §5.3).
  Future<void> flush() async {
    await refreshPending();
    if (!isPaired || !isOnline || isSyncing || pendingCount == 0) return;
    _retryTimer?.cancel();
    isSyncing = true;
    lastError = null;
    notifyListeners();
    try {
      while (true) {
        final batch = await _db.pendingOutbox(limit: batchSize);
        if (batch.isEmpty) break;
        final result = await _api.push(
          baseUrl: _baseUrl!,
          deviceToken: _token!,
          deviceId: _deviceId!,
          events: batch.map(_toEnvelope).toList(),
        );
        final accepted = result.acceptedThroughSeq;
        final firstSeq = batch.first['seq'] as int;
        final lastSeq = batch.last['seq'] as int;
        if (accepted >= firstSeq) {
          await _db.markOutboxSyncedThrough(accepted);
          await _db.updateSyncCursor(accepted);
          await _db.pruneSyncedOutbox();
        }
        if (accepted < lastSeq) {
          // Server stopped early (poison event / partial accept). Don't spin.
          if (accepted < firstSeq) {
            lastError = 'sync stalled at seq $firstSeq';
          }
          break;
        }
      }
      lastSyncAt = DateTime.now();
      _backoff = Duration.zero;
    } on SyncAuthException {
      // Token revoked — drop pairing and stop until re-paired.
      lastError = 'device unpaired by server';
      await _unpair();
    } on SyncException catch (e) {
      lastError = e.message;
      _scheduleRetry();
    } finally {
      isSyncing = false;
      await refreshPending();
    }
  }

  Map<String, Object?> _toEnvelope(Map<String, Object?> row) {
    final payload = row['payload'] as String?;
    return {
      'seq': row['seq'],
      'entity': row['entity'],
      'op': row['op'],
      'client_id': row['client_id'],
      'occurred_at': row['occurred_at'],
      'payload': payload == null ? null : jsonDecodeOrNull(payload),
    };
  }

  void _scheduleRetry() {
    _backoff = _backoff == Duration.zero
        ? const Duration(seconds: 5)
        : Duration(
            milliseconds: (_backoff.inMilliseconds * 2).clamp(
              0,
              maxBackoff.inMilliseconds,
            ),
          );
    _retryTimer?.cancel();
    _retryTimer = Timer(_backoff, () => unawaited(flush()));
  }

  /// Disconnects this till from the cloud (user-initiated). Pending events are
  /// preserved locally and will upload again if the till is re-paired.
  Future<void> unpair() => _unpair();

  Future<void> _unpair() async {
    _retryTimer?.cancel();
    _debounceTimer?.cancel();
    _baseUrl = null;
    _deviceId = null;
    _token = null;
    isPaired = false;
    try {
      await _db.clearPairing();
    } catch (_) {
      /* ignore */
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _debounceTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }
}

/// Tolerant JSON decode used when re-hydrating an outbox payload for the wire.
Object? jsonDecodeOrNull(String source) {
  try {
    return jsonDecode(source);
  } catch (_) {
    return null;
  }
}
