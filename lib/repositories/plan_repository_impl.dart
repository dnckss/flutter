import '../models/plan.dart';
import '../data_sources/local/plan_local_data_source.dart';
import 'plan_repository.dart';

/// Plan Repository 구현체
class PlanRepositoryImpl implements PlanRepository {
  final PlanLocalDataSource _localDataSource;

  PlanRepositoryImpl(this._localDataSource);

  @override
  Future<List<Plan>> getAllPlans() async {
    try {
      return await _localDataSource.getAllPlans();
    } catch (e) {
      throw Exception('계획 목록 조회 실패: $e');
    }
  }

  @override
  Future<List<Plan>> getPlansByDate(DateTime date) async {
    try {
      return await _localDataSource.getPlansByDate(date);
    } catch (e) {
      throw Exception('날짜별 계획 조회 실패: $e');
    }
  }

  @override
  Future<Plan?> getPlanById(String id) async {
    try {
      return await _localDataSource.getPlanById(id);
    } catch (e) {
      throw Exception('계획 조회 실패: $e');
    }
  }

  @override
  Future<void> createPlan(Plan plan) async {
    try {
      await _localDataSource.insertPlan(plan);
    } catch (e) {
      throw Exception('계획 생성 실패: $e');
    }
  }

  @override
  Future<void> updatePlan(Plan plan) async {
    try {
      await _localDataSource.updatePlan(plan);
    } catch (e) {
      throw Exception('계획 수정 실패: $e');
    }
  }

  @override
  Future<void> deletePlan(String id) async {
    try {
      await _localDataSource.deletePlan(id);
    } catch (e) {
      throw Exception('계획 삭제 실패: $e');
    }
  }
}

