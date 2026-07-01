import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/s.dart';
import '../../shared/models/entities.dart';
import '../../shared/presentation/app_scope.dart';
import '../../shared/presentation/widgets/common_widgets.dart';
import '../../shared/presentation/widgets/kpi_card.dart';
import '../../shared/services/receipt_print_service.dart';
import '../state/pos_state.dart';
import 'widgets/product_card.dart';

class PosPage extends StatefulWidget {
  const PosPage({super.key});

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  final state = PosState();
  final searchController = TextEditingController();
  final quickCartController = TextEditingController();
  final notesController = TextEditingController();
  final barcodeFocusNode = FocusNode();
  final notesFocusNode = FocusNode();
  // Non-editable focus that captures barcode-scanner input without opening the
  // Windows touch keyboard (a focused TextField would trigger that keyboard).
  final scannerFocusNode = FocusNode(debugLabel: 'pos_scanner');
  String _scanBuffer = '';
  final receiptPrintService = const ReceiptPrintService();
  Timer? _focusRecoveryTimer;
  int? _lastScannedProductId;
  bool _vegetablesOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refocusBarcode());
  }

  @override
  void dispose() {
    _focusRecoveryTimer?.cancel();
    barcodeFocusNode.dispose();
    notesFocusNode.dispose();
    scannerFocusNode.dispose();
    searchController.dispose();
    quickCartController.dispose();
    notesController.dispose();
    super.dispose();
  }

  void _refocusBarcode({Duration delay = Duration.zero}) {
    _focusRecoveryTimer?.cancel();
    _focusRecoveryTimer = Timer(delay, () {
      if (!mounted) return;
      final focused = FocusManager.instance.primaryFocus;
      // Don't steal focus while the user is deliberately typing in a text box.
      if (focused == notesFocusNode || focused == barcodeFocusNode) return;
      // Focus the non-editable scanner node so the gun keeps working without
      // popping up the on-screen keyboard.
      scannerFocusNode.requestFocus();
    });
  }

  // Captures barcode-scanner keystrokes at the page level. The scanner gun
  // "types" the code then sends Enter; we buffer characters and process on
  // Enter. Returns handled so the keys don't leak elsewhere.
  KeyEventResult _onScannerKey(dynamic app, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter) {
      final value = _scanBuffer.trim();
      _scanBuffer = '';
      if (value.isNotEmpty) {
        _handleBarcodeInput(app: app, value: value);
      }
      return KeyEventResult.handled;
    }
    final ch = event.character;
    if (ch != null && ch.length == 1 && ch.codeUnitAt(0) >= 32) {
      _scanBuffer += ch;
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _handleBarcodeInput({required dynamic app, required String value}) {
    final query = value.trim();
    setState(() => state.query = query);
    if (query.isEmpty) return;

    final compact = query.replaceAll(' ', '');
    final multiply = RegExp(r'^(.+)[xX\*](\d+(?:\.\d+)?)$').firstMatch(compact);
    if (multiply != null) {
      final barcode = multiply.group(1)!;
      final qty = double.tryParse(multiply.group(2) ?? '') ?? 0;
      final product = _findProductByBarcode(app, barcode);
      if (product != null && qty > 0) {
        final added = _tryAddManyToCart(
          app: app,
          product: product,
          qtyToAdd: qty,
        );
        if (added) _resetBarcodeField();
      }
      _refocusBarcode(delay: const Duration(milliseconds: 120));
      return;
    }

    final plusByBarcode = RegExp(
      r'^(.+)\+(\d+(?:\.\d+)?)$',
    ).firstMatch(compact);
    if (plusByBarcode != null) {
      final barcode = plusByBarcode.group(1)!;
      final qty = double.tryParse(plusByBarcode.group(2) ?? '') ?? 0;
      final product = _findProductByBarcode(app, barcode);
      if (product != null && qty > 0) {
        final added = _tryAddManyToCart(
          app: app,
          product: product,
          qtyToAdd: qty,
        );
        if (added) _resetBarcodeField();
      }
      _refocusBarcode(delay: const Duration(milliseconds: 120));
      return;
    }

    final plusLastScanned = RegExp(r'^\+(\d+(?:\.\d+)?)$').firstMatch(compact);
    if (plusLastScanned != null && _lastScannedProductId != null) {
      final qty = double.tryParse(plusLastScanned.group(1) ?? '') ?? 0;
      final product = app.store.products.firstWhere(
        (p) => p.id == _lastScannedProductId,
        orElse: () => ProductEntity(
          id: 0,
          name: '',
          purchasePrice: 0,
          salePrice: 0,
          currentQty: 0,
          minQty: 0,
        ),
      );
      if (product.id != 0 && qty > 0) {
        final added = _tryAddManyToCart(
          app: app,
          product: product,
          qtyToAdd: qty,
        );
        if (added) _resetBarcodeField();
      }
      _refocusBarcode(delay: const Duration(milliseconds: 120));
      return;
    }

    final exactBarcodeMatch = _findProductByBarcode(app, query);
    if (exactBarcodeMatch != null) {
      final added = _tryAddToCart(app: app, product: exactBarcodeMatch);
      if (added) _resetBarcodeField();
      _refocusBarcode(delay: const Duration(milliseconds: 120));
    }
  }

  bool _tryAddToCart({required dynamic app, required ProductEntity product}) {
    return _tryAddManyToCart(app: app, product: product, qtyToAdd: 1);
  }

  bool _tryAddManyToCart({
    required dynamic app,
    required ProductEntity product,
    required double qtyToAdd,
  }) {
    if (qtyToAdd <= 0) return false;
    final current = state.cartQtyByProductId[product.id] ?? 0;
    if (current + qtyToAdd > product.currentQty) {
      final available = (product.currentQty - current)
          .clamp(0.0, product.currentQty)
          .toDouble();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.current.tr('pos.cannot_add_stock', {
                'name': product.name,
                'value': _formatQtyValue(
                  available,
                  asKg: _isVegetableProduct(app, product),
                ),
              }),
            ),
          ),
        );
      }
      return false;
    }
    setState(() {
      state.cartQtyByProductId[product.id] = current + qtyToAdd;
      _lastScannedProductId = product.id;
    });
    return true;
  }

  ProductEntity? _findProductByBarcode(dynamic app, String barcode) {
    final matches = app.store.products.where(
      (p) => p.isActive && !p.isDeleted && (p.barcode ?? '') == barcode,
    );
    if (matches.isEmpty) return null;
    return matches.first;
  }

  void _resetBarcodeField() {
    setState(() {
      searchController.clear();
      state.query = '';
    });
  }

  void _quickAddFromCartArea(dynamic app) {
    final qtyText = quickCartController.text.trim();
    final qtyToAdd = double.tryParse(qtyText);
    if (qtyToAdd == null || qtyToAdd <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.current.tr('pos.valid_qty'))));
      return;
    }

    if (_lastScannedProductId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(S.current.tr('pos.no_last_item'))));
      return;
    }

    final product = app.store.products.firstWhere(
      (p) => p.id == _lastScannedProductId,
      orElse: () => ProductEntity(
        id: 0,
        name: '',
        purchasePrice: 0,
        salePrice: 0,
        currentQty: 0,
        minQty: 0,
      ),
    );
    if (product.id == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.current.tr('pos.last_item_not_found'))),
      );
      return;
    }

    final added = _tryAddManyToCart(
      app: app,
      product: product,
      qtyToAdd: qtyToAdd,
    );
    if (added) {
      quickCartController.clear();
      _refocusBarcode(delay: const Duration(milliseconds: 120));
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final s = S.of(context);
    final vegetablesCategoryId = _resolveVegetablesCategoryId(app);
    final products = app.store.products
        .where(
          (p) =>
              p.isActive &&
              !p.isDeleted &&
              (_vegetablesOnly
                  ? p.categoryId == vegetablesCategoryId
                  : vegetablesCategoryId == null ||
                        p.categoryId != vegetablesCategoryId) &&
              (state.query.isEmpty ||
                  p.name.toLowerCase().contains(state.query.toLowerCase()) ||
                  (p.barcode ?? '').contains(state.query)),
        )
        .toList();
    final cartItems = state.saleItems(app.store.products);
    final total = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.lineTotal,
    );

    final cartItemsCount = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.qty,
    );
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.f2): ActivateIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (intent) {
              _refocusBarcode();
              return null;
            },
          ),
        },
        child: Focus(
          focusNode: scannerFocusNode,
          autofocus: true,
          onKeyEvent: (node, event) => _onScannerKey(app, event),
          child: Column(
            children: [
              SizedBox(
                height: 118,
                child: Row(
                  children: [
                    Expanded(
                      child: KpiCard(
                        label: s.tr('pos.cart_items_count'),
                        value: _formatMixedQty(cartItemsCount),
                        delta: s.tr('pos.current_cart_qty'),
                        icon: Icons.shopping_cart_rounded,
                        color: const Color(0xFF0F8678),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KpiCard(
                        label: s.tr('pos.cart_total'),
                        value: formatMoney(total),
                        delta: s.tr('pos.live_cart_amount'),
                        icon: Icons.payments_rounded,
                        color: const Color(0xFF2B6DD8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: KpiCard(
                        label: s.tr('pos.selected_payment'),
                        value: s.paymentMethodLabel(state.paymentMethod),
                        delta: s.tr('pos.checkout_mode'),
                        icon: Icons.tune_rounded,
                        color: const Color(0xFFD67827),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      flex: 7,
                      child: SectionFrame(
                        title: s.tr('pos.title'),
                        subtitle: _vegetablesOnly
                            ? s.tr('pos.subtitle_vegetables')
                            : s.tr('pos.subtitle_default'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            DenseSearchField(
                              controller: searchController,
                              focusNode: barcodeFocusNode,
                              hint: s.tr('pos.search_hint'),
                              onChanged: (value) =>
                                  _handleBarcodeInput(app: app, value: value),
                              onSubmitted: (value) =>
                                  _handleBarcodeInput(app: app, value: value),
                            ),
                            const SizedBox(width: 8),
                            ToggleButtons(
                              isSelected: [!_vegetablesOnly, _vegetablesOnly],
                              onPressed: (index) {
                                if (index == 1 &&
                                    vegetablesCategoryId == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        s.tr('pos.create_vegetables_first'),
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                setState(() {
                                  _vegetablesOnly = index == 1;
                                  state.query = '';
                                  searchController.clear();
                                });
                                _refocusBarcode(
                                  delay: const Duration(milliseconds: 120),
                                );
                              },
                              borderRadius: BorderRadius.circular(12),
                              constraints: const BoxConstraints(
                                minHeight: 42,
                                minWidth: 88,
                              ),
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(s.tr('pos.all_items')),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text(s.tr('pos.vegetables')),
                                ),
                              ],
                            ),
                          ],
                        ),
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount:
                                    3, // Increased card width by reducing columns
                                childAspectRatio: 0.85, // Taller cards
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                              ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final isVegetable = _isVegetableProduct(
                              app,
                              product,
                            );
                            final lowStock =
                                product.currentQty <= product.minQty;
                            return ProductCard(
                              product: product,
                              isVegetable: isVegetable,
                              lowStock: lowStock,
                              formatMoney: formatMoney,
                              formatQtyValue: (qty, {required asKg}) =>
                                  _formatQtyValue(qty, asKg: asKg),
                              onTap: () {
                                _tryAddToCart(app: app, product: product);
                                _refocusBarcode(
                                  delay: const Duration(milliseconds: 120),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 4,
                      child: SectionFrame(
                        title: s.tr('pos.current_cart'),
                        subtitle: s.tr('pos.current_cart_subtitle'),
                        useShadow: true,
                        trailing: DropdownButton<String>(
                          value: state.paymentMethod,
                          items: [
                            DropdownMenuItem(
                              value: 'Cash',
                              child: Text(s.tr('payment.cash')),
                            ),
                            DropdownMenuItem(
                              value: 'Card',
                              child: Text(s.tr('payment.card')),
                            ),
                            DropdownMenuItem(
                              value: 'Mixed',
                              child: Text(s.tr('payment.mixed')),
                            ),
                          ],
                          onChanged: (value) => setState(
                            () => state.paymentMethod = value ?? 'Cash',
                          ),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F7F5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: const Color(0xFFD6E6E1),
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: quickCartController,
                                          keyboardType:
                                              const TextInputType.numberWithOptions(
                                                decimal: true,
                                              ),
                                          decoration: InputDecoration(
                                            labelText: s.tr(
                                              'pos.quick_add_qty',
                                            ),
                                            hintText: s.tr(
                                              'pos.quick_add_hint',
                                            ),
                                            isDense: true,
                                          ),
                                          onSubmitted: (_) =>
                                              _quickAddFromCartArea(app),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      FilledButton.icon(
                                        onPressed: () =>
                                            _quickAddFromCartArea(app),
                                        icon: const Icon(
                                          Icons.add_shopping_cart_rounded,
                                        ),
                                        label: Text(s.tr('pos.add')),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      if (_lastScannedProductId != null)
                                        Text(
                                          _lastScannedProductId != null &&
                                                  _isVegetableById(
                                                    app,
                                                    _lastScannedProductId!,
                                                  )
                                              ? s.tr('pos.adds_kg_last')
                                              : s.tr('pos.adds_last'),
                                          style: TextStyle(
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(
                              child: cartItems.isEmpty
                                  ? EmptyStatePanel(
                                      title: s.tr('pos.no_items'),
                                      message: s.tr('pos.no_items_message'),
                                      onRetry: () {},
                                    )
                                  : ListView.separated(
                                      itemCount: cartItems.length,
                                      separatorBuilder: (_, index) =>
                                          const SizedBox(height: 8),
                                      itemBuilder: (_, index) {
                                        final item = cartItems[index];
                                        final product = app.store.products
                                            .firstWhere(
                                              (p) => p.id == item.productId,
                                            );
                                        final isVegetable = _isVegetableProduct(
                                          app,
                                          product,
                                        );
                                        return Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF4F8F6),
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              if (product.imagePath != null &&
                                                  product.imagePath!.isNotEmpty)
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        right: 8,
                                                      ),
                                                  child: ClipRRect(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          6,
                                                        ),
                                                    child: Image.file(
                                                      File(product.imagePath!),
                                                      width: 28,
                                                      height: 28,
                                                      fit: BoxFit.cover,
                                                      errorBuilder:
                                                          (
                                                            context,
                                                            error,
                                                            stackTrace,
                                                          ) => const Icon(
                                                            Icons
                                                                .image_not_supported_outlined,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              Expanded(
                                                child: Text(
                                                  product.name,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                onPressed: () {
                                                  final step = isVegetable
                                                      ? 0.25
                                                      : 1.0;
                                                  setState(() {
                                                    final current =
                                                        state
                                                            .cartQtyByProductId[item
                                                            .productId] ??
                                                        0;
                                                    if (current <= step) {
                                                      state.cartQtyByProductId
                                                          .remove(
                                                            item.productId,
                                                          );
                                                    } else {
                                                      state.cartQtyByProductId[item
                                                              .productId] =
                                                          current - step;
                                                    }
                                                  });
                                                  _refocusBarcode(
                                                    delay: const Duration(
                                                      milliseconds: 120,
                                                    ),
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons
                                                      .remove_circle_outline_rounded,
                                                ),
                                              ),
                                              Text(
                                                _formatQtyValue(
                                                  item.qty,
                                                  asKg: isVegetable,
                                                ),
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                onPressed: () {
                                                  _tryAddToCart(
                                                    app: app,
                                                    product: product,
                                                  );
                                                  _refocusBarcode(
                                                    delay: const Duration(
                                                      milliseconds: 120,
                                                    ),
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons
                                                      .add_circle_outline_rounded,
                                                ),
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                tooltip: s.tr(
                                                  'pos.remove_item',
                                                ),
                                                onPressed: () {
                                                  setState(() {
                                                    state.cartQtyByProductId
                                                        .remove(item.productId);
                                                  });
                                                  _refocusBarcode(
                                                    delay: const Duration(
                                                      milliseconds: 120,
                                                    ),
                                                  );
                                                },
                                                icon: const Icon(
                                                  Icons.delete_forever_rounded,
                                                  color: Color(0xFFB3261E),
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Flexible(
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: Text(
                                                    formatMoney(item.lineTotal),
                                                    style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              focusNode: notesFocusNode,
                              controller: notesController,
                              onChanged: (value) => state.notes = value.trim(),
                              decoration: InputDecoration(
                                labelText: s.tr('common.notes'),
                                hintText: s.tr('common.optional'),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF8F4),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    s.tr('common.total'),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerRight,
                                      child: Text(
                                        formatMoney(total),
                                        style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: cartItems.isEmpty
                                    ? null
                                    : () async {
                                        await _showInvoicePreview(
                                          context,
                                          cartItems: cartItems,
                                          total: total,
                                          paymentMethod: state.paymentMethod,
                                          notes: state.notes,
                                          store: app.store,
                                          invoiceNo: 'PREVIEW',
                                        );
                                        _refocusBarcode(
                                          delay: const Duration(
                                            milliseconds: 120,
                                          ),
                                        );
                                      },
                                icon: const Icon(Icons.receipt_long_rounded),
                                label: Text(s.tr('pos.preview_invoice')),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(46),
                                  textStyle: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: cartItems.isEmpty
                                    ? null
                                    : () async {
                                        final sale = app.store.createSale(
                                          items: cartItems,
                                          paymentMethod: state.paymentMethod,
                                          notes: state.notes,
                                          createdByUserId: app.currentUser!.id,
                                        );
                                        setState(() {
                                          state.cartQtyByProductId.clear();
                                          state.notes = '';
                                          notesController.clear();
                                        });
                                        await _showInvoicePreview(
                                          context,
                                          cartItems: sale.items,
                                          total: sale.totalFinal,
                                          paymentMethod: sale.paymentMethod,
                                          notes: sale.notes,
                                          store: app.store,
                                          invoiceNo: sale.invoiceNo,
                                          saleForPrint: sale,
                                        );
                                        _refocusBarcode(
                                          delay: const Duration(
                                            milliseconds: 120,
                                          ),
                                        );
                                        /* Auto-printing disabled for now
                                        if (!context.mounted) return;
                                        final printResult =
                                            await receiptPrintService
                                                .printSaleReceipt(
                                                  sale: sale,
                                                  settings: app.store.settings,
                                                  resolveProductName:
                                                      app.store.productNameById,
                                                );
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(printResult.message),
                                          ),
                                        );
                                        */
                                        app.refresh();
                                        _refocusBarcode(
                                          delay: const Duration(
                                            milliseconds: 120,
                                          ),
                                        );
                                      },
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF0D7B72),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(54),
                                  textStyle: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.check_circle_outline_rounded,
                                ),
                                label: Text(s.tr('pos.confirm_sale')),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int? _resolveVegetablesCategoryId(dynamic app) {
    for (final c in app.store.categories) {
      if (c.name.trim().toLowerCase() == 'vegetables') return c.id;
    }
    return null;
  }

  bool _isVegetableProduct(dynamic app, ProductEntity product) {
    final vegetablesCategoryId = _resolveVegetablesCategoryId(app);
    if (vegetablesCategoryId == null) return false;
    return product.categoryId == vegetablesCategoryId;
  }

  bool _isVegetableById(dynamic app, int productId) {
    final product = app.store.products.where((p) => p.id == productId);
    if (product.isEmpty) return false;
    return _isVegetableProduct(app, product.first);
  }

  String _formatMixedQty(double qty) {
    if (qty == qty.truncateToDouble()) {
      return qty.toStringAsFixed(0);
    }
    return qty
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }

  String _formatQtyValue(double qty, {required bool asKg}) {
    if (!asKg) return qty.toStringAsFixed(0);
    final normalized = qty
        .toStringAsFixed(3)
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
    return '$normalized ${S.current.tr('unit.kg')}';
  }

  Future<void> _showInvoicePreview(
    BuildContext context, {
    required List<SaleItemEntity> cartItems,
    required double total,
    required String paymentMethod,
    required String notes,
    required dynamic store,
    required String invoiceNo,
    SaleEntity? saleForPrint,
  }) async {
    final settings = store.settings;
    await showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 420,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDCE7E4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if ((settings.logoPath as String?) != null &&
                  (settings.logoPath as String).isNotEmpty) ...[
                Center(
                  child: Image.file(
                    File(settings.logoPath as String),
                    height: 64,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Center(
                child: Text(
                  settings.marketName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if ((settings.address as String).trim().isNotEmpty)
                Center(
                  child: Text(
                    settings.address,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4E615D),
                    ),
                  ),
                ),
              if ((settings.phone as String).trim().isNotEmpty)
                Center(
                  child: Text(
                    settings.phone,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF4E615D),
                    ),
                  ),
                ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  S.current.tr('pos.invoice_label', {'value': invoiceNo}),
                ),
              ),
              Center(
                child: Text(
                  S.current.tr('pos.date_label', {
                    'value': formatDateTime(DateTime.now()),
                  }),
                ),
              ),
              const Divider(height: 24),
              ...cartItems.map((item) {
                final name = store.productNameById(item.productId);
                final product = store.products.firstWhere(
                  (p) => p.id == item.productId,
                  orElse: () => ProductEntity(
                    id: 0,
                    name: '',
                    purchasePrice: 0,
                    salePrice: 0,
                    currentQty: 0,
                    minQty: 0,
                  ),
                );
                final vegetablesCategory = store.categories.where(
                  (c) => c.name.trim().toLowerCase() == 'vegetables',
                );
                final vegetablesCategoryId = vegetablesCategory.isEmpty
                    ? null
                    : vegetablesCategory.first.id;
                final isVegetable =
                    vegetablesCategoryId != null &&
                    product.categoryId == vegetablesCategoryId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      Text(
                        isVegetable
                            ? '${_formatQtyValue(item.qty, asKg: true)} x ${formatMoney(item.unitPrice)}'
                            : '${item.qty.toStringAsFixed(0)} x ${formatMoney(item.unitPrice)}',
                        style: const TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formatMoney(item.lineTotal),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                );
              }),
              const Divider(height: 22),
              Row(
                children: [
                  Text(S.current.tr('common.payment')),
                  const Spacer(),
                  Text(S.current.paymentMethodLabel(paymentMethod)),
                ],
              ),
              if (notes.isNotEmpty) ...[
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(S.current.tr('common.notes')),
                    const SizedBox(width: 10),
                    Expanded(child: Text(notes)),
                  ],
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    S.current.tr('receipt.total'),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    formatMoney(total),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if ((settings.receiptFooter as String).trim().isNotEmpty) ...[
                Center(
                  child: Text(
                    settings.receiptFooter,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF566865),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (saleForPrint != null) ...[
                    FilledButton.icon(
                      onPressed: () async {
                        final printResult = await receiptPrintService
                            .printSaleReceipt(
                              sale: saleForPrint,
                              settings: settings,
                              resolveProductName: store.productNameById,
                            );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(printResult.message)),
                        );
                      },
                      icon: const Icon(Icons.print_rounded),
                      label: Text(S.current.tr('pos.print_and_close')),
                    ),
                    const SizedBox(width: 10),
                  ],
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(S.current.tr('common.close')),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
