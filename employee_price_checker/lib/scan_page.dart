import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:mobile_scanner/mobile_scanner.dart';

import 'api.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
      BarcodeFormat.code128,
      BarcodeFormat.code39,
      BarcodeFormat.qrCode,
    ],
  );
  final _manual = TextEditingController();

  bool _busy = false;
  String? _lastCode;
  _Lookup? _result;

  @override
  void dispose() {
    _controller.dispose();
    _manual.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (capture.barcodes.isEmpty) return;
    final code = capture.barcodes.first.rawValue?.trim();
    if (code == null || code.isEmpty) return;
    if (_busy) return;
    if (code == _lastCode && _result != null) return;
    await _lookup(code);
  }

  Future<void> _lookup(String code) async {
    setState(() {
      _busy = true;
      _lastCode = code;
    });
    try {
      final product = await api.lookup(code);
      if (!mounted) return;
      if (product == null) {
        setState(() => _result = _Lookup.notFound(code));
      } else {
        setState(
          () => _result = _Lookup.found(
            name: product.name,
            price: product.price,
            qty: product.qty,
            barcode: code,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _result = _Lookup.error(code));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _clear() {
    setState(() {
      _result = null;
      _lastCode = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('فحص الأسعار'),
          backgroundColor: const Color(0xFF0D7B72),
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              tooltip: 'تبديل الكاميرا',
              onPressed: () => _controller.switchCamera(),
              icon: const Icon(Icons.cameraswitch_rounded),
            ),
            IconButton(
              tooltip: 'تسجيل الخروج',
              onPressed: () => api.signOut(),
              icon: const Icon(Icons.logout_rounded),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MobileScanner(controller: _controller, onDetect: _onDetect),
                  // Aiming frame
                  Center(
                    child: Container(
                      width: 240,
                      height: 160,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white, width: 3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  if (_busy)
                    const Positioned(
                      top: 16,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Chip(label: Text('جاري البحث...')),
                      ),
                    ),
                ],
              ),
            ),
            _ManualEntry(
              controller: _manual,
              onSubmit: (code) {
                if (code.trim().isNotEmpty) _lookup(code.trim());
              },
            ),
            if (_result != null) _ResultPanel(result: _result!, onClose: _clear),
          ],
        ),
      ),
    );
  }
}

class _ManualEntry extends StatelessWidget {
  const _ManualEntry({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.search,
              onSubmitted: onSubmit,
              decoration: const InputDecoration(
                isDense: true,
                hintText: 'أو أدخل الباركود يدويًا',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.keyboard_alt_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: () => onSubmit(controller.text),
            child: const Text('بحث'),
          ),
        ],
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.result, required this.onClose});

  final _Lookup result;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat('#,##0', 'en');
    final Color bg;
    final Widget body;
    switch (result.status) {
      case _Status.found:
        bg = const Color(0xFFEAF8F4);
        body = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('السعر:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text(
                  'IQD ${money.format(result.price)}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0D7B72),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'المتوفر: ${money.format(result.qty)}',
              style: const TextStyle(color: Color(0xFF4E615D)),
            ),
          ],
        );
      case _Status.notFound:
        bg = const Color(0xFFFFF4E5);
        body = Row(
          children: [
            const Icon(Icons.help_outline, color: Color(0xFFB26A00)),
            const SizedBox(width: 10),
            Expanded(
              child: Text('الباركود غير موجود: ${result.barcode}'),
            ),
          ],
        );
      case _Status.error:
        bg = const Color(0xFFFDECEA);
        body = const Row(
          children: [
            Icon(Icons.wifi_off_rounded, color: Color(0xFFB3261E)),
            SizedBox(width: 10),
            Expanded(child: Text('تعذّر الاتصال. تحقّق من الإنترنت.')),
          ],
        );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          body,
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onClose,
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text('مسح منتج آخر'),
          ),
        ],
      ),
    );
  }
}

enum _Status { found, notFound, error }

class _Lookup {
  _Lookup(this.status, this.barcode, this.name, this.price, this.qty);
  factory _Lookup.found({
    required String name,
    required double price,
    required double qty,
    required String barcode,
  }) => _Lookup(_Status.found, barcode, name, price, qty);
  factory _Lookup.notFound(String barcode) =>
      _Lookup(_Status.notFound, barcode, '', 0, 0);
  factory _Lookup.error(String barcode) =>
      _Lookup(_Status.error, barcode, '', 0, 0);

  final _Status status;
  final String barcode;
  final String name;
  final double price;
  final double qty;
}
