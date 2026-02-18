import 'package:injectable/injectable.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'migrations.dart';

@lazySingleton
class AppDatabase {
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'merchant_products.db');

    return openDatabase(
      path,
      version: Migrations.version,
      onCreate: (db, version) async {
        await db.execute(Migrations.createProducts);
        await db.execute(Migrations.createPendingProdcuts);
      },
    );
  }
}
