import 'package:sqflite/sqflite.dart';
import '../../constants/app_constants.dart';
import '../../models/timer_session.dart';
import 'database_helper.dart';

/// TimerSession 로컬 데이터 소스
class TimerSessionLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<TimerSession>> getAllSessions() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        AppConstants.timerSessionsTable,
        orderBy: 'startTime DESC',
      );
      return maps.map((map) => _mapToSession(map)).toList();
    } catch (e) {
      throw Exception('타이머 세션 목록 조회 실패: $e');
    }
  }

  Future<List<TimerSession>> getSessionsByPlanId(String planId) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        AppConstants.timerSessionsTable,
        where: 'planId = ?',
        whereArgs: [planId],
        orderBy: 'startTime DESC',
      );
      return maps.map((map) => _mapToSession(map)).toList();
    } catch (e) {
      throw Exception('계획별 타이머 세션 조회 실패: $e');
    }
  }

  Future<List<TimerSession>> getSessionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      final db = await _dbHelper.database;
      final startTimestamp = start.millisecondsSinceEpoch;
      final endTimestamp = end.millisecondsSinceEpoch;

      final maps = await db.query(
        AppConstants.timerSessionsTable,
        where: 'startTime >= ? AND startTime < ?',
        whereArgs: [startTimestamp, endTimestamp],
        orderBy: 'startTime DESC',
      );
      return maps.map((map) => _mapToSession(map)).toList();
    } catch (e) {
      throw Exception('기간별 타이머 세션 조회 실패: $e');
    }
  }

  Future<void> insertSession(TimerSession session) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        AppConstants.timerSessionsTable,
        _sessionToMap(session),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('타이머 세션 저장 실패: $e');
    }
  }

  Future<void> deleteSession(String id) async {
    try {
      final db = await _dbHelper.database;
      await db.delete(
        AppConstants.timerSessionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('타이머 세션 삭제 실패: $e');
    }
  }

  Map<String, dynamic> _sessionToMap(TimerSession session) {
    return {
      'id': session.id,
      'startTime': session.startTime.millisecondsSinceEpoch,
      'endTime': session.endTime.millisecondsSinceEpoch,
      'mode': session.mode.name,
      'planId': session.planId,
    };
  }

  TimerSession _mapToSession(Map<String, dynamic> map) {
    return TimerSession(
      id: map['id'] as String,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] as int),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] as int),
      mode: TimerMode.values.firstWhere(
        (e) => e.name == map['mode'],
        orElse: () => TimerMode.focus,
      ),
      planId: map['planId'] as String?,
    );
  }
}

