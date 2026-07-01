import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/entities.dart';

/// Pushes products from the POS to the Node.js + MySQL backend so the phone
/// apps (employee scanner + manager dashboard) always see current data.
class CloudSyncService {
  CloudSyncService._();
  static final CloudSyncService instance = CloudSyncService._();

  // For the local demo, the POS uploads to the Node server on this PC.
  // For production, change this to the deployed server URL.
  String baseUrl = 'http://localhost:3000';
  String ownerUsername = 'owner';
  String ownerPassword = 'owner123';
  bool enabled = true;

  String? _token;
  Timer? _debounce;
  List<ProductEntity> _pending = const [];

  /// Debounced push — call after any product change.
  void scheduleSync(List<ProductEntity> products) {
    if (!enabled) return;
    _pending = List<ProductEntity>.from(products);
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 500),
      () => unawaited(_run(_pending)),
    );
  }

  Future<void> _run(List<ProductEntity> products) async {
    try {
      if (_token == null) await _login();
      if (_token == null) return;
      var ok = await _push(products);
      if (!ok) {
        // Token may have expired; log in again and retry once.
        _token = null;
        await _login();
        if (_token != null) ok = await _push(products);
      }
    } catch (_) {
      // Offline or server down — ignore; next change will retry.
    }
  }

  Future<void> _login() async {
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': ownerUsername,
          'password': ownerPassword,
        }),
      );
      if (res.statusCode == 200) {
        _token = (jsonDecode(res.body) as Map<String, dynamic>)['token']
            as String?;
      }
    } catch (_) {
      _token = null;
    }
  }

  Future<bool> _push(List<ProductEntity> products) async {
    final payload = {
      'products': products
          .where((p) => !p.isDeleted)
          .map(
            (p) => {
              'id': p.id,
              'barcode': p.barcode,
              'name': p.name,
              'sale_price': p.salePrice,
              'current_qty': p.currentQty,
              'is_active': p.isActive,
            },
          )
          .toList(),
    };
    final res = await http.post(
      Uri.parse('$baseUrl/api/products/sync'),
      headers: {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
      body: jsonEncode(payload),
    );
    return res.statusCode == 200;
  }
}
