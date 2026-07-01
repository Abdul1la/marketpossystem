import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../auth/domain/user_role.dart';
import '../../shared/models/domain_enums.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';

class SalesHistoryPage extends StatefulWidget {
  const SalesHistoryPage({super.key});

  @override
  State<SalesHistoryPage> createState() => _SalesHistoryPageState();
}

class _SalesHistoryPageState extends State<SalesHistoryPage> {
  final searchController = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final role = app.currentUser!.role;
    final canVoid = app.permissionService.canPerform('void_sale', role);
    final canReturn = app.permissionService.canPerform(
      'return_sale_items',
      role,
    );
    final filtered = app.store.sales
        .where(
          (sale) =>
              query.isEmpty ||
              sale.invoiceNo.toLowerCase().contains(query.toLowerCase()) ||
              app.store
                  .userFullNameById(sale.createdByUserId)
                  .toLowerCase()
                  .contains(query.toLowerCase()),
        )
        .toList();

    if (role == UserRole.cashier) {
      filtered.removeWhere(
        (sale) => sale.createdByUserId != app.currentUser!.id,
      );
    }

    return SectionFrame(
      title: s.tr('sales.title'),
      subtitle: s.tr('sales.subtitle'),
      trailing: DenseSearchField(
        controller: searchController,
        hint: s.tr('sales.search_hint'),
        onChanged: (value) => setState(() => query = value.trim()),
      ),
      child: filtered.isEmpty
          ? EmptyStatePanel(
              title: s.tr('sales.no_sales'),
              message: s.tr('sales.no_sales_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.invoice'))),
                  DataColumn(label: Text(s.tr('common.date'))),
                  DataColumn(label: Text(s.tr('sales.cashier'))),
                  DataColumn(label: Text(s.tr('sales.amounts'))),
                  DataColumn(label: Text(s.tr('common.payment'))),
                  DataColumn(label: Text(s.tr('common.status'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _SalesDataSource(
                  s: s,
                  context: context,
                  app: app,
                  sales: filtered,
                  canVoid: canVoid,
                  canReturn: canReturn,
                  onChanged: () => setState(() {}),
                ),
              ),
            ),
    );
  }
}

class _SalesDataSource extends DataTableSource {
  _SalesDataSource({
    required this.s,
    required this.context,
    required this.app,
    required this.sales,
    required this.canVoid,
    required this.canReturn,
    required this.onChanged,
  });

  final S s;
  final BuildContext context;
  final dynamic app;
  final List<SaleEntity> sales;
  final bool canVoid;
  final bool canReturn;
  final VoidCallback onChanged;

  static const _actionView = 'view';
  static const _actionVoid = 'void';
  static const _actionReturn = 'return';

