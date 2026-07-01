import 'dart:async';
import 'dart:math';

import '../../../l10n/s.dart';
import '../../auth/domain/user_role.dart';
import '../data/local_database.dart';
import '../models/domain_enums.dart';
import '../models/entities.dart';
import '../services/barcode_label_service.dart';
import '../services/cloud_sync_service.dart';

class MockStore {
  MockStore() {
    categories = [];

    products = [];

    suppliers = [];

    users = [
      UserEntity(
        id: 1,
        fullName: 'System Admin',
        username: 'admin',
        passwordHash: 'admin123',
        role: UserRole.admin,
      ),
      UserEntity(
        id: 2,
        fullName: 'Store Manager',
        username: 'manager',
        passwordHash: 'manager123',
        role: UserRole.manager,
      ),
      UserEntity(
        id: 3,
        fullName: 'Cashier One',
        username: 'cashier',
        passwordHash: 'cashier123',
        role: UserRole.cashier,
      ),
    ];

    sales = [];
    saleReturns = [];
    purchases = [];
    alerts = _buildAlerts();
    settings = SettingsEntity(
      marketName: 'Sunrise Market',
      address: 'Main Road',
      phone: '555-9000',
      receiptFooter: 'Visit again soon.',
    );
  }

  late List<CategoryEntity> categories;
  late List<ProductEntity> products;
  late List<SupplierEntity> suppliers;
  late List<PurchaseEntity> purchases;
  late List<SaleEntity> sales;
  late List<SaleReturnEntity> saleReturns;
  late List<UserEntity> users;
  late List<AlertEntity> alerts;
  late SettingsEntity settings;

  Future<void> initializeFromDb() async {
    await LocalDatabase.instance.seedIfEmpty(
      categories: categories,
      products: products,
      users: users,
      suppliers: suppliers,
      settings: settings,
    );
    categories = await LocalDatabase.instance.fetchCategories();
    products = await LocalDatabase.instance.fetchProducts();
    users = await LocalDatabase.instance.fetchUsers();
    suppliers = await LocalDatabase.instance.fetchSuppliers();
    purchases = await LocalDatabase.instance.fetchPurchases();
    sales = await LocalDatabase.instance.fetchSales();
    saleReturns = await LocalDatabase.instance.fetchSaleReturns();
    settings = await LocalDatabase.instance.fetchSettings();
    alerts = await LocalDatabase.instance.fetchAlerts();
    await _syncLowStockAlerts();
    // Push current catalog to the cloud on startup so phones are up to date.
    CloudSyncService.instance.scheduleSync(products);
  }

  int _nextId(List<int> ids) => ids.isEmpty ? 1 : ids.reduce(max) + 1;

  void _persistProducts() {
    unawaited(LocalDatabase.instance.replaceProducts(products));
  }

  UserEntity? authenticate(String username, String password) {
    for (final user in users) {
      if (user.username == username &&
          user.passwordHash == password &&
          user.isActive) {
        return user;
      }
    }
    return null;
  }

  List<AlertEntity> _buildAlerts() {
    return [
      for (final product in products.where((p) => p.isLowStock))
        AlertEntity(
          id: product.id,
          productId: product.id,
          alertType: AlertType.lowStock,
          message: S.current.tr('alerts.low_stock_message', {
            'name': product.name,
          }),
          createdAt: DateTime.now().subtract(const Duration(hours: 4)),
          isResolved: false,
        ),
    ];
  }

  String? validateUniqueBarcode(String barcode, {int? excludeId}) {
    if (barcode.isEmpty) return null;
    for (final product in products) {
      if (product.barcode == barcode && product.id != excludeId) {
        return S.current.tr('errors.unique_barcode');
      }
    }
    return null;
  }

  String? validateUniqueUsername(String username, {int? excludeId}) {
    for (final user in users) {
      if (user.username == username && user.id != excludeId) {
        return S.current.tr('errors.unique_username');
      }
    }
    return null;
  }

