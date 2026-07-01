import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:market_pos_system/features/shared/data/local_database.dart';
import 'package:market_pos_system/features/shared/models/entities.dart';
import 'package:market_pos_system/features/shared/services/sync_api_client.dart';
import 'package:market_pos_system/features/shared/services/sync_service.dart';
import 'package:market_pos_system/features/shared/state/mock_store.dart';

LocalDatabase get _db => LocalDatabase.instance;

const _baseUrl = 'https://server.test';

int _maxSeq(http.Request req) {
  final events = (jsonDecode(req.body) as Map)['events'] as List;
  return events
      .map((e) => (e as Map)['seq'] as int)
      .fold<int>(0, (a, b) => a > b ? a : b);
}

http.Response _accept(int seq) =>
    http.Response(jsonEncode({'accepted_through_seq': seq}), 200);

bool _isPair(http.Request req) => req.url.path.endsWith(SyncApiClient.pairPath);

SyncService _service(MockClient mock, {int batchSize = 200}) => SyncService(
  database: _db,
  api: SyncApiClient(client: mock),
  batchSize: batchSize,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    LocalDatabase.instance.setDatabaseName('market_pos_system_engine_test.db');
  });

  setUp(() async {
    await _db.close();
    final filePath = await _db.databaseFilePath();
    if (await databaseExists(filePath)) {
      await deleteDatabase(filePath);
    } else {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    }
  });

  test('pairing stores the token, backfills, and drains the outbox', () async {
    final store = MockStore();
    await store.initializeFromDb(); // seeds users + settings, no outbox events
    expect(await _db.pendingOutboxCount(), 0);

    final pushed = <Map<String, Object?>>[];
    final mock = MockClient((req) async {
      if (_isPair(req)) {
        return http.Response(
          jsonEncode({
            'market_id': 1,
            'device_id': 'dev-1',
            'device_token': 'tok-1',
          }),
          200,
        );
      }
      for (final e in (jsonDecode(req.body) as Map)['events'] as List) {
        pushed.add((e as Map).cast<String, Object?>());
      }
      return _accept(_maxSeq(req));
    });

    final service = _service(mock);
    addTearDown(service.dispose);
    service.isOnline = true;

    final ok = await service.pair(baseUrl: _baseUrl, pairingCode: 'ABC123');
    expect(ok, isTrue);
    expect(service.isPaired, isTrue);
    expect(await _db.pendingOutboxCount(), 0, reason: 'fully drained');

    // Authorization header carried the device token.
    expect(pushed.any((e) => e['entity'] == 'user'), isTrue);
    expect(pushed.any((e) => e['entity'] == 'settings'), isTrue);

    final state = await _db.readSyncState();
    expect(state!['device_token'], 'tok-1');
    expect(state['server_base_url'], _baseUrl);
  });

  test('push carries the device bearer token', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'tok-secret',
    );
    String? authHeader;
    final mock = MockClient((req) async {
      authHeader = req.headers['Authorization'];
      return _accept(_maxSeq(req));
    });
    final service = _service(mock);
    addTearDown(service.dispose);
    await service.loadState();
    service.isOnline = true;

    await _db.upsertCategory(CategoryEntity(id: 1, name: 'A'));
    await service.flush();

    expect(authHeader, 'Bearer tok-secret');
  });

  test('flush drains the outbox across multiple batches in order', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'tok',
    );
    var pushCount = 0;
    final seqsSeen = <int>[];
    final mock = MockClient((req) async {
      pushCount++;
      for (final e in (jsonDecode(req.body) as Map)['events'] as List) {
        seqsSeen.add((e as Map)['seq'] as int);
      }
      return _accept(_maxSeq(req));
    });
    final service = _service(mock, batchSize: 2);
    addTearDown(service.dispose);
    await service.loadState();
    service.isOnline = true;

    for (var i = 1; i <= 5; i++) {
      await _db.upsertCategory(CategoryEntity(id: i, name: 'C$i'));
    }
    expect(await _db.pendingOutboxCount(), 5);

    await service.flush();

    expect(await _db.pendingOutboxCount(), 0);
    expect(pushCount, 3, reason: '2 + 2 + 1');
    expect(seqsSeen, [1, 2, 3, 4, 5], reason: 'strict order, no gaps');
  });

  test('envelope shape is correct, DELETE carries a null payload', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'tok',
    );
    final captured = <Map<String, Object?>>[];
    final mock = MockClient((req) async {
      for (final e in (jsonDecode(req.body) as Map)['events'] as List) {
        captured.add((e as Map).cast<String, Object?>());
      }
      return _accept(_maxSeq(req));
    });
    final service = _service(mock);
    addTearDown(service.dispose);
    await service.loadState();
    service.isOnline = true;

    await _db.upsertCategory(CategoryEntity(id: 7, name: 'Temp'));
    await _db.deleteCategory(7);
    await service.flush();

    final upsert = captured.firstWhere((e) => e['op'] == 'UPSERT');
    expect(upsert['entity'], 'category');
    expect(upsert['client_id'], 7);
    expect(upsert.containsKey('seq'), isTrue);
    expect(upsert.containsKey('occurred_at'), isTrue);
    expect((upsert['payload'] as Map)['name'], 'Temp');

    final delete = captured.firstWhere((e) => e['op'] == 'DELETE');
    expect(delete['payload'], isNull);
  });

  test('a transient 5xx leaves events pending and records an error', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'tok',
    );
    final mock = MockClient((req) async => http.Response('boom', 503));
    final service = _service(mock);
    addTearDown(service.dispose); // cancels the scheduled retry timer
    await service.loadState();
    service.isOnline = true;

    await _db.upsertCategory(CategoryEntity(id: 1, name: 'A'));
    await service.flush();

    expect(await _db.pendingOutboxCount(), 1, reason: 'nothing acknowledged');
    expect(service.isPaired, isTrue, reason: 'transient, stays paired');
    expect(service.lastError, isNotNull);
  });

  test('a 401 unpairs the device and clears stored pairing', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'stale',
    );
    final mock = MockClient((req) async => http.Response('nope', 401));
    final service = _service(mock);
    addTearDown(service.dispose);
    await service.loadState();
    service.isOnline = true;
    expect(service.isPaired, isTrue);

    await _db.upsertCategory(CategoryEntity(id: 1, name: 'A'));
    await service.flush();

    expect(service.isPaired, isFalse);
    expect(await _db.readSyncState(), isNull);
    expect(await _db.pendingOutboxCount(), 1, reason: 'kept for re-pair');
  });

  test('flush is a no-op while offline', () async {
    await _db.savePairing(
      serverBaseUrl: _baseUrl,
      marketId: 1,
      deviceId: 'dev-1',
      deviceToken: 'tok',
    );
    var called = false;
    final mock = MockClient((req) async {
      called = true;
      return _accept(_maxSeq(req));
    });
    final service = _service(mock);
    addTearDown(service.dispose);
    await service.loadState();
    service.isOnline = false; // offline

    await _db.upsertCategory(CategoryEntity(id: 1, name: 'A'));
    await service.flush();

    expect(called, isFalse);
    expect(await _db.pendingOutboxCount(), 1);
  });
}
