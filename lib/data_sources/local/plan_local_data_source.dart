import 'package:sqflite/sqflite.dart';
import '../../constants/app_constants.dart';
import '../../models/plan.dart';
import 'database_helper.dart';

/// Plan 로컬 데이터 소스
class PlanLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<Plan>> getAllPlans() async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(AppConstants.plansTable);
      return maps.map((map) => _mapToPlan(map)).toList();
    } catch (e) {
      throw Exception('계획 목록 조회 실패: $e');
    }
  }

  Future<List<Plan>> getPlansByDate(DateTime date) async {
    try {
      final db = await _dbHelper.database;
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final startTimestamp = startOfDay.millisecondsSinceEpoch;
      final endTimestamp = endOfDay.millisecondsSinceEpoch;

      final maps = await db.query(
        AppConstants.plansTable,
        where: 'date >= ? AND date < ?',
        whereArgs: [startTimestamp, endTimestamp],
      );
      return maps.map((map) => _mapToPlan(map)).toList();
    } catch (e) {
      throw Exception('날짜별 계획 조회 실패: $e');
    }
  }

  Future<Plan?> getPlanById(String id) async {
    try {
      final db = await _dbHelper.database;
      final maps = await db.query(
        AppConstants.plansTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return _mapToPlan(maps.first);
    } catch (e) {
      throw Exception('계획 조회 실패: $e');
    }
  }

  Future<void> insertPlan(Plan plan) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(
        AppConstants.plansTable,
        _planToMap(plan),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('계획 저장 실패: $e');
    }
  }

  Future<void> updatePlan(Plan plan) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        AppConstants.plansTable,
        _planToMap(plan),
        where: 'id = ?',
        whereArgs: [plan.id],
      );
    } catch (e) {
      throw Exception('계획 수정 실패: $e');
    }
  }

  Future<void> deletePlan(String id) async {
    try {
      final db = await _dbHelper.database;
      await db.delete(
        AppConstants.plansTable,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('계획 삭제 실패: $e');
    }
  }

  Map<String, dynamic> _planToMap(Plan plan) {
    return {
      'id': plan.id,
      'title': plan.title,
      'subject': plan.subject,
      'date': plan.date.millisecondsSinceEpoch,
      'targetTime': plan.targetTime,
      'actualTime': plan.actualTime,
    };
  }

  Plan _mapToPlan(Map<String, dynamic> map) {
    return Plan(
      id: map['id'] as String,
      title: map['title'] as String,
      subject: map['subject'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      targetTime: map['targetTime'] as int,
      actualTime: map['actualTime'] as int,
    );
  }
}

