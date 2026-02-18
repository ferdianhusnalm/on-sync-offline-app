class Migrations {
  static const int version = 1;

  static const createProducts = '''
  CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    price INTEGER NOT NULL,
    description TEXT NOT NULL,
    status TEXT NOT NULL,
    updatedAt TEXT NOT NULL,
    dirty INTEGER NOT NULL DEFAULT 0
  );
  ''';

  static const createPendingProdcuts = '''
  CREATE TABLE pending_products  (
    localId INTEGER PRIMARY KEY AUTOINCREMENT,
    type TEXT NOT NULL,
    productId INTEGER,
    payloadJson TEXT NOT NULL,
    createdAt TEXT NOT NULL
  );
  ''';
}