  void upsertCategory({
    int? id,
    required String name,
    required String description,
    required bool isActive,
  }) {
    if (id == null) {
      final created = CategoryEntity(
        id: _nextId(categories.map((e) => e.id).toList()),
        name: name,
        description: description,
        isActive: isActive,
      );
      categories.add(created);
      unawaited(LocalDatabase.instance.upsertCategory(created));
      return;
    }
    categories = categories
        .map(
          (e) => e.id == id
              ? CategoryEntity(
                  id: id,
                  name: name,
                  description: description,
                  isActive: isActive,
                )
              : e,
        )
        .toList();
    unawaited(
      LocalDatabase.instance.upsertCategory(
        categories.firstWhere((c) => c.id == id),
      ),
    );
  }

  void upsertProduct(ProductFormModel form) {
    final normalizedBarcode = form.barcode.trim().isEmpty
        ? null
        : form.barcode.trim();
    final normalizedImagePath = form.imagePath.trim().isEmpty
        ? null
        : form.imagePath.trim();
    if (form.id == null) {
      final created = ProductEntity(
        id: _nextId(products.map((e) => e.id).toList()),
        name: form.name.trim(),
        barcode: normalizedBarcode,
        purchasePrice: form.purchasePrice,
        salePrice: form.salePrice,
        currentQty: form.currentQty,
        categoryId: form.categoryId,
        expiryDate: form.expiryDate,
        minQty: form.minQty,
        isActive: form.isActive,
        isDeleted: form.isDeleted,
        imagePath: normalizedImagePath,
      );
      products.add(created);
      unawaited(LocalDatabase.instance.upsertProduct(created));
    } else {
      products = products
          .map(
            (e) => e.id == form.id
                ? ProductEntity(
                    id: e.id,
                    name: form.name.trim(),
                    barcode: normalizedBarcode,
                    purchasePrice: form.purchasePrice,
                    salePrice: form.salePrice,
                    currentQty: form.manualAdjustQty
                        ? form.currentQty
                        : e.currentQty,
                    categoryId: form.categoryId,
                    expiryDate: form.expiryDate,
                    minQty: form.minQty,
                    isActive: form.isActive,
                    isDeleted: form.isDeleted,
                    imagePath: normalizedImagePath,
                  )
                : e,
          )
          .toList();
      unawaited(
        LocalDatabase.instance.upsertProduct(
          products.firstWhere((p) => p.id == form.id),
        ),
      );
    }
    unawaited(_syncLowStockAlerts());
    CloudSyncService.instance.scheduleSync(products);
  }

  /// Ensures [productId] has a barcode, generating a unique internal EAN-13
  /// code if it has none, then persisting it. Returns the barcode so it can be
  /// printed and scanned at the POS afterwards.
  String ensureProductBarcode(int productId) {
    final product = products.firstWhere((p) => p.id == productId);
    final existing = (product.barcode ?? '').trim();
    if (existing.isNotEmpty) return existing;

    final generated = _generateUniqueBarcode(productId);
    products = products
        .map(
          (e) => e.id == productId
              ? ProductEntity(
                  id: e.id,
                  name: e.name,
                  barcode: generated,
                  purchasePrice: e.purchasePrice,
                  salePrice: e.salePrice,
                  currentQty: e.currentQty,
                  categoryId: e.categoryId,
                  expiryDate: e.expiryDate,
                  minQty: e.minQty,
                  isActive: e.isActive,
                  isDeleted: e.isDeleted,
                  imagePath: e.imagePath,
                )
              : e,
        )
        .toList();
    unawaited(
      LocalDatabase.instance.upsertProduct(
        products.firstWhere((p) => p.id == productId),
      ),
    );
    return generated;
  }

  String _generateUniqueBarcode(int productId) {
    // Internal EAN-13: prefix "20" (reserved for in-store use) + 10-digit body
    // derived from the product id + check digit. Falls forward on collisions.
    var seed = productId;
    while (true) {
      final body = '20${seed.toString().padLeft(10, '0')}';
      final code = '$body${ean13CheckDigit(body)}';
      final clash = products.any((p) => p.barcode == code);
      if (!clash) return code;
      seed += 1;
    }
  }

