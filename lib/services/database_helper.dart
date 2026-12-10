import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/trade_entry.dart';

/// Singleton untuk koneksi SQLite dan operasi CRUD tabel `trades`.
class DatabaseHelper {
  DatabaseHelper._init();
  static final DatabaseHelper instance = DatabaseHelper._init();

  static const String tableName = 'trades';
  static const String settingsTable = 'app_settings';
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
      version: 3,
      onCreate: _createTables,
      onUpgrade: _upgrade,
    );
  }

  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $settingsTable (
          key TEXT PRIMARY KEY,
          value REAL NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute(
        "ALTER TABLE $tableName ADD COLUMN result TEXT NOT NULL DEFAULT ''",
      );
    }
  }

  Future<void> _createTables(Database db, int version) async {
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
        notes TEXT NOT NULL DEFAULT '',
        result TEXT NOT NULL DEFAULT ''
      )
    ''');
    await db.execute('''
      CREATE TABLE $settingsTable (
        key TEXT PRIMARY KEY,
        value REAL NOT NULL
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

  Future<double> getInitialCapital() async {
    final db = await database;
    final rows = await db.query(
      settingsTable,
      where: 'key = ?',
      whereArgs: ['initial_capital'],
    );
    if (rows.isEmpty) return 0;
    return (rows.first['value'] as num).toDouble();
  }

  Future<void> setInitialCapital(double value) async {
    final db = await database;
    await db.insert(
      settingsTable,
      {'key': 'initial_capital', 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
