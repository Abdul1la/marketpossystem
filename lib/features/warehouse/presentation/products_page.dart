import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../../shared/presentation/widgets/kpi_card.dart';
import '../../shared/services/barcode_label_service.dart';
import '../state/products_state.dart';

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, this.onlyVegetables = false});

  final bool onlyVegetables;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final state = ProductsState();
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
    final vegetablesCategoryId = widget.onlyVegetables
        ? _resolveVegetablesCategoryId(app)
        : null;
    final now = DateTime.now();
    final todaySalesList = app.store.sales.where(
      (s) =>
          s.saleDateTime.year == now.year &&
          s.saleDateTime.month == now.month &&
          s.saleDateTime.day == now.day,
    );
    final todaySales = todaySalesList.fold<double>(
      0,
      (sum, s) => sum + s.totalFinal,
    );
    final invoicesToday = todaySalesList.length;
    final averageBasket = invoicesToday == 0 ? 0 : todaySales / invoicesToday;
    final filtered = app.store.products.where((product) {
      if (product.isDeleted) return false;
      final matchQuery =
          state.query.isEmpty ||
          product.name.toLowerCase().contains(state.query.toLowerCase()) ||
          (product.barcode ?? '').contains(state.query);
      final matchCategory = widget.onlyVegetables
          ? product.categoryId == vegetablesCategoryId
          : state.categoryId == null || product.categoryId == state.categoryId;
      final matchActive =
          state.active == null || product.isActive == state.active;
      final matchLow = !state.lowStockOnly || product.isLowStock;
      final daysToExpiry = product.expiryDate == null
          ? 999
          : product.expiryDate!.difference(now).inDays;
      final matchExpiry = !state.expirySoonOnly || daysToExpiry <= 30;
      return matchQuery &&
          matchCategory &&
          matchActive &&
          matchLow &&
          matchExpiry;
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: Row(
            children: [
              Expanded(
                child: KpiCard(
                  label: s.tr('products.today_sales'),
                  value: formatMoney(todaySales),
                  delta: s.tr('products.warehouse_linked'),
                  icon: Icons.paid_rounded,
                  color: const Color(0xFF0F8678),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KpiCard(
                  label: s.tr('products.invoices_today'),
                  value: invoicesToday.toString(),
                  delta: s.tr('products.from_pos'),
                  icon: Icons.receipt_long_rounded,
                  color: const Color(0xFF2B6DD8),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: KpiCard(
                  label: s.tr('products.average_basket'),
                  value: formatMoney(averageBasket),
                  delta: s.tr('products.sales_invoices'),
                  icon: Icons.shopping_bag_rounded,
                  color: const Color(0xFFD67827),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: widget.onlyVegetables && vegetablesCategoryId == null
              ? SectionFrame(
                  title: s.tr('products.vegetables'),
                  subtitle: s.tr('products.vegetables_required_subtitle'),
                  trailing: const SizedBox.shrink(),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.inbox_rounded,
                          size: 46,
                          color: Color(0xFF8BA09B),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          s.tr('products.create_vegetables_first'),
                          style: TextStyle(fontSize: 28),
                        ),
                        const SizedBox(height: 6),
                        Text(s.tr('products.create_vegetables_message')),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () {
                            final exists = app.store.categories.any(
                              (c) =>
                                  c.name.trim().toLowerCase() == 'vegetables',
                            );
                            if (exists) {
                              setState(() {});
                              return;
                            }
                            app.store.upsertCategory(
                              name: 'Vegetables',
                              description: 'Fresh vegetables inventory',
                              isActive: true,
                            );
                            app.refresh();
                            setState(() {});
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  s.tr('products.vegetables_created'),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.add_rounded),
                          label: Text(s.tr('products.create_vegetables')),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: () => setState(() {}),
                          icon: const Icon(Icons.refresh_rounded),
                          label: Text(s.tr('common.retry')),
                        ),
                      ],
                    ),
                  ),
                )
              : SectionFrame(
                  title: widget.onlyVegetables
                      ? s.tr('products.vegetables_inventory')
                      : s.tr('products.title'),
                  subtitle: widget.onlyVegetables
                      ? s.tr('products.vegetables_inventory_subtitle')
                      : s.tr('products.subtitle'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DenseSearchField(
                        controller: searchController,
                        hint: s.tr('products.search_hint'),
                        onChanged: (value) =>
                            setState(() => state.query = value),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: () async {
                          await _showProductForm(context);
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
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (!widget.onlyVegetables)
                            SizedBox(
                              width: 180,
                              child: DropdownButtonFormField<int?>(
                                initialValue: state.categoryId,
                                decoration: InputDecoration(
                                  labelText: s.tr('common.filter_category'),
                                ),
                                items: [
                                  DropdownMenuItem<int?>(
                                    value: null,
                                    child: Text(s.tr('common.all')),
                                  ),
                                  ...app.store.categories.map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(c.name),
                                    ),
                                  ),
                                ],
                                onChanged: (value) =>
                                    setState(() => state.categoryId = value),
                              ),
                            ),
                          if (!widget.onlyVegetables) const SizedBox(width: 8),
                          SizedBox(
                            width: 150,
                            child: DropdownButtonFormField<bool?>(
                              initialValue: state.active,
                              decoration: InputDecoration(
                                labelText: s.tr('products.status_filter'),
                              ),
                              items: [
                                DropdownMenuItem<bool?>(
                                  value: null,
                                  child: Text(s.tr('common.all')),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: true,
                                  child: Text(s.tr('common.active')),
                                ),
                                DropdownMenuItem<bool?>(
                                  value: false,
                                  child: Text(s.tr('common.inactive')),
                                ),
                              ],
                              onChanged: (value) =>
                                  setState(() => state.active = value),
                            ),
                          ),
                          const SizedBox(width: 10),
                          FilterChip(
                            label: Text(s.tr('common.low_stock')),
                            selected: state.lowStockOnly,
                            onSelected: (value) =>
                                setState(() => state.lowStockOnly = value),
                          ),
                          const SizedBox(width: 8),
                          FilterChip(
                            label: Text(s.tr('common.expiry_soon')),
                            selected: state.expirySoonOnly,
                            onSelected: (value) =>
                                setState(() => state.expirySoonOnly = value),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: filtered.isEmpty
                            ? EmptyStatePanel(
                                title: widget.onlyVegetables
                                    ? s.tr('products.no_vegetables')
                                    : s.tr('products.no_products'),
                                message: widget.onlyVegetables
                                    ? s.tr('products.no_vegetables_message')
                                    : s.tr('products.no_products_message'),
                                onRetry: () => setState(() {}),
                              )
                            : SingleChildScrollView(
                                child: PaginatedDataTable(
                                  rowsPerPage: 8,
                                  sortColumnIndex: 0,
                                  columns: [
                                    DataColumn(
                                      label: Text(s.tr('common.image')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('common.name')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('products.barcode')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('products.buy')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('products.sell')),
                                    ),
                                    DataColumn(label: Text(s.tr('common.qty'))),
                                    DataColumn(
                                      label: Text(s.tr('products.min')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('common.status')),
                                    ),
                                    DataColumn(
                                      label: Text(s.tr('common.actions')),
                                    ),
                                  ],
                                  source: _ProductDataSource(
                                    s: s,
                                    context: context,
                                    products: filtered,
                                    onPrintLabel: (product) =>
                                        _printBarcodeLabel(context, product),
                                    onEdit: (product) async {
                                      await _showProductForm(
                                        context,
                                        existing: product,
                                      );
                                      if (!mounted) return;
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (mounted) setState(() {});
                                      });
                                    },
                                    onDelete: (product) async {
                                      final confirm =
                                          await showDeleteConfirmDialog(
                                            context,
                                            title: s.tr(
                                              'products.delete_title',
                                            ),
                                            message: s.tr(
                                              'products.delete_message',
                                              {'name': product.name},
                                            ),
                                          );
                                      if (!confirm || !context.mounted) return;
                                      final error = await app.store
                                          .deleteProduct(product.id);
                                      if (!context.mounted) return;
                                      if (error != null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(error)),
                                        );
                                        return;
                                      }
                                      WidgetsBinding.instance.addPostFrameCallback((_) {
                                        if (mounted) {
                                          app.refresh();
                                          setState(() {});
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                s.tr('products.deleted'),
                                              ),
                                            ),
                                          );
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  int? _resolveVegetablesCategoryId(dynamic app) {
    for (final c in app.store.categories) {
      if (c.name.trim().toLowerCase() == 'vegetables') return c.id;
    }
    return null;
  }

  Future<void> _printBarcodeLabel(
    BuildContext context,
    ProductEntity product,
  ) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    // Generate and save a barcode if the product has none, so the printed
    // label can be scanned at the POS afterwards.
    final hadBarcode = (product.barcode ?? '').trim().isNotEmpty;
    final barcode = app.store.ensureProductBarcode(product.id);
    if (!hadBarcode) {
      app.refresh();
      if (mounted) setState(() {});
    }
    if (!context.mounted) return;

    final copiesController = TextEditingController(text: '30');
    final copies = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.tr('products.print_label_title')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(barcode, style: const TextStyle(color: Color(0xFF566865))),
            const SizedBox(height: 12),
            TextField(
              controller: copiesController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: s.tr('products.copies')),
              onSubmitted: (v) =>
                  Navigator.pop(context, int.tryParse(v.trim()) ?? 0),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.tr('common.cancel')),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(
              context,
              int.tryParse(copiesController.text.trim()) ?? 0,
            ),
            icon: const Icon(Icons.print_rounded),
            label: Text(s.tr('common.print')),
          ),
        ],
      ),
    );

    if (copies == null || copies <= 0 || !context.mounted) return;
    final updated = app.store.products.firstWhere((p) => p.id == product.id);
    try {
      await const BarcodeLabelService().printLabels(
        product: updated,
        marketName: app.store.settings.marketName,
        priceText: formatMoney(updated.salePrice),
        copies: copies,
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.tr('receipt.print_offline'))));
    }
  }

  Future<void> _showProductForm(
    BuildContext context, {
    ProductEntity? existing,
  }) async {
    final app = AppScope.of(context);
    final s = S.of(context);
    final lockedVegetablesCategoryId = widget.onlyVegetables
        ? _resolveVegetablesCategoryId(app)
        : null;
    if (widget.onlyVegetables && lockedVegetablesCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.tr('products.create_vegetables_first_short'))),
      );
      return;
    }
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: existing?.name ?? '');
    final barcode = TextEditingController(text: existing?.barcode ?? '');
    final purchasePrice = TextEditingController(
      text: (existing?.purchasePrice ?? 0).toString(),
    );
    final salePrice = TextEditingController(
      text: (existing?.salePrice ?? 0).toString(),
    );
    final currentQty = TextEditingController(
      text: (existing?.currentQty ?? 0).toString(),
    );
    final minQty = TextEditingController(
      text: (existing?.minQty ?? 0).toString(),
    );
    final imagePath = TextEditingController(text: existing?.imagePath ?? '');
    int? categoryId = widget.onlyVegetables
        ? lockedVegetablesCategoryId
        : existing?.categoryId;
    DateTime? expiry = existing?.expiryDate;
    bool isActive = existing?.isActive ?? true;
    bool manualAdjust = false;
    bool dirty = false;

    Future<bool> guardClose() async =>
        !dirty || await showUnsavedChangesDialog(context);

    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: Text(
            existing == null ? s.tr('products.create') : s.tr('products.edit'),
          ),
          content: SizedBox(
            width: 650,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    TextFormField(
                      controller: name,
                      decoration: InputDecoration(
                        labelText: '${s.tr('common.name')} *',
                      ),
                      validator: (v) => (v ?? '').trim().isEmpty
                          ? s.tr('common.required')
                          : null,
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: barcode,
                      decoration: InputDecoration(
                        labelText: s.tr('products.barcode'),
                      ),
                      onChanged: (_) => dirty = true,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: purchasePrice,
                            decoration: InputDecoration(
                              labelText: s.tr('products.purchase_price'),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) => _validateNonNegative(v),
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: salePrice,
                            decoration: InputDecoration(
                              labelText: widget.onlyVegetables
                                  ? s.tr('products.sale_price_kg')
                                  : s.tr('products.sale_price'),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) => _validateNonNegative(v),
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: imagePath,
                            decoration: InputDecoration(
                              labelText: s.tr('products.product_image'),
                            ),
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final file = await FilePicker.platform.pickFiles(
                              type: FileType.image,
                              allowMultiple: false,
                            );
                            final selected = file?.files.single.path;
                            if (selected != null) {
                              dirty = true;
                              imagePath.text = selected;
                            }
                          },
                          icon: const Icon(Icons.image_outlined),
                          label: Text(s.tr('products.browse')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: minQty,
                            decoration: InputDecoration(
                              labelText: widget.onlyVegetables
                                  ? s.tr('products.min_qty_kg')
                                  : s.tr('products.min_qty'),
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) => _validateNonNegative(v),
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: currentQty,
                            decoration: InputDecoration(
                              labelText: widget.onlyVegetables
                                  ? (manualAdjust
                                        ? s.tr('products.current_qty_kg_manual')
                                        : s.tr('products.current_qty_kg'))
                                  : (manualAdjust
                                        ? s.tr('products.current_qty_manual')
                                        : s.tr('products.current_qty')),
                            ),
                            enabled: manualAdjust || existing == null,
                            keyboardType: TextInputType.number,
                            validator: (v) => _validateNonNegative(v),
                            onChanged: (_) => dirty = true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: widget.onlyVegetables
                              ? TextFormField(
                                  initialValue: s.tr('products.vegetables'),
                                  readOnly: true,
                                  decoration: InputDecoration(
                                    labelText: s.tr('common.filter_category'),
                                  ),
                                )
                              : DropdownButtonFormField<int?>(
                                  initialValue: categoryId,
                                  decoration: InputDecoration(
                                    labelText: s.tr('common.filter_category'),
                                  ),
                                  items: [
                                    DropdownMenuItem<int?>(
                                      value: null,
                                      child: Text(s.tr('common.none')),
                                    ),
                                    ...app.store.categories.map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(c.name),
                                      ),
                                    ),
                                  ],
                                  onChanged: (value) {
                                    dirty = true;
                                    setLocalState(() => categoryId = value);
                                  },
                                ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            readOnly: true,
                            decoration: InputDecoration(
                              labelText: s.tr('products.expiry_date'),
                              hintText: expiry == null
                                  ? s.tr('common.optional')
                                  : '${expiry!.year}-${expiry!.month}-${expiry!.day}',
                              suffixIcon: IconButton(
                                onPressed: () async {
                                  final value = await showDatePicker(
                                    context: context,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2100),
                                    initialDate: expiry ?? DateTime.now(),
                                  );
                                  if (value != null) {
                                    dirty = true;
                                    setLocalState(() => expiry = value);
                                  }
                                },
                                icon: const Icon(Icons.calendar_month_rounded),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: isActive,
                      title: Text(s.tr('common.active')),
                      onChanged: (value) {
                        dirty = true;
                        setLocalState(() => isActive = value);
                      },
                    ),
                    if (existing != null)
                      SwitchListTile(
                        value: manualAdjust,
                        title: Text(s.tr('products.manual_adjust')),
                        subtitle: Text(s.tr('products.manual_adjust_subtitle')),
                        onChanged: (value) {
                          dirty = true;
                          setLocalState(() => manualAdjust = value);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (await guardClose() && context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: Text(s.tr('common.cancel')),
            ),
            OutlinedButton(
              onPressed: () {
                if (_submitProductForm(
                  app,
                  context,
                  formKey,
                  existing?.id,
                  name.text,
                  barcode.text,
                  purchasePrice.text,
                  salePrice.text,
                  currentQty.text,
                  categoryId,
                  expiry,
                  minQty.text,
                  isActive,
                  manualAdjust,
                  imagePath.text,
                )) {
                  name.clear();
                  barcode.clear();
                  purchasePrice.text = '0';
                  salePrice.text = '0';
                  currentQty.text = '0';
                  minQty.text = '0';
                  imagePath.clear();
                  dirty = false;
                }
              },
              child: Text(s.tr('common.save_and_new')),
            ),
            FilledButton(
              onPressed: () {
                final ok = _submitProductForm(
                  app,
                  context,
                  formKey,
                  existing?.id,
                  name.text,
                  barcode.text,
                  purchasePrice.text,
                  salePrice.text,
                  currentQty.text,
                  categoryId,
                  expiry,
                  minQty.text,
                  isActive,
                  manualAdjust,
                  imagePath.text,
                );
                if (ok) Navigator.pop(context);
              },
              child: Text(
                existing == null ? s.tr('common.create') : s.tr('common.save'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _submitProductForm(
    dynamic app,
    BuildContext context,
    GlobalKey<FormState> formKey,
    int? id,
    String name,
    String barcode,
    String purchasePrice,
    String salePrice,
    String currentQty,
    int? categoryId,
    DateTime? expiry,
    String minQty,
    bool isActive,
    bool manualAdjust,
    String imagePath,
  ) {
    if (!(formKey.currentState?.validate() ?? false)) return false;
    final barcodeError = app.store.validateUniqueBarcode(
      barcode,
      excludeId: id,
    );
    if (barcodeError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(barcodeError)));
      return false;
    }
    app.store.upsertProduct(
      ProductFormModel(
        id: id,
        name: name,
        barcode: barcode,
        purchasePrice: double.parse(purchasePrice),
        salePrice: double.parse(salePrice),
        currentQty: double.parse(currentQty),
        categoryId: categoryId,
        expiryDate: expiry,
        minQty: double.parse(minQty),
        isActive: isActive,
        manualAdjustQty: manualAdjust,
        imagePath: imagePath,
      ),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(S.of(context).tr('products.saved'))));
    return true;
  }
}

String? _validateNonNegative(String? input) {
  final value = double.tryParse((input ?? '').trim());
  if (value == null) return S.current.tr('products.invalid_number');
  if (value < 0) return S.current.tr('products.must_be_positive');
  return null;
}

class _ProductDataSource extends DataTableSource {
  _ProductDataSource({
    required this.s,
    required this.context,
    required this.products,
    required this.onPrintLabel,
    required this.onEdit,
    required this.onDelete,
  });

  final S s;
  final BuildContext context;
  final List<ProductEntity> products;
  final ValueChanged<ProductEntity> onPrintLabel;
  final ValueChanged<ProductEntity> onEdit;
  final ValueChanged<ProductEntity> onDelete;

  @override
  DataRow? getRow(int index) {
    if (index >= products.length) return null;
    final p = products[index];
    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(
          p.imagePath == null || p.imagePath!.isEmpty
              ? const Icon(
                  Icons.image_not_supported_outlined,
                  color: Color(0xFF8AA09B),
                )
              : ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.file(
                    File(p.imagePath!),
                    width: 34,
                    height: 34,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                      Icons.broken_image_outlined,
                      color: Color(0xFF8AA09B),
                    ),
                  ),
                ),
        ),
        DataCell(Text(p.name)),
        DataCell(Text(p.barcode ?? '-')),
        DataCell(Text(formatMoney(p.purchasePrice))),
        DataCell(Text(formatMoney(p.salePrice))),
        DataCell(Text(p.currentQty.toStringAsFixed(2))),
        DataCell(Text(p.minQty.toStringAsFixed(2))),
        DataCell(
          StatusBadge(
            label: p.isActive ? s.tr('common.active') : s.tr('common.inactive'),
            color: p.isActive
                ? const Color(0xFF0F7A5F)
                : const Color(0xFF7A8080),
          ),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                tooltip: s.tr('products.print_label'),
                onPressed: () => onPrintLabel(p),
                icon: const Icon(Icons.qr_code_2_rounded, size: 20),
              ),
              IconButton(
                tooltip: s.tr('common.edit'),
                onPressed: () => onEdit(p),
                icon: const Icon(Icons.edit_rounded, size: 20),
              ),
              IconButton(
                tooltip: s.tr('common.delete'),
                onPressed: () => onDelete(p),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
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
  int get rowCount => products.length;

  @override
  int get selectedRowCount => 0;
}
