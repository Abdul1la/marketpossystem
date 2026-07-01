import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/entities.dart';
import 'pdf_fonts.dart';

/// Builds and prints sticker-style barcode labels for a product.
///
/// Labels are laid out as a grid on an A4 page so they can be printed onto
/// standard adhesive label sheets, while still working on any regular printer.
class BarcodeLabelService {
  const BarcodeLabelService();

  Future<void> printLabels({
    required ProductEntity product,
    required String marketName,
    required String priceText,
    required int copies,
  }) async {
    final bytes = await _buildLabelsPdf(
      product: product,
      marketName: marketName,
      priceText: priceText,
      copies: copies,
    );
    // Opens the system print dialog so the user can pick their label printer.
    await Printing.layoutPdf(
      name: 'Labels_${product.name}',
      onLayout: (_) async => bytes,
    );
  }

  Future<Uint8List> _buildLabelsPdf({
    required ProductEntity product,
    required String marketName,
    required String priceText,
    required int copies,
  }) async {
    final doc = pw.Document(theme: await loadArabicPdfTheme());
    final data = (product.barcode ?? '').trim();
    final barcodeType = _chooseBarcode(data);

    final labels = List<pw.Widget>.generate(
      copies,
      (_) => _label(
        product: product,
        marketName: marketName,
        priceText: priceText,
        data: data,
        barcodeType: barcodeType,
      ),
    );

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(18),
        build: (context) => [
          pw.Wrap(
            spacing: 10,
            runSpacing: 10,
            children: labels,
          ),
        ],
      ),
    );
    return doc.save();
  }

  pw.Widget _label({
    required ProductEntity product,
    required String marketName,
    required String priceText,
    required String data,
    required pw.Barcode barcodeType,
  }) {
    return pw.Container(
      width: 165,
      height: 95,
      padding: const pw.EdgeInsets.all(6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.5),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          if (marketName.trim().isNotEmpty)
            pw.Text(
              marketName,
              maxLines: 1,
              overflow: pw.TextOverflow.clip,
              style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
            ),
          pw.Text(
            product.name,
            maxLines: 1,
            overflow: pw.TextOverflow.clip,
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.Expanded(
            child: pw.Center(
              child: pw.BarcodeWidget(
                barcode: barcodeType,
                data: data,
                drawText: true,
                width: 150,
                height: 36,
                textStyle: const pw.TextStyle(fontSize: 7),
              ),
            ),
          ),
          if (priceText.trim().isNotEmpty)
            pw.Text(
              priceText,
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
            ),
        ],
      ),
    );
  }

  /// Renders valid 13-digit EAN-13 codes as EAN-13 barcodes; everything else
  /// (manufacturer codes, custom strings) uses Code128, which is universally
  /// scannable and never throws on layout.
  pw.Barcode _chooseBarcode(String data) {
    if (RegExp(r'^\d{13}$').hasMatch(data)) {
      final body = data.substring(0, 12);
      if (ean13CheckDigit(body) == data[12]) {
        return pw.Barcode.ean13();
      }
    }
    return pw.Barcode.code128();
  }
}

/// EAN-13 check digit for a 12-digit body string. Shared with the store so the
/// generated internal codes render as proper EAN-13 barcodes.
String ean13CheckDigit(String body12) {
  var sum = 0;
  for (var i = 0; i < body12.length; i++) {
    final digit = int.parse(body12[i]);
    sum += (i % 2 == 0) ? digit : digit * 3;
  }
  final check = (10 - (sum % 10)) % 10;
  return check.toString();
}
