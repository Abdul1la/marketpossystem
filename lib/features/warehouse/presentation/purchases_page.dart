import 'package:flutter/material.dart';

import '../../../l10n/s.dart';
import '../../shared/models/domain_enums.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../state/purchases_state.dart';

class PurchasesPage extends StatefulWidget {
  const PurchasesPage({super.key});

  @override
  State<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends State<PurchasesPage> {
  final state = PurchasesState();
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final canCancel = app.permissionService.canPerform(
      'cancel_purchase',
      app.currentUser!.role,
    );
    final rows = app.store.purchases
        .where(
          (p) => p.invoiceNo.toLowerCase().contains(state.query.toLowerCase()),
        )
        .toList();

    return SectionFrame(
      title: s.tr('purchases.title'),
      subtitle: s.tr('purchases.subtitle'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DenseSearchField(
            controller: searchController,
            hint: s.tr('purchases.search_hint'),
            onChanged: (value) => setState(() => state.query = value),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await _showPurchaseForm(context);
              if (!mounted) return;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() {});
              });
            },
            icon: const Icon(Icons.add_rounded),
            label: Text(s.tr('common.create')),
          ),
        ],
      ),
      child: rows.isEmpty
          ? EmptyStatePanel(
              title: s.tr('purchases.no_purchases'),
              message: s.tr('purchases.no_purchases_message'),
              onRetry: () => setState(() {}),
            )
          : SingleChildScrollView(
              child: PaginatedDataTable(
                rowsPerPage: 8,
                columns: [
                  DataColumn(label: Text(s.tr('common.invoice'))),
                  DataColumn(label: Text(s.tr('common.supplier'))),
                  DataColumn(label: Text(s.tr('common.date'))),
                  DataColumn(label: Text(s.tr('common.total'))),
                  DataColumn(label: Text(s.tr('common.status'))),
                  DataColumn(label: Text(s.tr('common.actions'))),
                ],
                source: _PurchaseDataSource(
                  s: s,
                  context: context,
                  rows: rows,
                  canCancel: canCancel,
                  onChanged: () => setState(() {}),
                ),
              ),
            ),
    );
  }

  Future<void> _showPurchaseForm(BuildContext context) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    final formKey = GlobalKey<FormState>();
    int? supplierId = app.store.suppliers.isNotEmpty
        ? app.store.suppliers.first.id
        : null;
    final invoiceNo = TextEditingController(
      text: 'P-${DateTime.now().millisecondsSinceEpoch}',
    );
    final notes = TextEditingController();
    PurchaseStatus status = PurchaseStatus.posted;
    List<PurchaseItemEntity> items = [];
    var dirty = false;

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(s.tr('purchases.create')),
          content: SizedBox(
            width: 760,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<int?>(
                            initialValue: supplierId,
                            decoration: InputDecoration(
                              labelText: '${s.tr('common.supplier')} *',
                            ),
                            items: app.store.suppliers
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s.id,
                                    child: Text(s.name),
                                  ),
                                )
                                .toList(),
                            validator: (value) =>
                                value == null ? s.tr('common.required') : null,
                            onChanged: (value) {
                              dirty = true;
                              setLocalState(() => supplierId = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: invoiceNo,
                            decoration: InputDecoration(
                              labelText: s.tr('purchases.invoice_no'),
                            ),
                            validator: (value) => (value ?? '').trim().isEmpty
                                ? s.tr('common.required')
                                : null,
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<PurchaseStatus>(
                      initialValue: status,
                      decoration: InputDecoration(
                        labelText: '${s.tr('common.status')} *',
                      ),
                      items: PurchaseStatus.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(s.purchaseStatusLabel(p)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        dirty = true;
                        setLocalState(
                          () => status = value ?? PurchaseStatus.posted,
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: notes,
                      decoration: InputDecoration(
                        labelText: s.tr('common.notes'),
                      ),
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          s.tr('purchases.items'),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () {
                            setLocalState(() {
                              items = [
                                ...items,
                                PurchaseItemEntity(
                                  productId: app.store.products.first.id,
                                  qty: 1,
                                  unitCost:
                                      app.store.products.first.purchasePrice,
                                ),
                              ];
                            });
                          },
                          icon: const Icon(Icons.add_rounded),
                          label: Text(s.tr('purchases.add_item')),
                        ),
                      ],
                    ),
                    if (items.isEmpty)
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(s.tr('purchases.add_line_item')),
                      ),
                    ...List.generate(items.length, (index) {
                      final row = items[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: DropdownButtonFormField<int>(
                                initialValue: row.productId,
                                items: app.store.products
                                    .map(
                                      (p) => DropdownMenuItem(
                                        value: p.id,
                                        child: Text(p.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) {
                                  dirty = true;
                                  if (value == null) return;
                                  setLocalState(() {
                                    final product = app.store.products
                                        .firstWhere((p) => p.id == value);
                                    items[index] = PurchaseItemEntity(
                                      productId: value,
                                      qty: row.qty,
                                      unitCost: product.purchasePrice,
                                    );
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                initialValue: row.qty.toString(),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: s.tr('common.qty'),
                                ),
                                validator: (v) {
                                  final parsed = double.tryParse(
                                    (v ?? '').trim(),
                                  );
                                  if (parsed == null || parsed <= 0) {
                                    return s.tr('sales.invalid');
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  dirty = true;
                                  final parsed =
                                      double.tryParse(value.trim()) ?? 0;
                                  setLocalState(() {
                                    items[index] = PurchaseItemEntity(
                                      productId: row.productId,
                                      qty: parsed,
                                      unitCost: row.unitCost,
                                    );
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                initialValue: row.unitCost.toString(),
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: s.tr('purchases.unit_cost'),
                                ),
                                validator: (v) {
                                  final parsed = double.tryParse(
                                    (v ?? '').trim(),
                                  );
                                  if (parsed == null || parsed < 0) {
                                    return s.tr('sales.invalid');
                                  }
                                  return null;
                                },
                                onChanged: (value) {
                                  dirty = true;
                                  final parsed =
                                      double.tryParse(value.trim()) ?? 0;
                                  setLocalState(() {
                                    items[index] = PurchaseItemEntity(
                                      productId: row.productId,
                                      qty: row.qty,
                                      unitCost: parsed,
                                    );
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 88,
                              child: Text(formatMoney(row.lineTotal)),
                            ),
                            IconButton(
                              onPressed: () {
                                dirty = true;
                                setLocalState(() => items.removeAt(index));
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      );
                    }),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        s.tr('purchases.stock_impact'),
                        style: const TextStyle(color: Color(0xFF4D6560)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (!dirty || await showUnsavedChangesDialog(context)) {
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(s.tr('common.cancel')),
            ),
            OutlinedButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false) ||
                    items.isEmpty) {
                  return;
                }
                app.store.upsertPurchase(
                  PurchaseDraftModel(
                    supplierId: supplierId,
                    invoiceNo: invoiceNo.text,
                    notes: notes.text,
                    status: status,
                    items: items,
                  ),
                  app.currentUser!.id,
                );
                items = [];
                notes.clear();
                dirty = false;
                setLocalState(() {});
              },
              child: Text(s.tr('common.save_and_new')),
            ),
            FilledButton(
              onPressed: () {
                if (!(formKey.currentState?.validate() ?? false) ||
                    items.isEmpty) {
                  return;
                }
                app.store.upsertPurchase(
                  PurchaseDraftModel(
                    supplierId: supplierId,
                    invoiceNo: invoiceNo.text,
                    notes: notes.text,
                    status: status,
                    items: items,
                  ),
                  app.currentUser!.id,
                );
                Navigator.pop(context);
              },
              child: Text(s.tr('common.create')),
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseDataSource extends DataTableSource {
  _PurchaseDataSource({
    required this.s,
    required this.context,
    required this.rows,
    required this.canCancel,
    required this.onChanged,
  });

  final S s;
  final BuildContext context;
  final List<PurchaseEntity> rows;
  final bool canCancel;
  final VoidCallback onChanged;

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) return null;
    final purchase = rows[index];
    final app = AppScope.of(context);
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Text(purchase.invoiceNo)),
        DataCell(
          Text(
            app.store.suppliers
                .firstWhere((s) => s.id == purchase.supplierId)
                .name,
          ),
        ),
        DataCell(Text(formatDateTime(purchase.purchaseDateTime))),
        DataCell(Text(formatMoney(purchase.totalAmount))),
        DataCell(
          StatusBadge(
            label: s.purchaseStatusLabel(purchase.status),
            color: purchase.status == PurchaseStatus.posted
                ? const Color(0xFF0F7A5F)
                : const Color(0xFFA14700),
          ),
        ),
        DataCell(
          Row(
            children: [
              TextButton(
                onPressed: () {
                  showDialog<void>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(
                        '${s.tr('purchases.title')} ${purchase.invoiceNo}',
                      ),
                      content: SizedBox(
                        width: 520,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: purchase.items
                              .map(
                                (item) => ListTile(
                                  dense: true,
                                  title: Text(
                                    app.store.productNameById(item.productId),
                                  ),
                                  subtitle: Text(
                                    '${item.qty} x ${formatMoney(item.unitCost)}',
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
                },
                child: Text(s.tr('purchases.view')),
              ),
              if (canCancel && purchase.status == PurchaseStatus.posted)
                TextButton(
                  onPressed: () async {
                    final ok = await showTypedConfirmDialog(
                      context,
                      title: s.tr('purchases.cancel_purchase'),
                      message: s.tr('purchases.cancel_purchase_message'),
                    );
                    if (!ok) return;
                    final canceled = app.store.cancelPurchase(purchase.id);
                    if (!canceled && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(s.tr('purchases.cancel_failed')),
                        ),
                      );
                      return;
                    }
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      app.refresh();
                      onChanged();
                    });
                  },
                  child: Text(s.tr('common.cancel')),
                ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
}
