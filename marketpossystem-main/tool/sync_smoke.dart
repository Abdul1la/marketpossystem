// Smoke test of the real sync transport (SyncApiClient) against a REAL local
// HTTP server over loopback, on the Dart VM. SyncApiClient has no Flutter
// dependency, so this runs under `dart run` with genuine network I/O.
//
// (The SyncService flush/outbox orchestration is covered by the in-harness
// MockClient tests in test/sync_engine_test.dart, where flutter_test stubs
// real HTTP and a fake client is required.)
//
// Run:   dart run tool/sync_smoke.dart
// Exits 0 on success, 1 on failure.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:market_pos_system/features/shared/services/sync_api_client.dart';

Future<void> main() async {
  final received = <Map<String, Object?>>[];
  String? seenAuth;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final baseUrl = 'http://${server.address.host}:${server.port}';
  server.listen((req) async {
    final body = await utf8.decodeStream(req);
    req.response.headers.contentType = ContentType.json;
    if (req.uri.path == SyncApiClient.pairPath) {
      req.response.write(
        jsonEncode({
          'market_id': 1,
          'device_id': 'dev',
          'device_token': 'tok-123',
        }),
      );
    } else if (req.uri.path == SyncApiClient.pushPath) {
      seenAuth = req.headers.value('authorization');
      final data = jsonDecode(body) as Map<String, Object?>;
      final events = (data['events'] as List).cast<Map<String, Object?>>();
      received.addAll(events);
      for (final e in events) {
        print('   • seq=${e['seq']} ${e['op']} ${e['entity']} #${e['client_id']}');
      }
      final maxSeq = events
          .map((e) => e['seq'] as int)
          .fold<int>(0, (a, b) => a > b ? a : b);
      req.response.write(jsonEncode({'accepted_through_seq': maxSeq}));
    } else {
      req.response.statusCode = HttpStatus.notFound;
    }
    await req.response.close();
  });
  print('mock server listening at $baseUrl');

  final api = SyncApiClient();

  print('\n[1] POST /auth/pair ...');
  final pair = await api.pair(baseUrl: baseUrl, pairingCode: 'DEMO');
  print('    market=${pair.marketId} device=${pair.deviceId} '
      'token=${pair.deviceToken}');

  print('\n[2] POST /sync/push (3 events) ...');
  final result = await api.push(
    baseUrl: baseUrl,
    deviceToken: pair.deviceToken,
    deviceId: pair.deviceId,
    events: [
      {'seq': 1, 'entity': 'category', 'op': 'UPSERT', 'client_id': 5,
        'occurred_at': '2026-06-23T10:00:00Z', 'payload': {'name': 'Dairy'}},
      {'seq': 2, 'entity': 'product', 'op': 'UPSERT', 'client_id': 9,
        'occurred_at': '2026-06-23T10:00:01Z', 'payload': {'name': 'Milk'}},
      {'seq': 3, 'entity': 'category', 'op': 'DELETE', 'client_id': 5,
        'occurred_at': '2026-06-23T10:00:02Z', 'payload': null},
    ],
  );
  print('    accepted_through_seq=${result.acceptedThroughSeq}  '
      'auth_header=$seenAuth');

  api.close();
  await server.close(force: true);

  final pass =
      pair.deviceToken == 'tok-123' &&
      result.acceptedThroughSeq == 3 &&
      received.length == 3 &&
      seenAuth == 'Bearer tok-123' &&
      received.last['op'] == 'DELETE' &&
      received.last['payload'] == null;
  print('\n${pass ? '✅ SMOKE TEST: PASS' : '❌ SMOKE TEST: FAIL'}');
  exit(pass ? 0 : 1);
}
