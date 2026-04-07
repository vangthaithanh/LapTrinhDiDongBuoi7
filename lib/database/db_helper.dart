import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/sinhvien.dart';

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
    final String path = join(await getDatabasesPath(), 'app_qlsv.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE sinhviens(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertSinhVien(SinhVien sv) async {
    final db = await database;
    return await db.insert(
      'sinhviens',
      sv.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<SinhVien>> getSinhViens() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'sinhviens',
      orderBy: 'id DESC',
    );

    return maps.map((e) => SinhVien.fromMap(e)).toList();
  }

  Future<SinhVien?> getSinhVienById(int id) async {
    final db = await database;
    final result = await db.query(
      'sinhviens',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return SinhVien.fromMap(result.first);
  }

  Future<int> updateSinhVien(SinhVien sv) async {
    if (sv.id == null) {
      throw Exception('Không thể cập nhật sinh viên khi id = null');
    }

    final db = await database;
    return await db.update(
      'sinhviens',
      sv.toMap(),
      where: 'id = ?',
      whereArgs: [sv.id],
    );
  }

  Future<int> deleteSinhVien(int id) async {
    final db = await database;
    return await db.delete(
      'sinhviens',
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