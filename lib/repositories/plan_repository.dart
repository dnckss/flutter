import '../models/plan.dart';

/// Plan Repository 인터페이스
abstract class PlanRepository {
  Future<List<Plan>> getAllPlans();
  Future<List<Plan>> getPlansByDate(DateTime date);
  Future<Plan?> getPlanById(String id);
  Future<void> createPlan(Plan plan);
  Future<void> updatePlan(Plan plan);
  Future<void> deletePlan(String id);
}

