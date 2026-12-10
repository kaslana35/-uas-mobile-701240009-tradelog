import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/trade_entry.dart';

/// Singleton untuk koneksi SQLite dan operasi CRUD tabel `trades`.
class DatabaseHelper {
  DatabaseHelper._init();
  static final DatabaseHelper instance = DatabaseHelper._init();

  static const String tableName = 'trades';
  static Database? _database;

  Future<Database> get database async {
    final db = _database;
    if (db != null) return db;
    _database = await _open('tradelog.db');
    return _database!;
  }

  Future<Database> _open(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);
    return openDatabase(
      path,
      version: 1,
      onCreate: _createTable,
    );
  }

  Future<void> _createTable(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableName (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pair TEXT NOT NULL,
        position TEXT NOT NULL,
        entry_price REAL NOT NULL,
        stop_loss REAL NOT NULL,
        take_profit REAL NOT NULL,
        lot_size REAL NOT NULL,
        pnl REAL NOT NULL,
        trade_date TEXT NOT NULL,
        notes TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<List<TradeEntry>> getAllTrades() async {
    final db = await database;
    final rows = await db.query(tableName, orderBy: 'trade_date DESC, id DESC');
    return rows.map(TradeEntry.fromMap).toList();
  }

  Future<int> insertTrade(TradeEntry trade) async {
    final db = await database;
    final values = trade.toMap();
    if (values['id'] == null) values.remove('id');
    return db.insert(tableName, values);
  }

  Future<int> updateTrade(TradeEntry trade) async {
    final db = await database;
    return db.update(
      tableName,
      trade.toMap(),
      where: 'id = ?',
      whereArgs: [trade.id],
    );
  }

  Future<int> deleteTrade(int id) async {
    final db = await database;
    return db.delete(tableName, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
