import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'main.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _openDb();
    return _db!;
  }

  Future<Database> _openDb() async {
    final dir = await getDatabasesPath();
    final path = join(dir, 'catatan.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE catatan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            isi TEXT NOT NULL,
            kategori TEXT NOT NULL,
            email TEXT NOT NULL,
            dibuat_pada INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insert(Catatan c) async {
    final db = await database;
    return db.insert('catatan', c.toMap());
  }

  Future<List<Catatan>> getAll() async {
    final db = await database;
    final rows = await db.query('catatan', orderBy: 'dibuat_pada DESC');
    return rows.map((row) => Catatan.fromMap(row)).toList();
  }

  Future<Catatan?> getById(int id) async {
    final db = await database;
    final rows = await db.query('catatan', where: 'id = ?', whereArgs: [id]);
    if (rows.isNotEmpty) {
      return Catatan.fromMap(rows.first);
    }
    return null;
  }

  Future<int> update(Catatan c) async {
    final db = await database;
    return db.update(
      'catatan',
      c.toMap(),
      where: 'id = ?',
      whereArgs: [c.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete('catatan', where: 'id = ?', whereArgs: [id]);
  }
}
