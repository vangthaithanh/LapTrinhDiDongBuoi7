import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../model/tai_khoan.dart';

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
    final String path = join(await getDatabasesPath(), 'auth_app.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tai_khoan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> register(TaiKhoan taiKhoan) async {
    final db = await database;
    return await db.insert(
      'tai_khoan',
      taiKhoan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<TaiKhoan?> login(String email, String password) async {
    final db = await database;

    final result = await db.query(
      'tai_khoan',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return TaiKhoan.fromMap(result.first);
  }

  Future<bool> checkEmailExists(String email) async {
    final db = await database;

    final result = await db.query(
      'tai_khoan',
      where: 'email = ?',
      whereArgs: [email],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}