  @override
  DataRow? getRow(int index) {
    if (index >= sales.length) return null;
    final sale = sales[index];
    final returnedAmount = app.store.returnedAmountForSale(sale.id);
    final netAmount = app.store.netAmountForSale(sale.id, sale.totalFinal);
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(sale.invoiceNo)),
        DataCell(Text(formatDateTime(sale.saleDateTime))),
        DataCell(Text(app.store.userFullNameById(sale.createdByUserId))),
        DataCell(
          Text(
            s.tr('sales.amount_summary', {
              'gross': formatMoney(sale.totalFinal),
              'returned': formatMoney(returnedAmount),
              'net': formatMoney(netAmount),
            }),
          ),
        ),
        DataCell(Text(s.paymentMethodLabel(sale.paymentMethod))),
        DataCell(
          StatusBadge(
            label: s.saleStatusLabel(sale.status),
            color: sale.status == SaleStatus.paid
                ? const Color(0xFF0F7A5F)
                : const Color(0xFFA14700),
          ),
        ),
        DataCell(
          Align(
            alignment: Alignment.centerLeft,
            child: PopupMenuButton<String>(
              tooltip: s.tr('common.actions'),
              onSelected: (value) async {
                if (value == _actionView) {
                  _showInvoiceDialog(sale);
                  return;
                }
                if (value == _actionVoid) {
                  await _voidSale(sale);
                  return;
                }
                if (value == _actionReturn) {
                  await _showReturnDialog(sale);
                  onChanged();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: _actionView,
                  child: Text(s.tr('common.view')),
                ),
                if (canVoid && sale.status == SaleStatus.paid)
                  PopupMenuItem<String>(
                    value: _actionVoid,
                    child: Text(s.tr('sale_status.voided')),
                  ),
                if (canReturn && sale.status == SaleStatus.paid)
                  PopupMenuItem<String>(
                    value: _actionReturn,
                    child: Text(s.tr('sales.return')),
                  ),
              ],
              child: const Icon(Icons.more_horiz_rounded),
            ),
          ),
        ),
      ],
    );
  }

  void _showInvoiceDialog(SaleEntity sale) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.tr('pos.invoice_label', {'value': sale.invoiceNo})),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: sale.items
                .map(
                  (item) => ListTile(
                    dense: true,
                    title: Text(app.store.productNameById(item.productId)),
                    subtitle: Text(
                      '${item.qty} x ${formatMoney(item.unitPrice)}',
                    ),
                    trailing: Text(formatMoney(item.lineTotal)),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.tr('common.close')),
          ),
        ],
      ),
    );
  }

  Future<void> _voidSale(SaleEntity sale) async {
    final confirm = await showTypedConfirmDialog(
      context,
      title: s.tr('sales.void_sale'),
      message: s.tr('sales.void_sale_message'),
    );
    if (!confirm) return;
    if (!context.mounted) return;
    final reasonController = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.tr('sales.void_reason')),
        content: TextField(
          controller: reasonController,
          decoration: InputDecoration(
            labelText: s.tr('common.reason'),
            hintText: s.tr('sales.required_audit'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.tr('common.cancel')),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(context, reasonController.text.trim()),
            child: Text(s.tr('sale_status.voided')),
          ),
        ],
      ),
    );
    reasonController.dispose();
    if (!context.mounted) return;
    if (reason == null || reason.isEmpty) return;
    app.store.voidSale(sale.id, reason);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      app.refresh();
      onChanged();
    });
  }

  Future<void> _showReturnDialog(SaleEntity sale) async {
    final reason = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final qtyControllers = {
      for (final item in sale.items)
        item.productId: TextEditingController(text: '0'),
    };

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(s.tr('sales.return_items', {'invoice': sale.invoiceNo})),
          content: SizedBox(
            width: 640,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    ...sale.items.map((item) {
                      final returned = app.store.returnedQtyForSaleItem(
                        sale.id,
                        item.productId,
                      );
                      final remaining = item.qty - returned;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                app.store.productNameById(item.productId),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: Text(
                                s.tr('sales.sold_qty', {
                                  'value': item.qty.toStringAsFixed(0),
                                }),
                              ),
                            ),
                            SizedBox(
                              width: 108,
                              child: Text(
                                s.tr('sales.remain_qty', {
                                  'value': remaining.toStringAsFixed(0),
                                }),
                              ),
                            ),
                            SizedBox(
                              width: 88,
                              child: TextFormField(
                                controller: qtyControllers[item.productId],
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: s.tr('sales.return'),
                                ),
                                validator: (value) {
                                  final parsed = double.tryParse(
                                    (value ?? '').trim(),
                                  );
                                  if (parsed == null || parsed < 0) {
                                    return s.tr('sales.invalid');
                                  }
                                  if (parsed > remaining) {
                                    return s.tr('sales.max', {
                                      'value': remaining.toStringAsFixed(0),
                                    });
                                  }
                                  return null;
                                },
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    TextFormField(
                      controller: reason,
                      decoration: InputDecoration(
                        labelText: s.tr('sales.reason_required'),
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? s.tr('common.required')
                          : null,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(s.tr('common.cancel')),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final items = <SaleReturnItemEntity>[];
                for (final item in sale.items) {
                  final qty =
                      double.tryParse(
                        qtyControllers[item.productId]!.text.trim(),
                      ) ??
                      0;
                  if (qty > 0) {
                    items.add(
                      SaleReturnItemEntity(
                        productId: item.productId,
                        qty: qty,
                        unitPrice: item.unitPrice,
                      ),
                    );
                  }
                }
                final error = await app.store.returnSaleItems(
                  saleId: sale.id,
                  items: items,
                  reason: reason.text.trim(),
                  processedByUserId: app.currentUser!.id,
                );
                if (!context.mounted) return;
                if (error != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(error)));
                  return;
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.tr('sales.return_success'))),
                );
                Navigator.pop(context, true);
              },
              child: Text(s.tr('sales.process_return')),
            ),
          ],
        ),
      ),
    );

    for (final controller in qtyControllers.values) {
      controller.dispose();
    }
    reason.dispose();

    if (result == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        app.refresh();
        onChanged();
      });
    }
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => sales.length;

  @override
  int get selectedRowCount => 0;
}
