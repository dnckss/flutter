import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../constants/app_constants.dart';

/// SQLite 데이터베이스 헬퍼 클래스
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Plans 테이블
    await db.execute('''
      CREATE TABLE ${AppConstants.plansTable} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        date INTEGER NOT NULL,
        targetTime INTEGER NOT NULL DEFAULT 0,
        actualTime INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // TimerSessions 테이블
    await db.execute('''
      CREATE TABLE ${AppConstants.timerSessionsTable} (
        id TEXT PRIMARY KEY,
        startTime INTEGER NOT NULL,
        endTime INTEGER NOT NULL,
        mode TEXT NOT NULL,
        planId TEXT
      )
    ''');

    // UserStats 테이블
    await db.execute('''
      CREATE TABLE ${AppConstants.userStatsTable} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        weeklyTotal INTEGER NOT NULL DEFAULT 0,
        monthlyTotal INTEGER NOT NULL DEFAULT 0,
        streak INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // 인덱스 생성
    await db.execute('''
      CREATE INDEX idx_plans_date ON ${AppConstants.plansTable}(date)
    ''');
    await db.execute('''
      CREATE INDEX idx_timer_sessions_startTime ON ${AppConstants.timerSessionsTable}(startTime)
    ''');
    await db.execute('''
      CREATE INDEX idx_timer_sessions_planId ON ${AppConstants.timerSessionsTable}(planId)
    ''');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

