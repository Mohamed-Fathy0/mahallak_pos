import 'package:mahallak_pos/features/supplier/model/supplier_invoice_model.dart';
import 'package:mahallak_pos/features/supplier/model/supplier_model.dart';
import 'package:mahallak_pos/features/supplier/model/supplier_payment_model.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'store.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    // Product Table
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER,
        barcode TEXT,
        category TEXT,
        expiryDate TEXT,
        costPrice REAL,
        imagePath TEXT
      )
    ''');

    // Invoice Tables
    await db.execute('''
      CREATE TABLE invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        total REAL NOT NULL,
        paid REAL DEFAULT 0,
        date TEXT,
        original_invoice_id INTEGER,
        FOREIGN KEY (customer_id) REFERENCES customers(id),
        FOREIGN KEY (original_invoice_id) REFERENCES invoices(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER,
        product_name TEXT,
        quantity INTEGER,
        price REAL,
        FOREIGN KEY (invoice_id) REFERENCES invoices(id)
      )
    ''');

    // Customer Tables
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        notes TEXT,
        totalDebt REAL DEFAULT 0,
        totalPaid REAL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE customer_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        amount REAL,
        date TEXT,
        note TEXT,
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE customer_debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        type TEXT,
        amount REAL,
        date TEXT,
        note TEXT,
        FOREIGN KEY (customer_id) REFERENCES customers(id)
      )
    ''');

    // Supplier Tables
    await db.execute('''
      CREATE TABLE suppliers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        phone TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE supplier_invoices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER,
        description TEXT,
        total_amount REAL,
        paid_amount REAL,
        date TEXT,
        FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE supplier_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_id INTEGER,
        amount REAL,
        date TEXT,
        note TEXT,
        FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
      )
    ''');

    // Returns Tables
    await db.execute('''
      CREATE TABLE returns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER,
        date TEXT,
        reason TEXT,
        FOREIGN KEY (invoice_id) REFERENCES invoices(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE return_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        return_id INTEGER,
        product_name TEXT,
        quantity INTEGER,
        price REAL,
        FOREIGN KEY (return_id) REFERENCES returns(id)
      )
    ''');
  }

  // Product Methods
  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return db.insert('products', product);
  }

  Future<List<Map<String, dynamic>>> getAllProducts() async {
    final db = await database;
    return db.query('products');
  }

  Future<int> updateProduct(Map<String, dynamic> product) async {
    final db = await database;
    return db.update(
      'products',
      product,
      where: 'id = ?',
      whereArgs: [product['id']],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> decreaseProductQuantities(
    List<Map<String, dynamic>> items,
  ) async {
    final db = await database;
    final batch = db.batch();
    for (var item in items) {
      final int? productId = item['id'];
      final int quantity = item['quantity'];
      if (productId != null) {
        batch.rawUpdate(
          '''
          UPDATE products
          SET quantity = MAX(quantity - ?, 0)
          WHERE id = ? AND quantity IS NOT NULL
          ''',
          [quantity, productId],
        );
      }
    }
    await batch.commit(noResult: true);
  }

  // Invoice Methods
  Future<int> saveInvoice(
    double total,
    List<Map<String, dynamic>> items, {
    int? customerId,
    double paid = 0,
    int? originalInvoiceId,
  }) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();
    final invoiceId = await db.insert('invoices', {
      'total': total,
      'paid': paid,
      'date': now,
      'customer_id': customerId,
      'original_invoice_id': originalInvoiceId,
    });

    final batch = db.batch();
    for (var item in items) {
      batch.insert('invoice_items', {
        'invoice_id': invoiceId,
        'product_name': item['name'],
        'quantity': item['quantity'],
        'price': item['price'],
      });
    }
    await batch.commit(noResult: true);
    return invoiceId;
  }

  Future<List<Map<String, dynamic>>> getAllInvoices() async {
    final db = await database;
    return db.query('invoices', orderBy: 'date DESC');
  }

  Future<Map<String, dynamic>?> getInvoiceWithItems(int invoiceId) async {
    final db = await database;
    final invoice = await db.query(
      'invoices',
      where: 'id = ?',
      whereArgs: [invoiceId],
      limit: 1,
    );
    if (invoice.isEmpty) return null;
    final items = await db.query(
      'invoice_items',
      where: 'invoice_id = ?',
      whereArgs: [invoiceId],
    );
    return {...invoice.first, 'items': items};
  }

  // Customer Methods
  Future<int> insertCustomer(Map<String, dynamic> customer) async {
    final db = await database;
    return db.insert('customers', customer);
  }

  Future<List<Map<String, dynamic>>> getAllCustomers() async {
    final db = await database;
    return db.query('customers', orderBy: 'name ASC');
  }

  Future<int> updateCustomer(Map<String, dynamic> customer) async {
    final db = await database;
    return db.update(
      'customers',
      customer,
      where: 'id = ?',
      whereArgs: [customer['id']],
    );
  }

  Future<int> deleteCustomer(int id) async {
    final db = await database;
    return db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> addCustomerPayment(Map<String, dynamic> payment) async {
    final db = await database;
    return db.insert('customer_payments', payment);
  }

  Future<List<Map<String, dynamic>>> getPaymentsByCustomerId(
    int customerId,
  ) async {
    final db = await database;
    return db.query(
      'customer_payments',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'date DESC',
    );
  }

  Future<Map<String, dynamic>?> getCustomerWithPayments(int customerId) async {
    final db = await database;
    final customer = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [customerId],
      limit: 1,
    );
    if (customer.isEmpty) return null;
    final payments = await getPaymentsByCustomerId(customerId);
    return {...customer.first, 'payments': payments};
  }

  Future<void> updateCustomerDebtAndPaid(int customerId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT 
        (SELECT IFNULL(SUM(amount), 0) FROM customer_payments WHERE customer_id = ?) AS totalPaid
      ''',
      [customerId],
    );
    final totalPaid = result.first['totalPaid'] as double? ?? 0.0;
    await db.update(
      'customers',
      {'totalPaid': totalPaid},
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  // Supplier Methods
  Future<int> insertSupplier(Supplier supplier) async {
    final db = await database;
    return db.insert('suppliers', supplier.toMap());
  }

  Future<List<Supplier>> getAllSuppliers() async {
    final db = await database;
    final maps = await db.query('suppliers');
    return maps.map((map) => Supplier.fromMap(map)).toList();
  }

  Future<List<Supplier>> searchSuppliers(String query) async {
    final db = await instance.database;
    if (query.isEmpty) {
      return getAllSuppliers();
    }
    final maps = await db.query(
      'suppliers',
      where: 'name LIKE ? OR phone LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );
    return maps.map((map) => Supplier.fromMap(map)).toList();
  }

  Future<void> deleteSupplier(int supplierId) async {
    final db = await database;
    await db.delete('suppliers', where: 'id = ?', whereArgs: [supplierId]);
  }

  Future<int> updateSupplier(Supplier supplier) async {
    final db = await database;
    return db.update(
      'suppliers',
      supplier.toMap(),
      where: 'id = ?',
      whereArgs: [supplier.id],
    );
  }

  // Supplier Invoice & Payment Methods
  Future<int> insertSupplierInvoice(SupplierInvoice invoice) async {
    final db = await database;
    return db.insert('supplier_invoices', invoice.toMap());
  }

  Future<List<SupplierInvoice>> getInvoicesBySupplierId(int supplierId) async {
    final db = await database;
    final maps = await db.query(
      'supplier_invoices',
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => SupplierInvoice.fromMap(map)).toList();
  }

  Future<List<SupplierPayment>> getPaymentsBySupplierId(int supplierId) async {
    final db = await database;
    final maps = await db.query(
      'supplier_payments',
      where: 'supplier_id = ?',
      whereArgs: [supplierId],
      orderBy: 'date DESC',
    );
    return maps.map((map) => SupplierPayment.fromMap(map)).toList();
  }

  Future<int> insertSupplierPayment(SupplierPayment payment) async {
    final db = await database;
    return db.insert('supplier_payments', payment.toMap());
  }

  Future<int> deleteSupplierPayment(int id) async {
    final db = await database;
    return db.delete('supplier_payments', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>> getSupplierFinancials(int supplierId) async {
    final db = await database;
    final result = await db.rawQuery(
      '''
      SELECT 
        (SELECT IFNULL(SUM(total_amount), 0) FROM supplier_invoices WHERE supplier_id = ?) AS total,
        (SELECT IFNULL(SUM(paid_amount), 0) FROM supplier_invoices WHERE supplier_id = ?) +
        (SELECT IFNULL(SUM(amount), 0) FROM supplier_payments WHERE supplier_id = ?) AS paid,
        (
          (SELECT IFNULL(SUM(total_amount), 0) FROM supplier_invoices WHERE supplier_id = ?) -
          (
            (SELECT IFNULL(SUM(paid_amount), 0) FROM supplier_invoices WHERE supplier_id = ?) +
            (SELECT IFNULL(SUM(amount), 0) FROM supplier_payments WHERE supplier_id = ?)
          )
        ) AS remaining
      ''',
      [supplierId, supplierId, supplierId, supplierId, supplierId, supplierId],
    );
    return result.first;
  }
}
