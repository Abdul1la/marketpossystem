// A tiny stand-in for the real Next.js sync server, for manually testing the
// POS app's cloud-sync UI before Phase 1 exists.
//
// Run:   dart run tool/mock_sync_server.dart
// Then in the app: Settings → Cloud sync → Connect
//   Server URL:   http://localhost:8080
//   Pairing code: anything (this mock accepts all codes)
//
// It implements POST /api/v1/auth/pair and POST /api/v1/sync/push, accepts
// every event, and prints what it receives. It does NOT persist anything.
import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.tryParse(args.first) ?? 8080 : 8080;
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('mock sync server listening on http://localhost:$port');
  var totalEvents = 0;

  await for (final req in server) {
    final body = await utf8.decodeStream(req);
    final path = req.uri.path;
    req.response.headers.contentType = ContentType.json;

    if (req.method == 'POST' && path == '/api/v1/auth/pair') {
      stdout.writeln('→ PAIR  body=$body');
      req.response.write(
        jsonEncode({
          'market_id': 1,
          'device_id': 'mock-device-1',
          'device_token': 'mock-token-${DateTime.now().millisecondsSinceEpoch}',
        }),
      );
      await req.response.close();
      continue;
    }

    if (req.method == 'POST' && path == '/api/v1/sync/push') {
      final auth = req.headers.value('authorization');
      final data = jsonDecode(body) as Map<String, Object?>;
      final events = (data['events'] as List).cast<Map<String, Object?>>();
      totalEvents += events.length;
      var maxSeq = 0;
      for (final e in events) {
        final seq = e['seq'] as int;
        if (seq > maxSeq) maxSeq = seq;
        stdout.writeln(
          '   • seq=$seq ${e['op']} ${e['entity']} client_id=${e['client_id']}',
        );
      }
      stdout.writeln(
        '→ PUSH  device=${data['device_id']} auth=$auth '
        'events=${events.length} (total=$totalEvents)',
      );
      req.response.write(jsonEncode({'accepted_through_seq': maxSeq}));
      await req.response.close();
      continue;
    }

    req.response.statusCode = HttpStatus.notFound;
    await req.response.close();
  }
}
