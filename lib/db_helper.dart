import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  // 🔹 CREATE / OPEN DATABASE
  static Future<Database> getDB() async {
    if (_db != null) return _db!;

    _db = await openDatabase(
      join(await getDatabasesPath(), 'ledger.db'),
      version: 1,
      onCreate: (db, version) async {

        // 🧑 CUSTOMER TABLE
        await db.execute('''
          CREATE TABLE customers(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            phone TEXT,
            credit INTEGER,
            paid INTEGER
          )
        ''');

        // 💰 TRANSACTION TABLE
        await db.execute('''
          CREATE TABLE transactions(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            amount INTEGER,
            type TEXT,
            time TEXT
          )
        ''');
      },
    );

    return _db!;
  }

  // 🔹 INSERT CUSTOMER
  static Future<void> insertCustomer(Map<String, dynamic> data) async {
    final db = await getDB();
    await db.insert("customers", data);
  }

  // 🔹 GET CUSTOMERS
  static Future<List<Map<String, dynamic>>> getCustomers() async {
    final db = await getDB();
    return await db.query("customers");
  }

  // 🔹 INSERT TRANSACTION
  static Future<void> insertTransaction(Map<String, dynamic> data) async {
    final db = await getDB();
    await db.insert("transactions", data);
  }

  // 🔹 GET TRANSACTIONS
  static Future<List<Map<String, dynamic>>> getTransactions() async {
    final db = await getDB();
    return await db.query("transactions");
  }
}