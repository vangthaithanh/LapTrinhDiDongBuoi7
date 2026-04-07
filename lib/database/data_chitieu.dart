import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/chi_tieu.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final String path = join(await getDatabasesPath(), 'chitieu_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE chi_tieus(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            noiDung TEXT NOT NULL,
            soTien REAL NOT NULL,
            ghiChu TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertChiTieu(ChiTieu chiTieu) async {
    final db = await database;
    return await db.insert(
      'chi_tieus',
      chiTieu.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<ChiTieu>> getChiTieus() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'chi_tieus',
      orderBy: 'id DESC',
    );

    return maps.map((e) => ChiTieu.fromMap(e)).toList();
  }

  Future<ChiTieu?> getChiTieuById(int id) async {
    final db = await database;
    final result = await db.query(
      'chi_tieus',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return ChiTieu.fromMap(result.first);
  }

  Future<int> updateChiTieu(ChiTieu chiTieu) async {
    if (chiTieu.id == null) {
      throw Exception('Không thể cập nhật khi id = null');
    }

    final db = await database;
    return await db.update(
      'chi_tieus',
      chiTieu.toMap(),
      where: 'id = ?',
      whereArgs: [chiTieu.id],
    );
  }

  Future<int> deleteChiTieu(int id) async {
    final db = await database;
    return await db.delete(
      'chi_tieus',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<double> getTongChiTieu() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(soTien) as tongTien FROM chi_tieus',
    );

    final value = result.first['tongTien'];
    if (value == null) return 0;
    return (value as num).toDouble();
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}