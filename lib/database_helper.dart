import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'air_quality.db');
    return await openDatabase(
      path,
      version: 2, // Incremented version to apply changes
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pm25 REAL,
        pm10 REAL,
        timestamp TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IAQ_Weekly_Report (
        Location TEXT NOT NULL,
        Date_of_Detection TEXT NOT NULL,
        Dust_Concentration INTEGER NOT NULL,
        Weekly_Report TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
        user_name TEXT NOT NULL
      )
    ''');

    // THE FIX: Insert a dummy user to initialize the sequence, then delete it.
    await db.execute("INSERT INTO Users (user_id, user_name) VALUES (2024999, 'Dummy_Init')");
    await db.execute("DELETE FROM Users WHERE user_id = 2024999");
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IAQ_Weekly_Report (
          Location TEXT NOT NULL,
          Date_of_Detection TEXT NOT NULL,
          Dust_Concentration INTEGER NOT NULL,
          Weekly_Report TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE Users (
          user_id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL,
          user_name TEXT NOT NULL
        )
      ''');

      // Apply the same fix here
      await db.execute("INSERT INTO Users (user_id, user_name) VALUES (2024999, 'Dummy_Init')");
      await db.execute("DELETE FROM Users WHERE user_id = 2024999");
    }
  }
  // --- LOGS METHODS ---
  Future<int> insertLog(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('logs', row);
  }

  Future<List<Map<String, dynamic>>> queryAllLogs() async {
    Database db = await database;
    return await db.query('logs', orderBy: 'timestamp DESC');
  }

  // --- USERS METHODS ---
  Future<int> insertUser(String name) async {
    Database db = await database;
    return await db.insert('Users', {'user_name': name});
  }

  Future<List<Map<String, dynamic>>> getUsers() async {
    Database db = await database;
    return await db.query('Users');
  }

  // --- WEEKLY REPORT METHODS ---
  Future<int> insertWeeklyReport(Map<String, dynamic> row) async {
    Database db = await database;
    return await db.insert('IAQ_Weekly_Report', row);
  }

  Future<List<Map<String, dynamic>>> getWeeklyReports() async {
    Database db = await database;
    return await db.query('IAQ_Weekly_Report');
  }
}
