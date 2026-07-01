import 'dart:io';
import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../l10n/s.dart';
import '../models/entities.dart';
import 'pdf_fonts.dart';

class PrintResult {
  const PrintResult({required this.success, required this.message});

  final bool success;
  final String message;
}

class ReceiptPrintService {
  const ReceiptPrintService();

  Future<PrintResult> printSaleReceipt({
    required SaleEntity sale,
    required SettingsEntity settings,
    required String Function(int id) resolveProductName,
  }) async {
    try {
      final printers = await Printing.listPrinters();
      if (printers.isEmpty) {
        return PrintResult(
          success: false,
          message: S.current.tr('receipt.print_offline'),
        );
      }

      final printer = _selectPrinter(printers);

      Future<Uint8List> layout(PdfPageFormat format) => _buildReceiptPdf(
        format: format,
        sale: sale,
        settings: settings,
        resolveProductName: resolveProductName,
      );

      // Try silent direct printing to the chosen printer first.
      // usePrinterSettings makes the job use the printer's own paper size/DPI,
      // which is required for 80mm thermal printers (otherwise output is blank).
      var ok = false;
      if (printer != null) {
        try {
          ok = await Printing.directPrintPdf(
            printer: printer,
            name: 'Receipt_${sale.invoiceNo}',
            usePrinterSettings: true,
            onLayout: layout,
          );
        } catch (_) {
          ok = false;
        }
      }

      if (ok) {
        return PrintResult(
          success: true,
          message: S.current.tr('receipt.print_sent', {'name': printer!.name}),
        );
      }

      // Fall back to the standard Windows print pipeline (works with thermal
      // drivers that reject silent printing). This may show the print dialog.
      final fallbackOk = await Printing.layoutPdf(
        name: 'Receipt_${sale.invoiceNo}',
        onLayout: layout,
      );
      if (!fallbackOk) {
        return PrintResult(
          success: false,
          message: S.current.tr('receipt.print_offline'),
        );
      }
      return PrintResult(
        success: true,
        message: S.current.tr('receipt.print_sent', {
          'name': printer?.name ?? '',
        }),
      );
    } catch (_) {
      return PrintResult(
        success: false,
        message: S.current.tr('receipt.print_offline'),
      );
    }
  }

  /// Chooses the best printer: the Windows default first, otherwise the first
  /// real (non-virtual) printer, skipping OneNote/PDF/XPS/Fax writers.
  Printer? _selectPrinter(List<Printer> printers) {
    if (printers.isEmpty) return null;
    for (final p in printers) {
      if (p.isDefault) return p;
    }
    bool isVirtual(String name) {
      final n = name.toLowerCase();
      return n.contains('onenote') ||
          n.contains('pdf') ||
          n.contains('xps') ||
          n.contains('fax') ||
          n.contains('document writer') ||
          n.contains('print to');
    }

    for (final p in printers) {
      if (!isVirtual(p.name)) return p;
    }
    return printers.first;
  }

  // Clean money string without locale-specific directional marks (those render
  // as tofu boxes in the PDF font). e.g. "IQD 4,500".
  String _money(num value) => 'IQD ${NumberFormat('#,##0', 'en').format(value)}';

  String _qty(double value) {
    if (value == value.truncateToDouble()) return value.toStringAsFixed(0);
    return value
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  Future<Uint8List> _buildReceiptPdf({
    required PdfPageFormat format,
    required SaleEntity sale,
    required SettingsEntity settings,
    required String Function(int id) resolveProductName,
  }) async {
    final doc = pw.Document(theme: await loadArabicPdfTheme());
    final isRtl = S.current.isArabic;
    final dateText = DateFormat('yyyy-MM-dd HH:mm').format(sale.saleDateTime);

    // Use the printer's real page width (from usePrinterSettings) so content is
    // never clipped on the right; keep auto height for continuous roll paper.
    final isThermalWidth =
        format.width.isFinite && format.width <= 90 * PdfPageFormat.mm;
    final pageFormat = isThermalWidth
        ? format.copyWith(height: double.infinity)
        : PdfPageFormat.roll80;

    pw.MemoryImage? logoImage;
    final logoPath = settings.logoPath;
    if (logoPath != null && logoPath.isNotEmpty) {
      try {
        final file = File(logoPath);
        if (file.existsSync()) {
          logoImage = pw.MemoryImage(file.readAsBytesSync());
        }
      } catch (_) {
        logoImage = null;
      }
    }

    pw.Widget infoRow(String label, String value) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Text(
              value,
              textDirection: pw.TextDirection.ltr,
              textAlign: pw.TextAlign.left,
              style: const pw.TextStyle(fontSize: 9),
            ),
          ),
        ],
      ),
    );

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              if (logoImage != null) ...[
                pw.Center(child: pw.Image(logoImage, height: 56)),
                pw.SizedBox(height: 6),
              ],
              pw.Center(
                child: pw.Text(
                  settings.marketName,
                  style: pw.TextStyle(
                    fontSize: 15,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              if (settings.address.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    settings.address,
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
              if (settings.phone.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    settings.phone,
                    textDirection: pw.TextDirection.ltr,
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
              pw.SizedBox(height: 8),
              infoRow(
                S.current.tr('receipt.invoice', {'value': ''}),
                sale.invoiceNo,
              ),
              infoRow(S.current.tr('receipt.date', {'value': ''}), dateText),
              infoRow(
                S.current.tr('receipt.payment', {'value': ''}),
                S.current.paymentMethodLabel(sale.paymentMethod),
              ),
              pw.Divider(height: 12),
              ...sale.items.map((item) {
                final productName = resolveProductName(item.productId);
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 5),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          productName,
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 4),
                      pw.Text(
                        '${_qty(item.qty)} x ${_money(item.unitPrice)}',
                        textDirection: pw.TextDirection.ltr,
                        style: const pw.TextStyle(fontSize: 8),
                      ),
                      pw.SizedBox(width: 6),
                      pw.Text(
                        _money(item.lineTotal),
                        textDirection: pw.TextDirection.ltr,
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.Divider(height: 12),
              pw.Row(
                children: [
                  pw.Text(
                    S.current.tr('receipt.total'),
                    style: pw.TextStyle(
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.Spacer(),
                  pw.Text(
                    _money(sale.totalFinal),
                    textDirection: pw.TextDirection.ltr,
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (sale.notes.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text(
                  S.current.tr('receipt.notes', {'value': sale.notes}),
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ],
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(
                  settings.receiptFooter,
                  style: const pw.TextStyle(fontSize: 9),
                  textAlign: pw.TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    );
    return doc.save();
  }
}