  void upsertSupplier(SupplierFormModel form) {
    if (form.id == null) {
      final created = SupplierEntity(
        id: _nextId(suppliers.map((e) => e.id).toList()),
        name: form.name.trim(),
        phone: form.phone.trim(),
        address: form.address.trim(),
        notes: form.notes.trim(),
        isActive: form.isActive,
      );
      suppliers.add(created);
      unawaited(LocalDatabase.instance.upsertSupplier(created));
      return;
    }
    suppliers = suppliers
        .map(
          (e) => e.id == form.id
              ? SupplierEntity(
                  id: e.id,
                  name: form.name.trim(),
                  phone: form.phone.trim(),
                  address: form.address.trim(),
                  notes: form.notes.trim(),
                  isActive: form.isActive,
                )
              : e,
        )
        .toList();
    unawaited(
      LocalDatabase.instance.upsertSupplier(
        suppliers.firstWhere((s) => s.id == form.id),
      ),
    );
  }

  Future<String?> deleteProduct(int id) async {
    final usedInSales = sales.any((s) => s.items.any((i) => i.productId == id));
    final usedInPurchases = purchases.any(
      (p) => p.items.any((i) => i.productId == id),
    );
    final usedInReturns = saleReturns.any(
      (r) => r.items.any((i) => i.productId == id),
    );

    final isReferenced = usedInSales || usedInPurchases || usedInReturns;

    if (isReferenced) {
      // Soft delete
      products = products
          .map(
            (p) => p.id == id
                ? ProductEntity(
                    id: p.id,
                    name: p.name,
                    barcode: p.barcode,
                    purchasePrice: p.purchasePrice,
                    salePrice: p.salePrice,
                    currentQty: p.currentQty,
                    categoryId: p.categoryId,
                    expiryDate: p.expiryDate,
                    minQty: p.minQty,
                    isActive: p.isActive,
                    isDeleted: true,
                    imagePath: p.imagePath,
                  )
                : p,
          )
          .toList();
      await LocalDatabase.instance.softDeleteProduct(id);

      // Resolve any outstanding low stock alerts for the soft-deleted product
      final alertsToResolve = alerts
          .where((a) => a.productId == id && !a.isResolved)
          .toList();
      for (final a in alertsToResolve) {
        resolveAlert(a.id, true);
      }
      return null;
    }

    try {
      await LocalDatabase.instance.deleteAlertsByProductId(id);
      await LocalDatabase.instance.deleteProduct(id);
    } catch (e) {
      if (e.toString().contains('FOREIGN KEY constraint failed')) {
        return S.current.tr('errors.delete_referenced_product');
      }
      return S.current.tr('errors.db_generic', {'error': '$e'});
    }

    products.removeWhere((p) => p.id == id);
    alerts.removeWhere((a) => a.productId == id);
    CloudSyncService.instance.scheduleSync(products);
    return null;
  }

  Future<String?> deleteCategory(int id) async {
    final hasProducts = products.any((p) => p.categoryId == id);
    if (hasProducts) {
      return S.current.tr('errors.delete_category_linked');
    }
    categories.removeWhere((c) => c.id == id);
    await LocalDatabase.instance.deleteCategory(id);
    return null;
  }

  Future<String?> deleteSupplier(int id) async {
    final linkedPurchase = purchases.any((p) => p.supplierId == id);
    if (linkedPurchase) {
      return S.current.tr('errors.delete_supplier_linked');
    }
    suppliers.removeWhere((s) => s.id == id);
    await LocalDatabase.instance.deleteSupplier(id);
    return null;
  }

  Future<String?> deleteUser(int id) async {
    final target = users.firstWhere(
      (u) => u.id == id,
      orElse: () => users.first,
    );
    final adminCount = users.where((u) => u.role == UserRole.admin).length;
    if (target.role == UserRole.admin && adminCount <= 1) {
      return S.current.tr('errors.delete_last_admin');
    }
    users.removeWhere((u) => u.id == id);
    await LocalDatabase.instance.deleteUser(id);
    return null;
  }

