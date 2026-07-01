import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:market_pos_system/features/shared/data/local_database.dart';
import 'package:market_pos_system/features/shared/models/entities.dart';
import 'package:market_pos_system/features/shared/state/mock_store.dart';

LocalDatabase get _db => LocalDatabase.instance;

Future<List<Map<String, Object?>>> _outbox() => _db.pendingOutbox(limit: 1000);

Map<String, Object?> _decode(Map<String, Object?> event) =>
    jsonDecode(event['payload'] as String) as Map<String, Object?>;

ProductEntity _product(int id, {String? imagePath}) => ProductEntity(
  id: id,
  name: 'Product $id',
  purchasePrice: 100,
  salePrice: 120,
  currentQty: 10,
  minQty: 1,
  imagePath: imagePath,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    LocalDatabase.instance.setDatabaseName('market_pos_system_outbox_test.db');
  });

  setUp(() async {
    await _db.close();
    final filePath = await _db.databaseFilePath();
    if (await databaseExists(filePath)) {
      await deleteDatabase(filePath);
    } else {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    }
  });

  test('a fresh database starts with an empty outbox', () async {
    final store = MockStore();
    await store.initializeFromDb();
    expect(await _db.pendingOutboxCount(), 0);
  });

  test('upsertCategory enqueues a category UPSERT with payload', () async {
    await _db.upsertCategory(CategoryEntity(id: 5, name: 'Dairy'));
    final events = await _outbox();
    expect(events, hasLength(1));
    expect(events.single['entity'], 'category');
    expect(events.single['op'], 'UPSERT');
    expect(events.single['client_id'], 5);
    expect(_decode(events.single)['name'], 'Dairy');
  });

  test('product payload omits image_path (local-only, not synced)', () async {
    await _db.upsertProduct(_product(7, imagePath: '/local/photo.png'));
    final event = (await _outbox()).single;
    expect(event['entity'], 'product');
    final payload = _decode(event);
    expect(payload['name'], 'Product 7');
    expect(payload.containsKey('image_path'), isFalse);
  });

  test('hard delete enqueues a DELETE event with null payload', () async {
    await _db.upsertCategory(CategoryEntity(id: 9, name: 'Temp'));
    await _db.deleteCategory(9);
    final events = await _outbox();
    final del = events.last;
    expect(del['entity'], 'category');
    expect(del['op'], 'DELETE');
    expect(del['client_id'], 9);
    expect(del['payload'], isNull);
  });

  test('sale enqueues a sale document plus only the affected product', () async {
    final store = MockStore();
    await store.initializeFromDb();
    store.upsertCategory(name: 'Cat', description: '', isActive: true);
    final categoryId = store.categories.last.id;
    store.upsertProduct(
      ProductFormModel(
        name: 'Apple',
        purchasePrice: 100,
        salePrice: 120,
        currentQty: 10,
        minQty: 1,
        categoryId: categoryId,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final product = store.products.last;

    final before = (await _outbox()).length;
    store.createSale(
      items: [
        SaleItemEntity(productId: product.id, qty: 2, unitPrice: 120),
      ],
      paymentMethod: 'Cash',
      notes: '',
      createdByUserId: 1,
    );
    await Future<void>.delayed(const Duration(milliseconds: 250));

    final newEvents = (await _outbox()).sublist(before);
    final sales = newEvents.where((e) => e['entity'] == 'sale').toList();
    final products = newEvents.where((e) => e['entity'] == 'product').toList();

    expect(sales, hasLength(1), reason: 'one sale document');
    expect(_decode(sales.single)['items'], hasLength(1));
    // Targeted stock write: exactly the one sold product, not the whole catalog.
    expect(products, hasLength(1));
    expect(products.single['client_id'], product.id);
  });

  test('outbox DAO: mark-synced, count and prune', () async {
    await _db.upsertCategory(CategoryEntity(id: 1, name: 'A'));
    await _db.upsertCategory(CategoryEntity(id: 2, name: 'B'));
    await _db.upsertCategory(CategoryEntity(id: 3, name: 'C'));
    expect(await _db.pendingOutboxCount(), 3);

    final events = await _outbox();
    final secondSeq = events[1]['seq'] as int;
    await _db.markOutboxSyncedThrough(secondSeq);
    expect(await _db.pendingOutboxCount(), 1);

    await _db.pruneSyncedOutbox();
    final remaining = await _db.pendingOutbox();
    expect(remaining, hasLength(1));
    expect(remaining.single['client_id'], 3);
  });

  test('sync state: pairing is stored and the cursor advances', () async {
    expect(await _db.readSyncState(), isNull);

    await _db.savePairing(
      serverBaseUrl: 'https://server.test',
      marketId: 42,
      deviceId: 'dev-1',
      deviceToken: 'tok',
    );
    final paired = await _db.readSyncState();
    expect(paired, isNotNull);
    expect(paired!['market_id'], 42);
    expect(paired['device_token'], 'tok');
    expect(paired['last_acked_seq'], 0);

    await _db.updateSyncCursor(99);
    final advanced = await _db.readSyncState();
    expect(advanced!['last_acked_seq'], 99);
    expect(advanced['last_sync_at'], isNotNull);

    await _db.clearPairing();
    expect(await _db.readSyncState(), isNull);
  });
}
