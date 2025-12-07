import 'package:sqflite/sqflite.dart';
import '../../constants/app_constants.dart';
import '../../models/user_stats.dart';
import 'database_helper.dart';

/// UserStats 로컬 데이터 소스
class UserStatsLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<UserStats?> getStats() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        AppConstants.userStatsTable,
        limit: 1,
      );
      if (maps.isEmpty) {
        // 초기 통계 생성
        final initialStats = const UserStats();
        await insertStats(initialStats);
        return initialStats;
      }
      return _mapToStats(maps.first);
    } catch (e) {
      throw Exception('통계 조회 실패: $e');
    }
  }

  Future<void> insertStats(UserStats stats) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        AppConstants.userStatsTable,
        _statsToMap(stats),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('통계 저장 실패: $e');
    }
  }

  Future<void> updateStats(UserStats stats) async {
    try {
      final db = await _dbHelper.database;
      // 첫 번째 레코드가 없으면 생성, 있으면 업데이트
      final existing = await db.query(
        AppConstants.userStatsTable,
        limit: 1,
      );
      if (existing.isEmpty) {
        await insertStats(stats);
      } else {
        await db.update(
          AppConstants.userStatsTable,
          _statsToMap(stats),
          where: 'id = ?',
          whereArgs: [existing.first['id']],
        );
      }
    } catch (e) {
      throw Exception('통계 수정 실패: $e');
    }
  }

  Map<String, dynamic> _statsToMap(UserStats stats) {
    return {
      'weeklyTotal': stats.weeklyTotal,
      'monthlyTotal': stats.monthlyTotal,
      'streak': stats.streak,
    };
  }

  UserStats _mapToStats(Map<String, dynamic> map) {
    return UserStats(
      weeklyTotal: map['weeklyTotal'] as int? ?? 0,
      monthlyTotal: map['monthlyTotal'] as int? ?? 0,
      streak: map['streak'] as int? ?? 0,
    );
  }
}