  void upsertUser({
    int? id,
    required String fullName,
    required String username,
    required String password,
    required UserRole role,
    required bool isActive,
  }) {
    if (id == null) {
      final created = UserEntity(
        id: _nextId(users.map((e) => e.id).toList()),
        fullName: fullName.trim(),
        username: username.trim(),
        passwordHash: password,
        role: role,
        isActive: isActive,
      );
      users.add(created);
      unawaited(LocalDatabase.instance.upsertUser(created));
      return;
    }
    users = users
        .map(
          (e) => e.id == id
              ? UserEntity(
                  id: e.id,
                  fullName: fullName.trim(),
                  username: username.trim(),
                  passwordHash: password.isEmpty ? e.passwordHash : password,
                  role: role,
                  isActive: isActive,
                )
              : e,
        )
        .toList();
    unawaited(
      LocalDatabase.instance.upsertUser(users.firstWhere((u) => u.id == id)),
    );
  }

  void upsertPurchase(PurchaseDraftModel draft, int createdByUserId) {
    final purchase = PurchaseEntity(
      id: draft.id ?? _nextId(purchases.map((e) => e.id).toList()),
      supplierId: draft.supplierId!,
      invoiceNo: draft.invoiceNo.trim(),
      purchaseDateTime: draft.purchaseDateTime,
      items: draft.items,
      notes: draft.notes.trim(),
      status: draft.status,
      createdByUserId: createdByUserId,
    );

    final alreadyExists = purchases.any((p) => p.id == purchase.id);
    if (alreadyExists) {
      purchases = purchases
          .map((p) => p.id == purchase.id ? purchase : p)
          .toList();
    } else {
      purchases.add(purchase);
    }
    unawaited(LocalDatabase.instance.upsertPurchase(purchase));

    if (purchase.status == PurchaseStatus.posted) {
      for (final item in purchase.items) {
        products = products
            .map(
              (p) => p.id == item.productId
                  ? ProductEntity(
                      id: p.id,
                      name: p.name,
                      barcode: p.barcode,
                      purchasePrice: item.unitCost,
                      salePrice: p.salePrice,
                      currentQty: p.currentQty + item.qty,
                      categoryId: p.categoryId,
                      expiryDate: p.expiryDate,
                      minQty: p.minQty,
                      isActive: p.isActive,
                      imagePath: p.imagePath,
                    )
                  : p,
            )
            .toList();
      }
      _persistProducts();
    }
    unawaited(_syncLowStockAlerts());
  }

  bool cancelPurchase(int purchaseId) {
    final purchase = purchases.firstWhere((p) => p.id == purchaseId);
    if (purchase.status == PurchaseStatus.canceled) return true;

    var canCancel = true;
    for (final item in purchase.items) {
      final product = products.firstWhere((p) => p.id == item.productId);
      if (product.currentQty < item.qty) {
        canCancel = false;
      }
    }
    if (!canCancel) return false;

    purchases = purchases
        .map(
          (p) => p.id == purchaseId
              ? PurchaseEntity(
                  id: p.id,
                  supplierId: p.supplierId,
                  invoiceNo: p.invoiceNo,
                  purchaseDateTime: p.purchaseDateTime,
                  items: p.items,
                  status: PurchaseStatus.canceled,
                  createdByUserId: p.createdByUserId,
                  notes: p.notes,
                )
              : p,
        )
        .toList();
    unawaited(LocalDatabase.instance.cancelPurchase(purchaseId));

    for (final item in purchase.items) {
      products = products
          .map(
            (p) => p.id == item.productId
                ? ProductEntity(
                    id: p.id,
                    name: p.name,
                    barcode: p.barcode,
                    purchasePrice: p.purchasePrice,
                    salePrice: p.salePrice,
                    currentQty: p.currentQty - item.qty,
                    categoryId: p.categoryId,
                    expiryDate: p.expiryDate,
                    minQty: p.minQty,
                    isActive: p.isActive,
                    imagePath: p.imagePath,
                  )
                : p,
          )
          .toList();
    }
    _persistProducts();
    unawaited(_syncLowStockAlerts());
    return true;
  }

