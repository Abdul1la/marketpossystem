import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../l10n/s.dart';
import '../models/entities.dart';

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

      final printer = printers.first;
      final ok = await Printing.directPrintPdf(
        printer: printer,
        name: 'Receipt_${sale.invoiceNo}',
        onLayout: (format) => _buildReceiptPdf(
          sale: sale,
          settings: settings,
          resolveProductName: resolveProductName,
        ),
      );

      if (!ok) {
        return PrintResult(
          success: false,
          message: S.current.tr('receipt.print_offline'),
        );
      }

      return PrintResult(
        success: true,
        message: S.current.tr('receipt.print_sent', {'name': printer.name}),
      );
    } catch (_) {
      return PrintResult(
        success: false,
        message: S.current.tr('receipt.print_offline'),
      );
    }
  }

  Future<Uint8List> _buildReceiptPdf({
    required SaleEntity sale,
    required SettingsEntity settings,
    required String Function(int id) resolveProductName,
  }) async {
    final doc = pw.Document();
    final dateText = DateFormat('yyyy-MM-dd HH:mm').format(sale.saleDateTime);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(10),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  settings.marketName,
                  style: pw.TextStyle(
                    fontSize: 16,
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
                    style: const pw.TextStyle(fontSize: 9),
                  ),
                ),
              pw.SizedBox(height: 8),
              pw.Text(
                S.current.tr('receipt.invoice', {'value': sale.invoiceNo}),
              ),
              pw.Text(S.current.tr('receipt.date', {'value': dateText})),
              pw.Text(
                S.current.tr('receipt.payment', {
                  'value': S.current.paymentMethodLabel(sale.paymentMethod),
                }),
              ),
              pw.Divider(),
              ...sale.items.map((item) {
                final productName = resolveProductName(item.productId);
                return pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 4),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          productName,
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                      pw.Text(
                        '${item.qty.toStringAsFixed(0)} x ${formatMoney(item.unitPrice)}',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                      pw.SizedBox(width: 6),
                      pw.Text(
                        formatMoney(item.lineTotal),
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.Divider(),
              pw.Row(
                children: [
                  pw.Text(
                    S.current.tr('receipt.total'),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Spacer(),
                  pw.Text(
                    formatMoney(sale.totalFinal),
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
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
