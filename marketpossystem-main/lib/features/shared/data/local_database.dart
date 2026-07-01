import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../auth/domain/user_role.dart';
import '../models/domain_enums.dart';
import '../models/entities.dart';

class LocalDatabase {
  LocalDatabase._();
  static final instance = LocalDatabase._();

  Database? _db;
  String _databaseName = 'market_pos_system.db';

  /// Invoked after each outbox enqueue so the sync service can schedule a
  /// flush. Set by [SyncService]; null until wired.
  void Function()? onOutboxChanged;

  void setDatabaseName(String fileName) {
    _databaseName = fileName;
  }

  Future<String> databaseFilePath() async {
    final dbPath = await getDatabasesPath();
    return p.join(dbPath, _databaseName);
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    final fullPath = await databaseFilePath();
    _db = await openDatabase(
      fullPath,
      version: 4,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _createCoreTables(db);
        await _createSalesTables(db);
        await _createWarehouseTables(db);
        await _createSettingsAndAlertsTables(db);
        await _createSyncTables(db);
        await _createIndexes(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSalesTables(db);
        }
        if (oldVersion < 3) {
          await _createSalesTables(db);
          await _createWarehouseTables(db);
          await _createSettingsAndAlertsTables(db);
          await _createIndexes(db);
        }
        if (oldVersion < 4) {
          await _createSyncTables(db);
        }
        await _ensureColumns(db);
      },
      onOpen: (db) async {
        await _ensureColumns(db);
      },
    );
    return _db!;
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }

  Future<void> _createCoreTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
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
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        updated_at TEXT NOT NULL DEFAULT (datetime('now')),
        is_active INTEGER NOT NULL DEFAULT 1,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        image_path TEXT,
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
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  Future<void> _createSalesTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_no TEXT NOT NULL UNIQUE,
        sale_datetime TEXT NOT NULL,
        total_final REAL NOT NULL DEFAULT 0,
        payment_method TEXT NOT NULL,
        created_by_user_id INTEGER NOT NULL,
        status TEXT NOT NULL DEFAULT 'PAID',
        notes TEXT,
        void_reason TEXT,
        FOREIGN KEY (created_by_user_id) REFERENCES Users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS SaleItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        qty REAL NOT NULL,
        unit_price REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES Sales(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Products(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS SaleReturns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        return_datetime TEXT NOT NULL,
        reason TEXT NOT NULL,
        processed_by_user_id INTEGER NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES Sales(id) ON DELETE CASCADE,
        FOREIGN KEY (processed_by_user_id) REFERENCES Users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS SaleReturnItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_return_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        qty REAL NOT NULL,
        unit_price REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (sale_return_id) REFERENCES SaleReturns(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Products(id)
      )
    ''');
  }

  Future<void> _createWarehouseTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        notes TEXT,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Purchases (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER,
        invoice_no TEXT,
        purchase_datetime TEXT NOT NULL DEFAULT (datetime('now')),
        total_amount REAL NOT NULL DEFAULT 0,
        notes TEXT,
        created_by_user_id INTEGER,
        status TEXT NOT NULL DEFAULT 'POSTED',
        FOREIGN KEY (supplier_id) REFERENCES Suppliers(id),
        FOREIGN KEY (created_by_user_id) REFERENCES Users(id)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS PurchaseItems (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        purchase_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        qty REAL NOT NULL,
        unit_cost REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (purchase_id) REFERENCES Purchases(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES Products(id)
      )
    ''');
  }

  Future<void> _createSettingsAndAlertsTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        market_name TEXT NOT NULL,
        address TEXT,
        phone TEXT,
        receipt_footer TEXT,
        updated_at TEXT NOT NULL DEFAULT (datetime('now'))
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS Alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        alert_type TEXT NOT NULL,
        message TEXT NOT NULL,
        is_resolved INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL DEFAULT (datetime('now')),
        resolved_at TEXT,
        FOREIGN KEY (product_id) REFERENCES Products(id)
      )
    ''');
  }

  Future<void> _createSyncTables(Database db) async {
    // Append-only change log. Every local mutation enqueues one event here
    // (in the same transaction as the row write) so it can be pushed to the
    // server later, in order. Handles inserts, updates AND hard deletes.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS SyncOutbox (
        seq INTEGER PRIMARY KEY AUTOINCREMENT,
        entity TEXT NOT NULL,
        op TEXT NOT NULL,
        client_id INTEGER NOT NULL,
        payload TEXT,
        occurred_at TEXT NOT NULL DEFAULT (datetime('now')),
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_outbox_pending ON SyncOutbox(synced, seq)',
    );
    // Single-row table holding this till's pairing + sync cursor.
    await db.execute('''
      CREATE TABLE IF NOT EXISTS SyncState (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        server_base_url TEXT,
        market_id INTEGER,
        device_id TEXT,
        device_token TEXT,
        last_acked_seq INTEGER NOT NULL DEFAULT 0,
        last_sync_at TEXT
      )
    ''');
  }

  /// Appends one event to the outbox using the given executor (so it commits
  /// atomically with the row write inside the caller's transaction).
  Future<void> _enqueue(
    DatabaseExecutor txn,
    String entity,
    String op,
    int clientId, [
    Map<String, Object?>? payload,
  ]) async {
    await txn.insert('SyncOutbox', {
      'entity': entity,
      'op': op,
      'client_id': clientId,
      'payload': payload == null ? null : jsonEncode(payload),
      'occurred_at': DateTime.now().toIso8601String(),
      'synced': 0,
    });
    onOutboxChanged?.call();
  }

  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_category ON Products(category_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_barcode ON Products(barcode)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_purchases_supplier ON Purchases(supplier_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_purchaseitems_purchase ON PurchaseItems(purchase_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sales_datetime ON Sales(sale_datetime)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_saleitems_sale ON SaleItems(sale_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_alerts_product ON Alerts(product_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_alerts_resolved ON Alerts(is_resolved)',
    );
  }

  Future<void> _ensureColumns(Database db) async {
    await _addColumnIfMissing(db, 'Categories', 'created_at', 'TEXT');
    await _addColumnIfMissing(db, 'Products', 'created_at', 'TEXT');
    await _addColumnIfMissing(db, 'Products', 'updated_at', 'TEXT');
    await _addColumnIfMissing(db, 'Products', 'image_path', 'TEXT');
    await _addColumnIfMissing(
      db,
      'Products',
      'is_deleted',
      'INTEGER NOT NULL DEFAULT 0',
    );
    await _addColumnIfMissing(db, 'Users', 'created_at', 'TEXT');
    await _addColumnIfMissing(
      db,
      'Sales',
      'total_final',
      'REAL NOT NULL DEFAULT 0',
    );
    await db.execute(
      "UPDATE Categories SET created_at = datetime('now') WHERE created_at IS NULL",
    );
    await db.execute(
      "UPDATE Products SET created_at = datetime('now') WHERE created_at IS NULL",
    );
    await db.execute(
      "UPDATE Products SET updated_at = datetime('now') WHERE updated_at IS NULL",
    );
    await db.execute(
      "UPDATE Users SET created_at = datetime('now') WHERE created_at IS NULL",
    );
    await _createIndexes(db);
  }

  Future<void> _addColumnIfMissing(
    Database db,
    String table,
    String column,
    String definition,
  ) async {
    final pragma = await db.rawQuery("PRAGMA table_info($table)");
    final exists = pragma.any((row) => row['name'] == column);
    if (!exists) {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    }
  }

  Future<void> seedIfEmpty({
    required List<CategoryEntity> categories,
    required List<ProductEntity> products,
    required List<UserEntity> users,
    required List<SupplierEntity> suppliers,
    required SettingsEntity settings,
  }) async {
    final db = await database;
    final categoriesCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM Categories'),
        ) ??
        0;
    final productsCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM Products'),
        ) ??
        0;
    final usersCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM Users'),
        ) ??
        0;
    final suppliersCount =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM Suppliers'),
        ) ??
        0;

    if (categoriesCount > 0 ||
        productsCount > 0 ||
        usersCount > 0 ||
        suppliersCount > 0) {
      await ensureSettings(settings);
      return;
    }

    final batch = db.batch();
    for (final c in categories) {
      batch.insert('Categories', {
        'id': c.id,
        'name': c.name,
        'description': c.description,
        'is_active': c.isActive ? 1 : 0,
      });
    }
    for (final p in products) {
      batch.insert('Products', {
        'id': p.id,
        'name': p.name,
        'barcode': p.barcode,
        'purchase_price': p.purchasePrice,
        'sale_price': p.salePrice,
        'current_qty': p.currentQty,
        'category_id': p.categoryId,
        'expiry_date': p.expiryDate?.toIso8601String(),
        'min_qty': p.minQty,
        'is_active': p.isActive ? 1 : 0,
        'is_deleted': p.isDeleted ? 1 : 0,
        'image_path': p.imagePath,
      });
    }
    for (final u in users) {
      batch.insert('Users', {
        'id': u.id,
        'full_name': u.fullName,
        'username': u.username,
        'password_hash': u.passwordHash,
        'role': u.role.label,
        'is_active': u.isActive ? 1 : 0,
      });
    }
    for (final s in suppliers) {
      batch.insert('Suppliers', {
        'id': s.id,
        'name': s.name,
        'phone': s.phone,
        'address': s.address,
        'notes': s.notes,
        'is_active': s.isActive ? 1 : 0,
      });
    }
    batch.insert('Settings', {
      'id': 1,
      'market_name': settings.marketName,
      'address': settings.address,
      'phone': settings.phone,
      'receipt_footer': settings.receiptFooter,
      'updated_at': settings.updatedAt.toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    await batch.commit(noResult: true);
  }

  Future<void> ensureSettings(SettingsEntity defaults) async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM Settings'),
        ) ??
        0;
    if (count > 0) return;
    await db.insert('Settings', {
      'id': 1,
      'market_name': defaults.marketName,
      'address': defaults.address,
      'phone': defaults.phone,
      'receipt_footer': defaults.receiptFooter,
      'updated_at': defaults.updatedAt.toIso8601String(),
    });
  }

  Future<List<CategoryEntity>> fetchCategories() async {
    final db = await database;
    final rows = await db.query('Categories', orderBy: 'id ASC');
    return rows
        .map(
          (r) => CategoryEntity(
            id: r['id'] as int,
            name: (r['name'] as String?) ?? '',
            description: (r['description'] as String?) ?? '',
            isActive: (r['is_active'] as int? ?? 1) == 1,
          ),
        )
        .toList();
  }

  Future<List<ProductEntity>> fetchProducts() async {
    final db = await database;
    final rows = await db.query('Products', orderBy: 'id ASC');
    return rows
        .map(
          (r) => ProductEntity(
            id: r['id'] as int,
            name: (r['name'] as String?) ?? '',
            barcode: r['barcode'] as String?,
            purchasePrice: (r['purchase_price'] as num?)?.toDouble() ?? 0,
            salePrice: (r['sale_price'] as num?)?.toDouble() ?? 0,
            currentQty: (r['current_qty'] as num?)?.toDouble() ?? 0,
            categoryId: r['category_id'] as int?,
            expiryDate: (r['expiry_date'] as String?) == null
                ? null
                : DateTime.tryParse(r['expiry_date'] as String),
            minQty: (r['min_qty'] as num?)?.toDouble() ?? 0,
            isActive: (r['is_active'] as int? ?? 1) == 1,
            isDeleted: (r['is_deleted'] as int? ?? 0) == 1,
            imagePath: r['image_path'] as String?,
          ),
        )
        .toList();
  }

  Future<List<UserEntity>> fetchUsers() async {
    final db = await database;
    final rows = await db.query('Users', orderBy: 'id ASC');
    return rows
        .map(
          (r) => UserEntity(
            id: r['id'] as int,
            fullName: (r['full_name'] as String?) ?? '',
            username: (r['username'] as String?) ?? '',
            passwordHash: (r['password_hash'] as String?) ?? '',
            role: _parseRole((r['role'] as String?) ?? 'Cashier'),
            isActive: (r['is_active'] as int? ?? 1) == 1,
          ),
        )
        .toList();
  }

  Future<List<SupplierEntity>> fetchSuppliers() async {
    final db = await database;
    final rows = await db.query('Suppliers', orderBy: 'id ASC');
    return rows
        .map(
          (r) => SupplierEntity(
            id: r['id'] as int,
            name: (r['name'] as String?) ?? '',
            phone: (r['phone'] as String?) ?? '',
            address: (r['address'] as String?) ?? '',
            notes: (r['notes'] as String?) ?? '',
            isActive: (r['is_active'] as int? ?? 1) == 1,
          ),
        )
        .toList();
  }

  Future<List<PurchaseEntity>> fetchPurchases() async {
    final db = await database;
    final purchaseRows = await db.query(
      'Purchases',
      orderBy: 'purchase_datetime DESC',
    );
    if (purchaseRows.isEmpty) return [];
    final purchaseIds = purchaseRows.map((row) => row['id'] as int).toList();
    final placeholders = List.filled(purchaseIds.length, '?').join(',');
    final itemRows = await db.rawQuery('''
      SELECT purchase_id, product_id, qty, unit_cost
      FROM PurchaseItems
      WHERE purchase_id IN ($placeholders)
      ORDER BY id ASC
      ''', purchaseIds);

    final itemsByPurchase = <int, List<PurchaseItemEntity>>{};
    for (final row in itemRows) {
      final purchaseId = row['purchase_id'] as int;
      final list = itemsByPurchase.putIfAbsent(purchaseId, () => []);
      list.add(
        PurchaseItemEntity(
          productId: row['product_id'] as int,
          qty: (row['qty'] as num).toDouble(),
          unitCost: (row['unit_cost'] as num).toDouble(),
        ),
      );
    }

    return purchaseRows.map((row) {
      final id = row['id'] as int;
      return PurchaseEntity(
        id: id,
        supplierId: row['supplier_id'] as int? ?? 0,
        invoiceNo: (row['invoice_no'] as String?) ?? '',
        purchaseDateTime:
            DateTime.tryParse((row['purchase_datetime'] as String?) ?? '') ??
            DateTime.now(),
        items: itemsByPurchase[id] ?? const [],
        status: _parsePurchaseStatus((row['status'] as String?) ?? 'POSTED'),
        createdByUserId: row['created_by_user_id'] as int? ?? 1,
        notes: (row['notes'] as String?) ?? '',
      );
    }).toList();
  }

  Future<SettingsEntity> fetchSettings() async {
    final db = await database;
    final rows = await db.query('Settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      return SettingsEntity();
    }
    final row = rows.first;
    return SettingsEntity(
      marketName: (row['market_name'] as String?) ?? 'My Market',
      address: (row['address'] as String?) ?? '',
      phone: (row['phone'] as String?) ?? '',
      receiptFooter: (row['receipt_footer'] as String?) ?? '',
      updatedAt:
          DateTime.tryParse((row['updated_at'] as String?) ?? '') ??
          DateTime.now(),
    );
  }

  Future<List<AlertEntity>> fetchAlerts() async {
    final db = await database;
    final rows = await db.query('Alerts', orderBy: 'created_at DESC, id DESC');
    return rows
        .map(
          (r) => AlertEntity(
            id: r['id'] as int,
            productId: r['product_id'] as int,
            alertType: _parseAlertType(
              (r['alert_type'] as String?) ?? 'LOW_STOCK',
            ),
            message: (r['message'] as String?) ?? '',
            createdAt:
                DateTime.tryParse((r['created_at'] as String?) ?? '') ??
                DateTime.now(),
            isResolved: (r['is_resolved'] as int? ?? 0) == 1,
            resolvedAt: (r['resolved_at'] as String?) == null
                ? null
                : DateTime.tryParse(r['resolved_at'] as String),
          ),
        )
        .toList();
  }

  Future<List<SaleEntity>> fetchSales() async {
    final db = await database;
    final salesRows = await db.query('Sales', orderBy: 'sale_datetime DESC');
    if (salesRows.isEmpty) return [];
    final saleIds = salesRows.map((row) => row['id'] as int).toList();
    final placeholders = List.filled(saleIds.length, '?').join(',');
    final itemRows = await db.rawQuery('''
      SELECT sale_id, product_id, qty, unit_price
      FROM SaleItems
      WHERE sale_id IN ($placeholders)
      ORDER BY id ASC
      ''', saleIds);

    final itemsBySale = <int, List<SaleItemEntity>>{};
    for (final row in itemRows) {
      final saleId = row['sale_id'] as int;
      final list = itemsBySale.putIfAbsent(saleId, () => []);
      list.add(
        SaleItemEntity(
          productId: row['product_id'] as int,
          qty: (row['qty'] as num).toDouble(),
          unitPrice: (row['unit_price'] as num).toDouble(),
        ),
      );
    }

    return salesRows.map((row) {
      final id = row['id'] as int;
      return SaleEntity(
        id: id,
        invoiceNo: (row['invoice_no'] as String?) ?? '',
        saleDateTime:
            DateTime.tryParse((row['sale_datetime'] as String?) ?? '') ??
            DateTime.now(),
        items: itemsBySale[id] ?? const [],
        paymentMethod: (row['payment_method'] as String?) ?? 'Cash',
        createdByUserId: row['created_by_user_id'] as int? ?? 1,
        status: _parseSaleStatus((row['status'] as String?) ?? 'PAID'),
        notes: (row['notes'] as String?) ?? '',
        voidReason: (row['void_reason'] as String?) ?? '',
      );
    }).toList();
  }

  Future<List<SaleReturnEntity>> fetchSaleReturns() async {
    final db = await database;
    final returnRows = await db.query(
      'SaleReturns',
      orderBy: 'return_datetime DESC',
    );
    if (returnRows.isEmpty) return [];
    final returnIds = returnRows.map((row) => row['id'] as int).toList();
    final placeholders = List.filled(returnIds.length, '?').join(',');
    final itemRows = await db.rawQuery('''
      SELECT sale_return_id, product_id, qty, unit_price
      FROM SaleReturnItems
      WHERE sale_return_id IN ($placeholders)
      ORDER BY id ASC
      ''', returnIds);

    final itemsByReturn = <int, List<SaleReturnItemEntity>>{};
    for (final row in itemRows) {
      final returnId = row['sale_return_id'] as int;
      final list = itemsByReturn.putIfAbsent(returnId, () => []);
      list.add(
        SaleReturnItemEntity(
          productId: row['product_id'] as int,
          qty: (row['qty'] as num).toDouble(),
          unitPrice: (row['unit_price'] as num).toDouble(),
        ),
      );
    }

    return returnRows.map((row) {
      final id = row['id'] as int;
      return SaleReturnEntity(
        id: id,
        saleId: row['sale_id'] as int,
        returnDateTime:
            DateTime.tryParse((row['return_datetime'] as String?) ?? '') ??
            DateTime.now(),
        items: itemsByReturn[id] ?? const [],
        reason: (row['reason'] as String?) ?? '',
        processedByUserId: row['processed_by_user_id'] as int? ?? 1,
      );
    }).toList();
  }

  Future<void> upsertCategory(CategoryEntity category) async {
    final db = await database;
    final values = {
      'id': category.id,
      'name': category.name,
      'description': category.description,
      'is_active': category.isActive ? 1 : 0,
    };
    await db.transaction((txn) async {
      await txn.insert(
        'Categories',
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(txn, 'category', 'UPSERT', category.id, values);
    });
  }

  Future<void> upsertSupplier(SupplierEntity supplier) async {
    final db = await database;
    final values = {
      'id': supplier.id,
      'name': supplier.name,
      'phone': supplier.phone,
      'address': supplier.address,
      'notes': supplier.notes,
      'is_active': supplier.isActive ? 1 : 0,
    };
    await db.transaction((txn) async {
      await txn.insert(
        'Suppliers',
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(txn, 'supplier', 'UPSERT', supplier.id, values);
    });
  }

  // Full row map for the Products table (includes the local image_path).
  Map<String, Object?> _productRow(ProductEntity product) => {
    'id': product.id,
    'name': product.name,
    'barcode': product.barcode,
    'purchase_price': product.purchasePrice,
    'sale_price': product.salePrice,
    'current_qty': product.currentQty,
    'category_id': product.categoryId,
    'expiry_date': product.expiryDate?.toIso8601String(),
    'min_qty': product.minQty,
    'is_active': product.isActive ? 1 : 0,
    'is_deleted': product.isDeleted ? 1 : 0,
    'image_path': product.imagePath,
  };

  // Sync payload for a product: same as the row, minus image_path (local-only,
  // not synced in v1 per the plan).
  Map<String, Object?> _productPayload(ProductEntity product) =>
      _productRow(product)..remove('image_path');

  Future<void> upsertProduct(ProductEntity product) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'Products',
        _productRow(product),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(
        txn,
        'product',
        'UPSERT',
        product.id,
        _productPayload(product),
      );
    });
  }

  Future<void> replaceProducts(List<ProductEntity> products) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final product in products) {
        await txn.insert(
          'Products',
          _productRow(product),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        await _enqueue(
          txn,
          'product',
          'UPSERT',
          product.id,
          _productPayload(product),
        );
      }
    });
  }

  Future<void> upsertUser(UserEntity user) async {
    final db = await database;
    final values = {
      'id': user.id,
      'full_name': user.fullName,
      'username': user.username,
      'password_hash': user.passwordHash,
      'role': user.role.label,
      'is_active': user.isActive ? 1 : 0,
    };
    await db.transaction((txn) async {
      await txn.insert(
        'Users',
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(txn, 'user', 'UPSERT', user.id, values);
    });
  }

  Map<String, Object?> _purchasePayload(PurchaseEntity purchase) => {
    'supplier_id': purchase.supplierId,
    'invoice_no': purchase.invoiceNo,
    'purchase_datetime': purchase.purchaseDateTime.toIso8601String(),
    'total_amount': purchase.totalAmount,
    'notes': purchase.notes,
    'created_by_user_id': purchase.createdByUserId,
    'status': purchase.status.label,
    'items': [
      for (final item in purchase.items)
        {
          'product_id': item.productId,
          'qty': item.qty,
          'unit_cost': item.unitCost,
          'line_total': item.lineTotal,
        },
    ],
  };

  Future<void> upsertPurchase(PurchaseEntity purchase) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('Purchases', {
        'id': purchase.id,
        'supplier_id': purchase.supplierId,
        'invoice_no': purchase.invoiceNo,
        'purchase_datetime': purchase.purchaseDateTime.toIso8601String(),
        'total_amount': purchase.totalAmount,
        'notes': purchase.notes,
        'created_by_user_id': purchase.createdByUserId,
        'status': purchase.status.label,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.delete(
        'PurchaseItems',
        where: 'purchase_id = ?',
        whereArgs: [purchase.id],
      );
      for (final item in purchase.items) {
        await txn.insert('PurchaseItems', {
          'purchase_id': purchase.id,
          'product_id': item.productId,
          'qty': item.qty,
          'unit_cost': item.unitCost,
          'line_total': item.lineTotal,
        });
      }
      await _enqueue(
        txn,
        'purchase',
        'UPSERT',
        purchase.id,
        _purchasePayload(purchase),
      );
    });
  }

  Future<void> upsertSettings(SettingsEntity settings) async {
    final db = await database;
    final values = {
      'id': 1,
      'market_name': settings.marketName,
      'address': settings.address,
      'phone': settings.phone,
      'receipt_footer': settings.receiptFooter,
      'updated_at': settings.updatedAt.toIso8601String(),
    };
    await db.transaction((txn) async {
      await txn.insert(
        'Settings',
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(txn, 'settings', 'UPSERT', 1, values);
    });
  }

  Future<void> upsertAlert(AlertEntity alert) async {
    final db = await database;
    final values = {
      'id': alert.id,
      'product_id': alert.productId,
      'alert_type': alert.alertType.label,
      'message': alert.message,
      'is_resolved': alert.isResolved ? 1 : 0,
      'created_at': alert.createdAt.toIso8601String(),
      'resolved_at': alert.resolvedAt?.toIso8601String(),
    };
    await db.transaction((txn) async {
      await txn.insert(
        'Alerts',
        values,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await _enqueue(txn, 'alert', 'UPSERT', alert.id, values);
    });
  }

  Future<void> resolveAlert(int id, bool resolved) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'Alerts',
        {
          'is_resolved': resolved ? 1 : 0,
          'resolved_at': resolved ? DateTime.now().toIso8601String() : null,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
      // Re-read the full row so the synced payload reflects current state.
      final rows = await txn.query(
        'Alerts',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        await _enqueue(txn, 'alert', 'UPSERT', id, rows.first);
      }
    });
  }

  Map<String, Object?> _salePayload(SaleEntity sale) => {
    'invoice_no': sale.invoiceNo,
    'sale_datetime': sale.saleDateTime.toIso8601String(),
    'total_final': sale.totalFinal,
    'payment_method': sale.paymentMethod,
    'created_by_user_id': sale.createdByUserId,
    'status': sale.status.label,
    'notes': sale.notes,
    'void_reason': sale.voidReason,
    'items': [
      for (final item in sale.items)
        {
          'product_id': item.productId,
          'qty': item.qty,
          'unit_price': item.unitPrice,
          'line_total': item.lineTotal,
        },
    ],
  };

  Future<void> upsertSale(SaleEntity sale) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('Sales', {
        'id': sale.id,
        'invoice_no': sale.invoiceNo,
        'sale_datetime': sale.saleDateTime.toIso8601String(),
        'payment_method': sale.paymentMethod,
        'created_by_user_id': sale.createdByUserId,
        'status': sale.status.label,
        'notes': sale.notes,
        'void_reason': sale.voidReason,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.delete('SaleItems', where: 'sale_id = ?', whereArgs: [sale.id]);
      for (final item in sale.items) {
        await txn.insert('SaleItems', {
          'sale_id': sale.id,
          'product_id': item.productId,
          'qty': item.qty,
          'unit_price': item.unitPrice,
          'line_total': item.lineTotal,
        });
      }
      await _enqueue(txn, 'sale', 'UPSERT', sale.id, _salePayload(sale));
    });
  }

  Map<String, Object?> _saleReturnPayload(SaleReturnEntity saleReturn) => {
    'sale_id': saleReturn.saleId,
    'return_datetime': saleReturn.returnDateTime.toIso8601String(),
    'reason': saleReturn.reason,
    'processed_by_user_id': saleReturn.processedByUserId,
    'items': [
      for (final item in saleReturn.items)
        {
          'product_id': item.productId,
          'qty': item.qty,
          'unit_price': item.unitPrice,
          'line_total': item.lineTotal,
        },
    ],
  };

  Future<void> upsertSaleReturn(SaleReturnEntity saleReturn) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert('SaleReturns', {
        'id': saleReturn.id,
        'sale_id': saleReturn.saleId,
        'return_datetime': saleReturn.returnDateTime.toIso8601String(),
        'reason': saleReturn.reason,
        'processed_by_user_id': saleReturn.processedByUserId,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await txn.delete(
        'SaleReturnItems',
        where: 'sale_return_id = ?',
        whereArgs: [saleReturn.id],
      );
      for (final item in saleReturn.items) {
        await txn.insert('SaleReturnItems', {
          'sale_return_id': saleReturn.id,
          'product_id': item.productId,
          'qty': item.qty,
          'unit_price': item.unitPrice,
          'line_total': item.lineTotal,
        });
      }
      await _enqueue(
        txn,
        'sale_return',
        'UPSERT',
        saleReturn.id,
        _saleReturnPayload(saleReturn),
      );
    });
  }

  Future<void> softDeleteProduct(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'Products',
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );
      final rows = await txn.query(
        'Products',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isNotEmpty) {
        final payload = Map<String, Object?>.from(rows.first)
          ..remove('image_path');
        await _enqueue(txn, 'product', 'UPSERT', id, payload);
      }
    });
  }

  Future<void> deleteProduct(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('Products', where: 'id = ?', whereArgs: [id]);
      await _enqueue(txn, 'product', 'DELETE', id);
    });
  }

  Future<bool> canDeleteCategory(int id) async {
    final db = await database;
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM Products WHERE category_id = ?',
            [id],
          ),
        ) ??
        0;
    return count == 0;
  }

  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('Categories', where: 'id = ?', whereArgs: [id]);
      await _enqueue(txn, 'category', 'DELETE', id);
    });
  }

  Future<void> deleteUser(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('Users', where: 'id = ?', whereArgs: [id]);
      await _enqueue(txn, 'user', 'DELETE', id);
    });
  }

  Future<void> deleteSupplier(int id) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('Suppliers', where: 'id = ?', whereArgs: [id]);
      await _enqueue(txn, 'supplier', 'DELETE', id);
    });
  }

  // No outbox event: alerts are removed as a side effect of a product hard
  // delete, and the server cascades alert removal when it applies the product
  // DELETE event (keyed by product client_id).
  Future<void> deleteAlertsByProductId(int productId) async {
    final db = await database;
    await db.delete('Alerts', where: 'product_id = ?', whereArgs: [productId]);
  }

  Future<void> clearLowStockAlertsForProduct(int productId) async {
    final db = await database;
    await db.update(
      'Alerts',
      {'is_resolved': 1, 'resolved_at': DateTime.now().toIso8601String()},
      where: 'product_id = ? AND alert_type = ? AND is_resolved = 0',
      whereArgs: [productId, AlertType.lowStock.label],
    );
  }

  Future<void> cancelPurchase(int purchaseId) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'Purchases',
        {'status': PurchaseStatus.canceled.label},
        where: 'id = ?',
        whereArgs: [purchaseId],
      );
      // Re-read header + items so the synced payload is the full document.
      final headerRows = await txn.query(
        'Purchases',
        where: 'id = ?',
        whereArgs: [purchaseId],
        limit: 1,
      );
      if (headerRows.isEmpty) return;
      final itemRows = await txn.query(
        'PurchaseItems',
        where: 'purchase_id = ?',
        whereArgs: [purchaseId],
        orderBy: 'id ASC',
      );
      final payload = Map<String, Object?>.from(headerRows.first)
        ..remove('id')
        ..['items'] = [
          for (final r in itemRows)
            {
              'product_id': r['product_id'],
              'qty': r['qty'],
              'unit_cost': r['unit_cost'],
              'line_total': r['line_total'],
            },
        ];
      await _enqueue(txn, 'purchase', 'UPSERT', purchaseId, payload);
    });
  }

  // ---------------------------------------------------------------------------
  // Sync: outbox + state DAO (consumed by the SyncService in Phase 3 and tests)
  // ---------------------------------------------------------------------------

  /// Pending (unsynced) outbox events in delivery order.
  Future<List<Map<String, Object?>>> pendingOutbox({int limit = 200}) async {
    final db = await database;
    return db.query(
      'SyncOutbox',
      where: 'synced = 0',
      orderBy: 'seq ASC',
      limit: limit,
    );
  }

  Future<int> pendingOutboxCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM SyncOutbox WHERE synced = 0'),
        ) ??
        0;
  }

  /// Marks every event up to and including [seq] as acknowledged by the server.
  Future<void> markOutboxSyncedThrough(int seq) async {
    final db = await database;
    await db.update(
      'SyncOutbox',
      {'synced': 1},
      where: 'seq <= ?',
      whereArgs: [seq],
    );
  }

  /// Removes acknowledged events, keeping the table small.
  Future<void> pruneSyncedOutbox() async {
    final db = await database;
    await db.delete('SyncOutbox', where: 'synced = 1');
  }

  Future<Map<String, Object?>?> readSyncState() async {
    final db = await database;
    final rows = await db.query('SyncState', where: 'id = 1', limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> savePairing({
    required String serverBaseUrl,
    required int marketId,
    required String deviceId,
    required String deviceToken,
  }) async {
    final db = await database;
    await db.insert('SyncState', {
      'id': 1,
      'server_base_url': serverBaseUrl,
      'market_id': marketId,
      'device_id': deviceId,
      'device_token': deviceToken,
      'last_acked_seq': 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  /// Seeds the outbox with an UPSERT for every existing row, so a freshly
  /// paired till uploads its entire current dataset on first sync (plan §5.5).
  /// Ordered roughly by dependency (parents before children).
  Future<void> seedOutboxBackfill() async {
    final categories = await fetchCategories();
    final suppliers = await fetchSuppliers();
    final users = await fetchUsers();
    final products = await fetchProducts();
    final settings = await fetchSettings();
    final purchases = await fetchPurchases();
    final sales = await fetchSales();
    final saleReturns = await fetchSaleReturns();
    final alerts = await fetchAlerts();

    final db = await database;
    await db.transaction((txn) async {
      for (final c in categories) {
        await _enqueue(txn, 'category', 'UPSERT', c.id, {
          'id': c.id,
          'name': c.name,
          'description': c.description,
          'is_active': c.isActive ? 1 : 0,
        });
      }
      for (final s in suppliers) {
        await _enqueue(txn, 'supplier', 'UPSERT', s.id, {
          'id': s.id,
          'name': s.name,
          'phone': s.phone,
          'address': s.address,
          'notes': s.notes,
          'is_active': s.isActive ? 1 : 0,
        });
      }
      for (final u in users) {
        await _enqueue(txn, 'user', 'UPSERT', u.id, {
          'id': u.id,
          'full_name': u.fullName,
          'username': u.username,
          'password_hash': u.passwordHash,
          'role': u.role.label,
          'is_active': u.isActive ? 1 : 0,
        });
      }
      for (final p in products) {
        await _enqueue(txn, 'product', 'UPSERT', p.id, _productPayload(p));
      }
      await _enqueue(txn, 'settings', 'UPSERT', 1, {
        'market_name': settings.marketName,
        'address': settings.address,
        'phone': settings.phone,
        'receipt_footer': settings.receiptFooter,
        'updated_at': settings.updatedAt.toIso8601String(),
      });
      for (final pu in purchases) {
        await _enqueue(txn, 'purchase', 'UPSERT', pu.id, _purchasePayload(pu));
      }
      for (final sa in sales) {
        await _enqueue(txn, 'sale', 'UPSERT', sa.id, _salePayload(sa));
      }
      for (final r in saleReturns) {
        await _enqueue(txn, 'sale_return', 'UPSERT', r.id, _saleReturnPayload(r));
      }
      for (final a in alerts) {
        await _enqueue(txn, 'alert', 'UPSERT', a.id, {
          'id': a.id,
          'product_id': a.productId,
          'alert_type': a.alertType.label,
          'message': a.message,
          'is_resolved': a.isResolved ? 1 : 0,
          'created_at': a.createdAt.toIso8601String(),
          'resolved_at': a.resolvedAt?.toIso8601String(),
        });
      }
    });
  }

  Future<void> updateSyncCursor(int lastAckedSeq) async {
    final db = await database;
    await db.update(
      'SyncState',
      {
        'last_acked_seq': lastAckedSeq,
        'last_sync_at': DateTime.now().toIso8601String(),
      },
      where: 'id = 1',
    );
  }

  Future<void> clearPairing() async {
    final db = await database;
    await db.delete('SyncState', where: 'id = 1');
  }

  UserRole _parseRole(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return UserRole.admin;
      case 'manager':
        return UserRole.manager;
      default:
        return UserRole.cashier;
    }
  }

  SaleStatus _parseSaleStatus(String status) {
    switch (status.toUpperCase()) {
      case 'VOIDED':
        return SaleStatus.voided;
      default:
        return SaleStatus.paid;
    }
  }

  PurchaseStatus _parsePurchaseStatus(String status) {
    switch (status.toUpperCase()) {
      case 'CANCELED':
        return PurchaseStatus.canceled;
      default:
        return PurchaseStatus.posted;
    }
  }

  AlertType _parseAlertType(String type) {
    switch (type.toUpperCase()) {
      case 'EXPIRY_SOON':
        return AlertType.expirySoon;
      case 'EXPIRED':
        return AlertType.expired;
      default:
        return AlertType.lowStock;
    }
  }
}