  SaleEntity createSale({
    required List<SaleItemEntity> items,
    required String paymentMethod,
    required String notes,
    required int createdByUserId,
  }) {
    final saleId = _nextId(sales.map((e) => e.id).toList());
    final sale = SaleEntity(
      id: saleId,
      invoiceNo: 'S-${DateTime.now().millisecondsSinceEpoch}',
      saleDateTime: DateTime.now(),
      items: items,
      paymentMethod: paymentMethod,
      notes: notes,
      createdByUserId: createdByUserId,
      status: SaleStatus.paid,
    );
    sales.insert(0, sale);
    unawaited(LocalDatabase.instance.upsertSale(sale));

    for (final item in items) {
      products = products
          .map(
            (p) => p.id == item.productId
                ? ProductEntity(
                    id: p.id,
                    name: p.name,
                    barcode: p.barcode,
                    purchasePrice: p.purchasePrice,
                    salePrice: p.salePrice,
                    currentQty: p.currentQty - item.qty,
                    categoryId: p.categoryId,
                    expiryDate: p.expiryDate,
                    minQty: p.minQty,
                    isActive: p.isActive,
                    imagePath: p.imagePath,
                  )
                : p,
          )
          .toList();
    }
    _persistProducts();
    unawaited(_syncLowStockAlerts());
    CloudSyncService.instance.scheduleSync(products);
    return sale;
  }

  bool voidSale(int saleId, String reason) {
    final sale = sales.firstWhere((s) => s.id == saleId);
    if (sale.status == SaleStatus.voided) return true;

    for (final item in sale.items) {
      products = products
          .map(
            (p) => p.id == item.productId
                ? ProductEntity(
                    id: p.id,
                    name: p.name,
                    barcode: p.barcode,
                    purchasePrice: p.purchasePrice,
                    salePrice: p.salePrice,
                    currentQty: p.currentQty + item.qty,
                    categoryId: p.categoryId,
                    expiryDate: p.expiryDate,
                    minQty: p.minQty,
                    isActive: p.isActive,
                    imagePath: p.imagePath,
                  )
                : p,
          )
          .toList();
    }
    sales = sales
        .map(
          (s) => s.id == saleId
              ? SaleEntity(
                  id: s.id,
                  invoiceNo: s.invoiceNo,
                  saleDateTime: s.saleDateTime,
                  items: s.items,
                  paymentMethod: s.paymentMethod,
                  createdByUserId: s.createdByUserId,
                  status: SaleStatus.voided,
                  notes: s.notes,
                  voidReason: reason,
                )
              : s,
        )
        .toList();
    final updatedSale = sales.firstWhere((s) => s.id == saleId);
    unawaited(LocalDatabase.instance.upsertSale(updatedSale));
    _persistProducts();
    unawaited(_syncLowStockAlerts());
    return true;
  }

  Future<String?> returnSaleItems({
    required int saleId,
    required List<SaleReturnItemEntity> items,
    required String reason,
    required int processedByUserId,
  }) async {
    final sale = sales.firstWhere((s) => s.id == saleId);
    if (sale.status != SaleStatus.paid) {
      return S.current.tr('errors.only_paid_return');
    }
    if (items.isEmpty) {
      return S.current.tr('errors.return_items_required');
    }

    for (final item in items) {
      if (item.qty <= 0) return S.current.tr('errors.return_qty_positive');
      final soldItem = sale.items.firstWhere(
        (i) => i.productId == item.productId,
      );
      final alreadyReturned = returnedQtyForSaleItem(sale.id, item.productId);
      final remaining = soldItem.qty - alreadyReturned;
      if (item.qty > remaining) {
        return S.current.tr('errors.return_qty_exceeds', {
          'name': productNameById(item.productId),
        });
      }
    }

    final record = SaleReturnEntity(
      id: _nextId(saleReturns.map((e) => e.id).toList()),
      saleId: saleId,
      returnDateTime: DateTime.now(),
      items: items,
      reason: reason.trim(),
      processedByUserId: processedByUserId,
    );
    saleReturns.insert(0, record);
    await LocalDatabase.instance.upsertSaleReturn(record);

    for (final item in items) {
      products = products
          .map(
            (p) => p.id == item.productId
                ? ProductEntity(
                    id: p.id,
                    name: p.name,
                    barcode: p.barcode,
                    purchasePrice: p.purchasePrice,
                    salePrice: p.salePrice,
                    currentQty: p.currentQty + item.qty,
                    categoryId: p.categoryId,
                    expiryDate: p.expiryDate,
                    minQty: p.minQty,
                    isActive: p.isActive,
                    imagePath: p.imagePath,
                  )
                : p,
          )
          .toList();
    }

    _persistProducts();
    await _syncLowStockAlerts();
    return null;
  }

