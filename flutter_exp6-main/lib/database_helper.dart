import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import 'account.dart';

class DatabaseHelper {
  static Database? _database;
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    Directory directory = await getApplicationDocumentsDirectory();
    String path = join(directory.path, 'accounts.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        accountHolder TEXT NOT NULL,
        balance REAL NOT NULL
      )
    ''');
  }

  Future<int> insertAccount(Account account) async {
    Database db = await instance.database;
    return await db.insert('accounts', account.toMap());
  }

  Future<List<Account>> getAllAccounts() async {
    Database db = await instance.database;
    List<Map<String, dynamic>> queryResult = await db.query('accounts');
    return queryResult.map((item) => Account.fromMap(item)).toList();
  }

  Future<double> getTotalBalance() async {
    Database db = await instance.database;
    var result = await db.rawQuery('SELECT SUM(balance) as sum FROM accounts');
    if (result.first['sum'] == null) {
      return 0.0;
    }
    return (result.first['sum'] as num).toDouble();
  }
}
