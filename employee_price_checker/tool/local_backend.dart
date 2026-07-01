// Local test backend for the Employee Price Checker.
//
// Serves BOTH the built web app (build/web) and the API on one port (8090),
// so a single HTTPS tunnel can expose the whole thing for phone testing.
//
// Build the app first:  flutter build web --release
// Then run:             dart run tool/local_backend.dart
//
// Endpoints:
//   POST /login           {email, password}      -> 200 {ok:true} | 401
//   GET  /product?barcode=XXXX                    -> 200 {product} | 404
//   everything else -> static files from build/web
//
// This is ONLY for local testing. Production uses Supabase.
import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';

// Demo employees (email/password). For testing only.
const _employees = <String, String>{
  'ali@saba.local': '1234',
  'employee@saba.local': '1234',
};

// Demo products keyed by barcode.
final _products = <String, Map<String, dynamic>>{
  '6291041500213': {'name': 'بيبسي 330مل', 'sale_price': 750, 'current_qty': 120},
  '5449000000996': {'name': 'كوكا كولا 1لتر', 'sale_price': 1000, 'current_qty': 85},
  '6281006000000': {'name': 'شيبس عائلي', 'sale_price': 1500, 'current_qty': 40},
  '4001686301227': {'name': 'شوكولاتة', 'sale_price': 2000, 'current_qty': 60},
  '1234567890123': {'name': 'pop cake', 'sale_price': 500, 'current_qty': 403},
  '9876543210987': {'name': 'snack', 'sale_price': 500, 'current_qty': 37},
};

Middleware _cors() => (inner) => (req) async {
  if (req.method == 'OPTIONS') {
    return Response.ok('', headers: _corsHeaders);
  }
  final res = await inner(req);
  return res.change(headers: _corsHeaders);
};

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
};

Future<void> main() async {
  final router = Router();

  router.post('/login', (Request req) async {
    final data = jsonDecode(await req.readAsString()) as Map<String, dynamic>;
    final email = (data['email'] as String?)?.trim().toLowerCase() ?? '';
    final password = (data['password'] as String?) ?? '';
    if (_employees[email] == password) {
      return Response.ok(
        jsonEncode({'ok': true}),
        headers: {'Content-Type': 'application/json'},
      );
    }
    return Response(401, body: jsonEncode({'error': 'invalid credentials'}));
  });

  router.get('/product', (Request req) async {
    final barcode = req.url.queryParameters['barcode']?.trim() ?? '';
    final product = _products[barcode];
    if (product == null) {
      return Response.notFound(jsonEncode({'error': 'not found'}));
    }
    return Response.ok(
      jsonEncode(product),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // Static files (the built Flutter web app).
  final staticHandler = createStaticHandler(
    'build/web',
    defaultDocument: 'index.html',
  );

  final handler = Cascade()
      .add(router.call)
      .add(staticHandler)
      .handler;

  final pipeline = const Pipeline().addMiddleware(_cors()).addHandler(handler);

  final server = await io.serve(pipeline, '0.0.0.0', 8090);
  print('Serving app + API on http://localhost:${server.port}');
  print('Demo login: ali@saba.local / 1234');
  print('Demo barcodes: 1234567890123 (pop cake), 6291041500213 (Pepsi)');
}
