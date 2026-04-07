import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/san_pham.dart';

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
    final String path = join(await getDatabasesPath(), 'sanpham_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE san_phams(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ma TEXT NOT NULL UNIQUE,
            ten TEXT NOT NULL,
            gia REAL NOT NULL,
            giamGia REAL NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertSanPham(SanPham sp) async {
    final db = await database;
    return await db.insert(
      'san_phams',
      sp.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<SanPham>> getSanPhams() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'san_phams',
      orderBy: 'id DESC',
    );

    return maps.map((e) => SanPham.fromMap(e)).toList();
  }

  Future<SanPham?> getSanPhamById(int id) async {
    final db = await database;
    final result = await db.query(
      'san_phams',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return SanPham.fromMap(result.first);
  }

  Future<int> updateSanPham(SanPham sp) async {
    if (sp.id == null) {
      throw Exception('Không thể cập nhật sản phẩm khi id = null');
    }

    final db = await database;
    return await db.update(
      'san_phams',
      sp.toMap(),
      where: 'id = ?',
      whereArgs: [sp.id],
    );
  }

  Future<int> deleteSanPham(int id) async {
    final db = await database;
    return await db.delete(
      'san_phams',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}