import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'stay.dart';
import 'user_model.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'staybuddy.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE stays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT NOT NULL,
        category TEXT NOT NULL,
        gender TEXT NOT NULL,
        occupancy TEXT NOT NULL,
        rooms TEXT NOT NULL,
        meals TEXT NOT NULL,
        facilities TEXT NOT NULL,
        price INTEGER NOT NULL,
        contact TEXT NOT NULL,
        image TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        gender TEXT NOT NULL,
        password TEXT NOT NULL DEFAULT ''
      )
    ''');

    await _createAdminsTable(db);

    final batch = db.batch();
    for (final stay in StayStore.stays) {
      batch.insert('stays', stay.toMap());
    }
    for (final user in UserStore.users) {
      batch.insert('users', user.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
        "ALTER TABLE users ADD COLUMN password TEXT NOT NULL DEFAULT ''",
      );
      await _createAdminsTable(db);
    }
  }

  Future<void> _createAdminsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS admins (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');
    await db.insert(
      'admins',
      {'email': 'admin@staybuddy.com', 'password': 'admin123'},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  // =====================================================
  // STAYS CRUD
  // =====================================================

  Future<List<Stay>> getAllStays() async {
    final db = await database;
    final maps = await db.query('stays', orderBy: 'id DESC');
    return maps.map(Stay.fromMap).toList();
  }

  Future<List<Stay>> getStaysByCategory(String category) async {
    final db = await database;
    final maps = await db.query(
      'stays',
      where: 'LOWER(category) = LOWER(?)',
      whereArgs: [category],
      orderBy: 'id DESC',
    );
    return maps.map(Stay.fromMap).toList();
  }

  Future<List<Stay>> getFavoriteStays() async {
    final db = await database;
    final maps = await db.query(
      'stays',
      where: 'isFavorite = 1',
      orderBy: 'id DESC',
    );
    return maps.map(Stay.fromMap).toList();
  }

  Future<int> insertStay(Stay stay) async {
    final db = await database;
    return db.insert('stays', stay.toMap(includeId: false));
  }

  Future<int> updateStay(Stay stay) async {
    if (stay.id == null) {
      throw ArgumentError('Cannot update a stay without an id');
    }
    final db = await database;
    return db.update(
      'stays',
      stay.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [stay.id],
    );
  }

  Future<int> deleteStay(int id) async {
    final db = await database;
    return db.delete('stays', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> toggleFavorite(int id, bool isFavorite) async {
    final db = await database;
    return db.update(
      'stays',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getStayCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM stays');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  // =====================================================
  // USERS CRUD
  // =====================================================

  Future<List<AppUser>> getAllUsers() async {
    final db = await database;
    final maps = await db.query('users', orderBy: 'id DESC');
    return maps.map(AppUser.fromMap).toList();
  }

  Future<int> insertUser(AppUser user) async {
    final db = await database;
    return db.insert('users', user.toMap(includeId: false));
  }

  Future<int> updateUser(AppUser user) async {
    if (user.id == null) {
      throw ArgumentError('Cannot update a user without an id');
    }
    final db = await database;
    return db.update(
      'users',
      user.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getUserCount() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM users');
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<AppUser?> getUserByEmail(String email) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AppUser.fromMap(maps.first);
  }

  Future<AppUser?> authenticateUser(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = LOWER(?) AND password = ?',
      whereArgs: [email.trim(), password],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return AppUser.fromMap(maps.first);
  }

  Future<int> updatePasswordByEmail(String email, String newPassword) async {
    final db = await database;
    return db.update(
      'users',
      {'password': newPassword},
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
    );
  }

  // =====================================================
  // ADMINS AUTH
  // =====================================================

  Future<bool> authenticateAdmin(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'admins',
      where: 'LOWER(email) = LOWER(?) AND password = ?',
      whereArgs: [email.trim(), password],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<int> updateAdminPasswordByEmail(
    String email,
    String newPassword,
  ) async {
    final db = await database;
    return db.update(
      'admins',
      {'password': newPassword},
      where: 'LOWER(email) = LOWER(?)',
      whereArgs: [email.trim()],
    );
  }
}