  double returnedQtyForSaleItem(int saleId, int productId) {
    return saleReturns
        .where((r) => r.saleId == saleId)
        .expand((r) => r.items)
        .where((i) => i.productId == productId)
        .fold(0, (sum, i) => sum + i.qty);
  }

  double returnedAmountForSale(int saleId) {
    return saleReturns
        .where((r) => r.saleId == saleId)
        .fold(0, (sum, r) => sum + r.totalReturned);
  }

  double netAmountForSale(int saleId, double gross) {
    return gross - returnedAmountForSale(saleId);
  }

  void resolveAlert(int alertId, bool resolve) {
    alerts = alerts
        .map(
          (a) => a.id == alertId
              ? AlertEntity(
                  id: a.id,
                  productId: a.productId,
                  alertType: a.alertType,
                  message: a.message,
                  createdAt: a.createdAt,
                  isResolved: resolve,
                  resolvedAt: resolve ? DateTime.now() : null,
                )
              : a,
        )
        .toList();
    unawaited(LocalDatabase.instance.resolveAlert(alertId, resolve));
  }

  void updateSettings({
    required String marketName,
    required String address,
    required String phone,
    required String receiptFooter,
    bool updateLogo = false,
    String? logoPath,
  }) {
    settings = SettingsEntity(
      marketName: marketName,
      address: address,
      phone: phone,
      receiptFooter: receiptFooter,
      // When updateLogo is false keep the existing logo; when true use the new
      // value (which may be null to clear the logo).
      logoPath: updateLogo ? logoPath : settings.logoPath,
      updatedAt: DateTime.now(),
    );
    unawaited(LocalDatabase.instance.upsertSettings(settings));
  }

  String userFullNameById(int id) {
    final user = users.firstWhere((u) => u.id == id, orElse: () => users.first);
    return user.fullName;
  }

  String productNameById(int id) {
    final product = products.firstWhere(
      (p) => p.id == id,
      orElse: () => products.first,
    );
    return product.name;
  }

  int? vegetablesCategoryId() {
    for (final category in categories) {
      if (category.name.trim().toLowerCase() == 'vegetables') {
        return category.id;
      }
    }
    return null;
  }

  Future<void> _syncLowStockAlerts() async {
    final now = DateTime.now();
    final lowStockProducts = products
        .where((p) => p.isActive && p.isLowStock && !p.isDeleted)
        .toList();
    final lowStockProductIds = lowStockProducts.map((p) => p.id).toSet();

    for (final product in lowStockProducts) {
      final existing = alerts.where(
        (a) =>
            a.productId == product.id &&
            a.alertType == AlertType.lowStock &&
            !a.isResolved,
      );
      if (existing.isNotEmpty) continue;
      final created = AlertEntity(
        id: _nextId(alerts.map((e) => e.id).toList()),
        productId: product.id,
        alertType: AlertType.lowStock,
        message: S.current.tr('alerts.low_stock_message', {
          'name': product.name,
        }),
        createdAt: now,
        isResolved: false,
      );
      alerts.insert(0, created);
      await LocalDatabase.instance.upsertAlert(created);
    }

    for (var i = 0; i < alerts.length; i++) {
      final alert = alerts[i];
      if (alert.alertType != AlertType.lowStock || alert.isResolved) continue;
      if (lowStockProductIds.contains(alert.productId)) continue;
      final resolvedAlert = AlertEntity(
        id: alert.id,
        productId: alert.productId,
        alertType: alert.alertType,
        message: alert.message,
        createdAt: alert.createdAt,
        isResolved: true,
        resolvedAt: now,
      );
      alerts[i] = resolvedAlert;
      await LocalDatabase.instance.resolveAlert(alert.id, true);
    }
  }
}
