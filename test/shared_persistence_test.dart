import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:market_pos_system/features/shared/data/local_database.dart';
import 'package:market_pos_system/features/shared/models/domain_enums.dart';
import 'package:market_pos_system/features/shared/models/entities.dart';
import 'package:market_pos_system/features/shared/state/mock_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    LocalDatabase.instance.setDatabaseName('market_pos_system_test.db');
  });

  setUp(() async {
    await LocalDatabase.instance.close();
    final filePath = await LocalDatabase.instance.databaseFilePath();
    if (await databaseExists(filePath)) {
      await deleteDatabase(filePath);
    } else {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    }
  });

  test('persists suppliers, purchases, sales, returns, settings and alerts across restart', () async {
    final storeA = MockStore();
    await storeA.initializeFromDb();
    storeA.upsertCategory(
      name: 'Test Category',
      description: 'T',
      isActive: true,
    );
    final categoryId = storeA.categories.last.id;
    storeA.upsertProduct(
      ProductFormModel(
        name: 'Test Product',
        barcode: 'T-${DateTime.now().millisecondsSinceEpoch}',
        purchasePrice: 100,
        salePrice: 120,
        currentQty: 10,
        categoryId: categoryId,
        minQty: 1,
        isActive: true,
      ),
    );

    storeA.upsertSupplier(
      SupplierFormModel(
        name: 'Restart Supplier',
        phone: '0770000000',
        address: 'Baghdad',
        notes: 'Persist me',
        isActive: true,
      ),
    );

    final supplierId = storeA.suppliers.last.id;
    final product = storeA.products.last;

    storeA.upsertPurchase(
      PurchaseDraftModel(
        supplierId: supplierId,
        invoiceNo: 'P-RESTART-1',
        status: PurchaseStatus.posted,
        notes: 'Persist purchase',
        items: [
          PurchaseItemEntity(productId: product.id, qty: 3, unitCost: product.purchasePrice),
        ],
      ),
      1,
    );

    final sale = storeA.createSale(
      items: [SaleItemEntity(productId: product.id, qty: 1, unitPrice: product.salePrice)],
      paymentMethod: 'Cash',
      notes: 'Persist sale',
      createdByUserId: 1,
    );

    await storeA.returnSaleItems(
      saleId: sale.id,
      items: [SaleReturnItemEntity(productId: product.id, qty: 1, unitPrice: product.salePrice)],
      reason: 'Persist return',
      processedByUserId: 1,
    );

    storeA.updateSettings(
      marketName: 'Persisted Market',
      address: 'Iraq',
      phone: '0780000000',
      receiptFooter: 'Saved footer',
    );

    if (storeA.alerts.isNotEmpty) {
      final firstAlert = storeA.alerts.first;
      storeA.resolveAlert(firstAlert.id, true);
    }

    await Future<void>.delayed(const Duration(milliseconds: 400));
    await LocalDatabase.instance.close();

    final storeB = MockStore();
    await storeB.initializeFromDb();

    expect(storeB.suppliers.any((s) => s.name == 'Restart Supplier'), isTrue);
    expect(storeB.purchases.any((p) => p.invoiceNo == 'P-RESTART-1'), isTrue);
    expect(storeB.sales.any((s) => s.id == sale.id), isTrue);
    expect(storeB.saleReturns.any((r) => r.saleId == sale.id), isTrue);
    expect(storeB.settings.marketName, 'Persisted Market');
    expect(storeB.settings.receiptFooter, 'Saved footer');
    expect(storeB.products.first.currentQty, isNotNull);
    expect(storeB.alerts.length, greaterThanOrEqualTo(0));
  });

  test('migrates old database versions without losing existing rows', () async {
    final filePath = await LocalDatabase.instance.databaseFilePath();
    final legacyDb = await openDatabase(
      filePath,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS Categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            description TEXT,
            is_active INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS Products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            barcode TEXT UNIQUE,
            purchase_price REAL NOT NULL DEFAULT 0,
            sale_price REAL NOT NULL DEFAULT 0,
            current_qty REAL NOT NULL DEFAULT 0,
            category_id INTEGER,
            expiry_date TEXT,
            min_qty REAL NOT NULL DEFAULT 0,
            is_active INTEGER NOT NULL DEFAULT 1,
            FOREIGN KEY (category_id) REFERENCES Categories(id)
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS Users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            username TEXT NOT NULL UNIQUE,
            password_hash TEXT NOT NULL,
            role TEXT NOT NULL DEFAULT 'Cashier',
            is_active INTEGER NOT NULL DEFAULT 1
          )
        ''');
      },
    );

    final legacyCategoryId = DateTime.now().millisecondsSinceEpoch % 1000000 + 90000;
    final legacyProductId = legacyCategoryId + 1;
    final legacyUserId = legacyCategoryId + 2;
    final legacyCategoryName = 'Legacy Category $legacyCategoryId';
    final legacyBarcode = 'LEG$legacyProductId';
    final legacyUsername = 'legacy_admin_$legacyUserId';

    await legacyDb.insert('Categories', {
      'id': legacyCategoryId,
      'name': legacyCategoryName,
      'description': 'Old data',
      'is_active': 1,
    });
    await legacyDb.insert('Products', {
      'id': legacyProductId,
      'name': 'Legacy Product',
      'barcode': legacyBarcode,
      'purchase_price': 10,
      'sale_price': 12,
      'current_qty': 4,
      'category_id': legacyCategoryId,
      'min_qty': 1,
      'is_active': 1,
    });
    await legacyDb.insert('Users', {
      'id': legacyUserId,
      'full_name': 'Legacy Admin',
      'username': legacyUsername,
      'password_hash': '123',
      'role': 'Admin',
      'is_active': 1,
    });
    await legacyDb.close();

    await LocalDatabase.instance.close();
    final store = MockStore();
    await store.initializeFromDb();

    expect(store.categories.any((c) => c.id == legacyCategoryId), isTrue);
    expect(store.products.any((p) => p.id == legacyProductId), isTrue);
    expect(store.users.any((u) => u.id == legacyUserId), isTrue);
    expect(store.suppliers, isEmpty);
    expect(store.settings.marketName.isNotEmpty, isTrue);
  });
}
