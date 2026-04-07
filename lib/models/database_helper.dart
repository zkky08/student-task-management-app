import 'dart:async';

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'data_models.dart';

class DatabaseHelper {
  DatabaseHelper._init();
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('pengingat.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    // Initialize ffi-based implementation on desktop platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 2, onCreate: _createDB, onUpgrade: _upgradeDB);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
      ''');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE mata_kuliah(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      nama TEXT NOT NULL
    )
    ''');

    await db.execute('''
    CREATE TABLE jadwal(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      mataKuliah TEXT,
      tanggal TEXT,
      waktu TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE tugas(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      deskripsi TEXT,
      mataKuliah TEXT,
      tanggal TEXT,
      waktu TEXT,
      selesai INTEGER
    )
    ''');

    await db.execute('''
    CREATE TABLE profil(
      id INTEGER PRIMARY KEY,
      nama TEXT,
      nim TEXT,
      jurusan TEXT,
      semester TEXT
    )
    ''');

    await db.execute('''
    CREATE TABLE users(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      username TEXT UNIQUE NOT NULL,
      password TEXT NOT NULL
    )
    ''');
  }

  // Mata Kuliah CRUD
  Future<int> insertMataKuliah(MataKuliah mk) async {
    final db = await instance.database;
    return await db.insert('mata_kuliah', mk.toJson());
  }

  Future<List<MataKuliah>> getAllMataKuliah() async {
    final db = await instance.database;
    final res = await db.query('mata_kuliah');
    return res.map((e) => MataKuliah.fromJson(e)).toList();
  }

  Future<int> deleteAllMataKuliah() async {
    final db = await instance.database;
    return await db.delete('mata_kuliah');
  }

  // Jadwal CRUD
  Future<int> insertJadwal(Jadwal j) async {
    final db = await instance.database;
    return await db.insert('jadwal', j.toJson());
  }

  Future<List<Jadwal>> getAllJadwal() async {
    final db = await instance.database;
    final res = await db.query('jadwal');
    return res.map((e) => Jadwal.fromJson(e)).toList();
  }

  Future<int> deleteAllJadwal() async {
    final db = await instance.database;
    return await db.delete('jadwal');
  }

  // Delete jadwal entries by mataKuliah
  Future<int> deleteJadwalByMataKuliah(String nama) async {
    final db = await instance.database;
    return await db.delete('jadwal', where: 'mataKuliah = ?', whereArgs: [nama]);
  }

  // Tugas CRUD
  Future<int> insertTugas(Tugas t) async {
    final db = await instance.database;
    // convert bool to int for storage
    final data = t.toJson();
    data['selesai'] = t.selesai ? 1 : 0;
    return await db.insert('tugas', data);
  }

  Future<List<Tugas>> getAllTugas() async {
    final db = await instance.database;
    final res = await db.query('tugas');
    return res.map((e) {
      final map = Map<String, dynamic>.from(e);
      map['selesai'] = (map['selesai'] ?? 0) == 1;
      return Tugas.fromJson(map);
    }).toList();
  }

  Future<int> deleteAllTugas() async {
    final db = await instance.database;
    return await db.delete('tugas');
  }

  // Delete tugas entries by mataKuliah
  Future<int> deleteTugasByMataKuliah(String nama) async {
    final db = await instance.database;
    return await db.delete('tugas', where: 'mataKuliah = ?', whereArgs: [nama]);
  }

  // Profil
  Future<Profil?> getProfil() async {
    final db = await instance.database;
    final res = await db.query('profil', where: 'id = ?', whereArgs: [1]);
    if (res.isNotEmpty) return Profil.fromJson(res.first);
    return null;
  }

  Future<int> upsertProfil(Profil p) async {
    final db = await instance.database;
    final data = p.toJson();
    data['id'] = 1;
    return await db.insert('profil', data, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }

  // Users
  Future<int> insertUser(User u) async {
    final db = await instance.database;
    return await db.insert('users', u.toJson());
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await instance.database;
    final res = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (res.isNotEmpty) return User.fromJson(res.first);
    return null;
  }

  Future<bool> validateUser(String username, String password) async {
    final u = await getUserByUsername(username);
    if (u == null) return false;
    return u.password == password;
  }
}
