import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'chipicakes_pos.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price INTEGER NOT NULL,
        stock INTEGER NOT NULL,
        description TEXT NOT NULL,
        image_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_code TEXT NOT NULL UNIQUE,
        cashier_name TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        bank_name TEXT,
        reference_note TEXT,
        total_amount INTEGER NOT NULL,
        paid_amount INTEGER NOT NULL,
        change_amount INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transaction_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        transaction_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        unit_price INTEGER NOT NULL,
        quantity INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialProducts(db);
  }

  Future<void> _seedInitialProducts(Database db) async {
    final now = DateTime.now().toIso8601String();
    final samples = [
      ProductModel(
        name: 'Strawberry Shortcake Slice',
        category: 'Cake',
        price: 28000,
        stock: 15,
        description: 'Sponge cake lembut dengan krim vanila dan potongan stroberi segar.',
        createdAt: now,
      ),
      ProductModel(
        name: 'Butter Croissant',
        category: 'Pastry',
        price: 18000,
        stock: 20,
        description: 'Pastry berlapis renyah di luar dan lembut di dalam dengan aroma butter.',
        createdAt: now,
      ),
      ProductModel(
        name: 'Choco Chip Soft Cookies',
        category: 'Cookies',
        price: 14000,
        stock: 25,
        description: 'Cookies tebal dengan isian cokelat chip lumer.',
        createdAt: now,
      ),
      ProductModel(
        name: 'Lemon Tartlet',
        category: 'Tart',
        price: 22000,
        stock: 12,
        description: 'Tart renyah berisi lemon curd segar dan meringue lembut.',
        createdAt: now,
      ),
    ];

    for (final item in samples) {
      await db.insert('products', item.toMap());
    }
  }

  // --- CRUD PRODUK ---

  Future<int> insertProduct(ProductModel product) async {
    final db = await database;
    return db.insert('products', product.toMap());
  }

  Future<List<ProductModel>> getAllProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'id DESC');
    return rows.map((row) => ProductModel.fromMap(row)).toList();
  }

  Future<int> updateProduct(ProductModel product) async {
    if (product.id == null) {
      throw ArgumentError(
        'ID produk tidak boleh kosong saat memperbarui data.',
      );
    }
    final db = await database;
    return db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // --- TRANSAKSI & RIWAYAT ---

  Future<TransactionRecord> createTransaction({
    required String cashierName,
    required String paymentMethod,
    String? bankName,
    String? referenceNote,
    required List<CartItemModel> cartItems,
    required int paidAmount,
  }) async {
    if (cartItems.isEmpty) {
      throw StateError('Keranjang belanja masih kosong.');
    }

    final db = await database;
    final now = DateTime.now();
    final code =
        'CC-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(7)}';

    final totalAmount = cartItems.fold<int>(
      0,
      (sum, item) => sum + item.subtotal,
    );

    final effectivePaid = paymentMethod == 'tunai' ? paidAmount : totalAmount;
    if (paymentMethod == 'tunai' && effectivePaid < totalAmount) {
      throw ArgumentError(
        'Nominal uang pelanggan kurang dari total pembayaran.',
      );
    }

    final changeAmount = paymentMethod == 'tunai'
        ? (effectivePaid - totalAmount)
        : 0;

    return db.transaction<TransactionRecord>((txn) async {
      // Pastikan stok mencukupi dan kurangi stok produk
      final savedItems = <TransactionItemRecord>[];

      for (final cart in cartItems) {
        final productId = cart.product.id;
        if (productId == null) {
          throw StateError(
            'Produk "${cart.product.name}" tidak memiliki ID valid.',
          );
        }

        final rows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: [productId],
        );

        if (rows.isEmpty) {
          throw StateError(
            'Produk "${cart.product.name}" tidak ditemukan di database.',
          );
        }

        final currentStock = (rows.first['stock'] as num?)?.toInt() ?? 0;
        if (currentStock < cart.quantity) {
          throw StateError(
            'Stok "${cart.product.name}" tidak mencukupi (tersisa $currentStock).',
          );
        }

        final newStock = currentStock - cart.quantity;
        await txn.update(
          'products',
          {'stock': newStock},
          where: 'id = ?',
          whereArgs: [productId],
        );

        savedItems.add(
          TransactionItemRecord(
            productId: productId,
            productName: cart.product.name,
            unitPrice: cart.product.price,
            quantity: cart.quantity,
            subtotal: cart.subtotal,
          ),
        );
      }

      final record = TransactionRecord(
        transactionCode: code,
        cashierName: cashierName,
        paymentMethod: paymentMethod,
        bankName: paymentMethod == 'transfer_bank' ? bankName : null,
        referenceNote: referenceNote?.trim().isEmpty == true
            ? null
            : referenceNote?.trim(),
        totalAmount: totalAmount,
        paidAmount: effectivePaid,
        changeAmount: changeAmount,
        createdAt: now.toIso8601String(),
        items: savedItems,
      );

      final transactionId = await txn.insert('transactions', record.toMap());

      final finalItems = <TransactionItemRecord>[];
      for (final item in savedItems) {
        final itemWithTxId = TransactionItemRecord(
          transactionId: transactionId,
          productId: item.productId,
          productName: item.productName,
          unitPrice: item.unitPrice,
          quantity: item.quantity,
          subtotal: item.subtotal,
        );
        final itemId = await txn.insert(
          'transaction_items',
          itemWithTxId.toMap(),
        );
        finalItems.add(
          TransactionItemRecord(
            id: itemId,
            transactionId: transactionId,
            productId: item.productId,
            productName: item.productName,
            unitPrice: item.unitPrice,
            quantity: item.quantity,
            subtotal: item.subtotal,
          ),
        );
      }

      return record.copyWith(id: transactionId, items: finalItems);
    });
  }

  Future<List<TransactionRecord>> getAllTransactions() async {
    final db = await database;
    final txRows = await db.query('transactions', orderBy: 'id DESC');
    final result = <TransactionRecord>[];

    for (final row in txRows) {
      final txId = row['id'] as int;
      final itemRows = await db.query(
        'transaction_items',
        where: 'transaction_id = ?',
        whereArgs: [txId],
        orderBy: 'id ASC',
      );
      final items = itemRows
          .map((e) => TransactionItemRecord.fromMap(e))
          .toList();
      result.add(TransactionRecord.fromMap(row, items: items));
    }

    return result;
  }
}
