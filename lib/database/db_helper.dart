// lib/database/db_helper.dart
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static const _dbName = 'pln_monitoring.db';
  static const _dbVersion = 3;
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    print('📁 Database path: $path');

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables,
      onUpgrade: (db, oldVersion, newVersion) async {
        print('⚙️ Upgrading DB from $oldVersion → $newVersion');
        await _createTables(db, newVersion);
      },
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pekerjaan_pelaksanaan (
        IdPelaksanaan TEXT PRIMARY KEY,
        IndexOrder TEXT,
        UnitUpi TEXT,
        UnitAp TEXT,
        UnitUp TEXT,
        IdPel TEXT,
        TglPelaksanaan TEXT,
        KondisiBangunan TEXT,
        KondisiKelistrikan TEXT,
        Komitmen TEXT,
        TglKomitmen TEXT,
        NamaDitemui TEXT,
        StatusDitemui TEXT,
        NomorKontakDitemui TEXT,
        fotoDitemui TEXT,
        LongitudePelaksanaan TEXT,
        LatitudePelaksanaan TEXT,
        WaktuData TEXT,
        NamaAkunEksekusi TEXT,
        StatusSync TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pekerjaan_pelaksanaan_sambungan_aliran (
        Id INTEGER PRIMARY KEY AUTOINCREMENT,
        IdPelaksanaan TEXT,
        IdPelNometDitemukan TEXT,
        FotoBangunan TEXT,
        FotoPengukur TEXT,
        FotoPembatas TEXT,
        FotoKabel TEXT,
        FOREIGN KEY (IdPelaksanaan) REFERENCES pekerjaan_pelaksanaan(IdPelaksanaan) ON DELETE CASCADE
      )
    ''');

    print('✅ Tables ensured (version: $version)');
  }

  Future<int> insert(String table, Map<String, dynamic> row) async {
    try {
      final db = await database;
      final res = await db.insert(
        table,
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      print('📥 Insert into $table -> rowid: $res');
      return res;
    } catch (e, st) {
      print('❌ Insert failed into $table: $e');
      print(st);
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> queryAll(String table) async {
    final db = await database;
    final data = await db.query(table);
    print('📄 Query $table -> ${data.length} rows');
    return data;
  }

  Future<int> update(
    String table,
    Map<String, dynamic> row,
    String where,
    List<dynamic> whereArgs,
  ) async {
    final db = await database;
    final res = await db.update(table, row, where: where, whereArgs: whereArgs);
    print('✏️ Update $table -> $res rows affected');
    return res;
  }

  Future<int> delete(
    String table,
    String where,
    List<dynamic> whereArgs,
  ) async {
    final db = await database;
    final res = await db.delete(table, where: where, whereArgs: whereArgs);
    print('🗑️ Delete from $table -> $res rows');
    return res;
  }

  Future<void> clearTable(String table) async {
    final db = await database;
    await db.delete(table);
    print('🧹 Cleared table $table');
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      print('🔒 Database closed');
      _db = null;
    }
  }
}
