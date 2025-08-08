import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'doctime.db');
    Database db = await openDatabase(
      path,
      version: 3, // زيادة رقم الإصدار بسبب التعديلات
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE reservations ADD COLUMN user_id INTEGER');
        }
      },
    );
    return db;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        email TEXT,
        password TEXT,
        is_banned INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE admin(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        password TEXT
      )
    ''');

    await db.insert('admin', {
      'username': 'gubran',
      'password': 'Ga0570056',
    });

    await db.execute('''
      CREATE TABLE reservations(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        patient_name TEXT,
        doctor_id INTEGER,
        doctor_name TEXT,
        specialty TEXT,
        date TEXT,
        time TEXT,
        price REAL,
        payment_method TEXT,
        transaction_id TEXT,
        status TEXT DEFAULT 'active',
        created_at TEXT DEFAULT CURRENT_TIMESTAMP
      )
    ''');
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    Database db = await database;
    return await db.insert('users', user);
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    Database db = await database;
    return await db.query('users', where: 'is_banned = 0 OR is_banned IS NULL');
  }

  Future<List<Map<String, dynamic>>> getBannedUsers() async {
    Database db = await database;
    return await db.query('users', where: 'is_banned = 1');
  }

  Future<int> insertReservation(Map<String, dynamic> reservation) async {
    Database db = await database;
    return await db.insert('reservations', reservation);
  }

  Future<List<Map<String, dynamic>>> getUserReservations(int userId) async {
    Database db = await database;
    return await db.query(
      'reservations',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> banUser(int userId) async {
    Database db = await database;
    return await db.update(
      'users',
      {'is_banned': 1},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<int> unbanUser(int userId) async {
    Database db = await database;
    return await db.update(
      'users',
      {'is_banned': 0},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<bool> checkAdminCredentials(String username, String password) async {
    Database db = await database;
    List<Map<String, dynamic>> result = await db.query(
      'admin',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  Future<int> updateAdminPassword(String username, String newPassword) async {
    Database db = await database;
    return await db.update(
      'admin',
      {'password': newPassword},
      where: 'username = ?',
      whereArgs: [username],
    );
  }
}