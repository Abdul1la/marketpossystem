import 'dart:convert';

import 'package:http/http.dart' as http;

/// Result of a successful device pairing.
class PairResult {
  PairResult({
    required this.marketId,
    required this.deviceId,
    required this.deviceToken,
  });

  final int marketId;
  final String deviceId;
  final String deviceToken;
}

/// Result of a successful push: the highest contiguous event seq the server
/// applied (plan §5.2).
class PushResult {
  PushResult({required this.acceptedThroughSeq});
  final int acceptedThroughSeq;
}

/// Base class for sync transport failures.
class SyncException implements Exception {
  SyncException(this.message);
  final String message;
  @override
  String toString() => 'SyncException: $message';
}

/// 401 — the device token is invalid/revoked. The caller should unpair.
class SyncAuthException extends SyncException {
  SyncAuthException() : super('device token rejected (401)');
}

/// 5xx or network failure — transient, the caller should back off and retry.
class SyncTransientException extends SyncException {
  SyncTransientException(super.message);
}

/// Thin HTTP client for the sync API. Stateless; the [http.Client] is injected
/// so tests can supply a fake (see `package:http/testing.dart`'s MockClient).
class SyncApiClient {
  SyncApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const String pairPath = '/api/v1/auth/pair';
  static const String pushPath = '/api/v1/sync/push';

  Uri _uri(String baseUrl, String path) {
    final trimmed = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$trimmed$path');
  }

  Future<PairResult> pair({
    required String baseUrl,
    required String pairingCode,
  }) async {
    final http.Response resp;
    try {
      resp = await _client.post(
        _uri(baseUrl, pairPath),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'pairing_code': pairingCode}),
      );
    } catch (e) {
      throw SyncTransientException('network error during pair: $e');
    }
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, Object?>;
      return PairResult(
        marketId: (data['market_id'] as num).toInt(),
        deviceId: data['device_id'] as String,
        deviceToken: data['device_token'] as String,
      );
    }
    if (resp.statusCode >= 500) {
      throw SyncTransientException('pair failed (${resp.statusCode})');
    }
    throw SyncException('pairing rejected (${resp.statusCode}): ${resp.body}');
  }

  Future<PushResult> push({
    required String baseUrl,
    required String deviceToken,
    required String deviceId,
    required List<Map<String, Object?>> events,
  }) async {
    final http.Response resp;
    try {
      resp = await _client.post(
        _uri(baseUrl, pushPath),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $deviceToken',
        },
        body: jsonEncode({'device_id': deviceId, 'events': events}),
      );
    } catch (e) {
      throw SyncTransientException('network error during push: $e');
    }
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, Object?>;
      return PushResult(
        acceptedThroughSeq: (data['accepted_through_seq'] as num).toInt(),
      );
    }
    if (resp.statusCode == 401) throw SyncAuthException();
    if (resp.statusCode >= 500) {
      throw SyncTransientException('push failed (${resp.statusCode})');
    }
    throw SyncException('push rejected (${resp.statusCode}): ${resp.body}');
  }

  void close() => _client.close();
}
