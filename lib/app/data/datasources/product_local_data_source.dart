import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:labamuapp/app/data/db/app_database.dart';
import 'package:labamuapp/app/data/models/pending_product_model.dart';
import 'package:labamuapp/app/data/models/product_model.dart';
import 'package:labamuapp/core/error/exceptions.dart';
import 'package:sqflite/sqflite.dart';

@lazySingleton
class ProductLocalDatasource {
  final AppDatabase _db;
  ProductLocalDatasource(this._db);

  Future<List<ProductModel>> getProductsPage({
    required int page,
    required int limit,
  }) async {
    try {
      final Database db = await _db.database;
      final offset = (page - 1) * limit;

      final rows = await db.query(
        'products',
        orderBy: 'id ASC',
        limit: limit,
        offset: offset,
      );
      return rows.map(ProductModel.fromDb).toList();
    } catch (e) {
      throw CacheException('Failed to load products from local DB: $e');
    }
  }

  Future<ProductModel?> getProductById(int id) async {
    try {
      final Database db = await _db.database;
      final rows = await db.query(
        'products',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (rows.isEmpty) return null;
      return ProductModel.fromDb(rows.first);
    } catch (e) {
      throw CacheException('Failed to load product from local DB: $e');
    }
  }

  Future<void> upsertProducts(List<ProductModel> products) async {
    final Database db = await _db.database;
    final batch = db.batch();
    for (final p in products) {
      if (p.id == null) continue;
      batch.insert(
        'products',
        p.toDb(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> upsertSingle(ProductModel product) async {
    try {
      final Database db = await _db.database;
      return await db.insert(
        'products',
        product.toDb(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw CacheException('Failed to upsert product: $e');
    }
  }

  Future<int> getNextLocalTempId() async {
    // For offline-created products, we create a negative ID to avoid collision with server IDs.
    // This is a simple strategy for take-home; production could use UUIDs.
    final Database db = await _db.database;
    final rows = await db.rawQuery('SELECT MIN(id) as minId FROM products');
    final minId = rows.first['minId'] as int?;
    if (minId == null) return -1;
    return (minId >= 0) ? -1 : (minId - 1);
  }

  Future<void> addPendingOp({
    required String type,
    required int? productId,
    required Map<String, dynamic> payload,
  }) async {
    try {
      final Database db = await _db.database;
      final dto = PendingProductModel(
        localId: null,
        type: type,
        productId: productId,
        payloadJson: jsonEncode(payload),
        createdAt: DateTime.now().toUtc().toIso8601String(),
      );
      await db.insert('pending_products', dto.toDb());
    } catch (e) {
      throw CacheException('Failed to enqueue pending op: $e');
    }
  }

  Future<List<PendingProductModel>> getPendingOps() async {
    try {
      final Database db = await _db.database;
      final rows = await db.query('pending_products', orderBy: 'localId ASC');
      return rows.map(PendingProductModel.fromDb).toList();
    } catch (e) {
      throw CacheException('Failed to read pending ops: $e');
    }
  }

  Future<void> deletePendingOp(int localId) async {
    final Database db = await _db.database;
    await db.delete(
      'pending_products',
      where: 'localId = ?',
      whereArgs: [localId],
    );
  }

  Future<void> markDirty(int productId, bool dirty) async {
    final Database db = await _db.database;
    await db.update(
      'products',
      {'dirty': dirty ? 1 : 0},
      where: 'id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> replaceProductId(int oldId, int newId) async {
    // Used when offline-created negative ID is replaced by server ID after POST success.
    final Database db = await _db.database;

    final rows = await db.query(
      'products',
      where: 'id = ?',
      whereArgs: [oldId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final existing = ProductModel.fromDb(rows.first);

    await db.delete('products', where: 'id = ?', whereArgs: [oldId]);

    await db.insert(
      'products',
      existing.copyWith(id: newId, dirty: 0).toDb(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // Also update any pending ops referencing oldId
    await db.update(
      'pending_products',
      {'productId': newId},
      where: 'productId = ?',
      whereArgs: [oldId],
    );
  }
}
