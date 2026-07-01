import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';

/// Result of a barcode lookup.
class ProductInfo {
  ProductInfo({required this.name, required this.price, required this.qty});
  final String name;
  final double price;
  final double qty;
}

class ProductRow {
  ProductRow({
    required this.barcode,
    required this.name,
    required this.price,
    required this.qty,
  });
  final String barcode;
  final String name;
  final double price;
  final double qty;
}

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Talks to the Node.js + MySQL backend.
class Api {
  final _authController = StreamController<void>.broadcast();
  String? _token;

  bool get isSignedIn => _token != null;
  Stream<void> get authChanges => _authController.stream;

  // Build an API URL. Empty base => relative (same origin as the web app).
  Uri _u(String path) {
    final base = AppConfig.apiBaseUrl;
    return Uri.parse(base.isEmpty ? path : '$base$path');
  }

  Future<void> signIn(String username, String password) async {
    final http.Response res;
    try {
      res = await http.post(
        _u('/api/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );
    } catch (_) {
      throw ApiException('تعذّر الاتصال بالخادم.');
    }
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      _token = data['token'] as String?;
      _authController.add(null);
      return;
    }
    if (res.statusCode == 401) throw ApiException('بيانات الدخول غير صحيحة.');
    throw ApiException('تعذّر تسجيل الدخول (${res.statusCode}).');
  }

  Future<void> signOut() async {
    _token = null;
    _authController.add(null);
  }

  /// Returns the product, or null if no product has that barcode.
  Future<ProductInfo?> lookup(String barcode) async {
    final res = await http.get(
      _u('/api/product?barcode=${Uri.encodeQueryComponent(barcode)}'),
      headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
    );
    if (res.statusCode == 404) return null;
    if (res.statusCode == 401) {
      // Session expired: force re-login.
      await signOut();
      throw ApiException('انتهت الجلسة، سجّل الدخول مجددًا.');
    }
    if (res.statusCode != 200) {
      throw ApiException('خطأ في الخادم (${res.statusCode}).');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    return ProductInfo(
      name: (map['name'] as String?) ?? '',
      price: (map['sale_price'] as num?)?.toDouble() ?? 0,
      qty: (map['current_qty'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Lists products for the manager dashboard (optionally filtered by [q]).
  Future<List<ProductRow>> listProducts({String q = ''}) async {
    final res = await http.get(
      _u('/api/products?q=${Uri.encodeQueryComponent(q)}'),
      headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
    );
    if (res.statusCode == 401) {
      await signOut();
      throw ApiException('انتهت الجلسة، سجّل الدخول مجددًا.');
    }
    if (res.statusCode != 200) {
      throw ApiException('خطأ في الخادم (${res.statusCode}).');
    }
    final map = jsonDecode(res.body) as Map<String, dynamic>;
    final list = (map['products'] as List<dynamic>? ?? []);
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return ProductRow(
        barcode: (m['barcode'] as String?) ?? '',
        name: (m['name'] as String?) ?? '',
        price: (m['sale_price'] as num?)?.toDouble() ?? 0,
        qty: (m['current_qty'] as num?)?.toDouble() ?? 0,
      );
    }).toList();
  }
}

/// The active API instance.
final Api api = Api();
