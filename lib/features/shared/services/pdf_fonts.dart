import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/widgets.dart' as pw;

/// Loads (once) an Arabic-capable font theme so generated PDFs render Arabic
/// text correctly. The PDF package's built-in fonts are Latin-only.
pw.ThemeData? _cachedTheme;

Future<pw.ThemeData> loadArabicPdfTheme() async {
  if (_cachedTheme != null) return _cachedTheme!;
  try {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Tajawal-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Tajawal-Bold.ttf'),
    );
    _cachedTheme = pw.ThemeData.withFont(base: regular, bold: bold);
  } catch (_) {
    _cachedTheme = pw.ThemeData();
  }
  return _cachedTheme!;
}
