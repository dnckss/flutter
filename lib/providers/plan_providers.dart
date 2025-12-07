import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/plan.dart';
import '../repositories/plan_repository.dart';
import 'repository_providers.dart';

/// Plan 목록 Provider
final plansProvider =
    FutureProvider.autoDispose<List<Plan>>((ref) async {
  final repository = ref.watch(planRepositoryProvider);
  return await repository.getAllPlans();
});

/// 날짜별 Plan 목록 Provider
final plansByDateProvider =
    FutureProvider.autoDispose.family<List<Plan>, DateTime>((ref, date) async {
  final repository = ref.watch(planRepositoryProvider);
  return await repository.getPlansByDate(date);
});

/// Plan 상세 Provider
final planProvider = FutureProvider.autoDispose.family<Plan?, String>(
  (ref, id) async {
    final repository = ref.watch(planRepositoryProvider);
    return await repository.getPlanById(id);
  },
);

/// Plan Notifier
class PlanNotifier extends StateNotifier<AsyncValue<void>> {
  final PlanRepository _repository;
  final Ref _ref;

  PlanNotifier(this._repository, this._ref) : super(const AsyncValue.data(null));

  Future<void> createPlan(Plan plan) async {
    state = const AsyncValue.loading();
    try {
      await _repository.createPlan(plan);
      state = const AsyncValue.data(null);
      _ref.invalidate(plansProvider);
      _ref.invalidate(plansByDateProvider(plan.date));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> updatePlan(Plan plan) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updatePlan(plan);
      state = const AsyncValue.data(null);
      _ref.invalidate(plansProvider);
      _ref.invalidate(plansByDateProvider(plan.date));
      _ref.invalidate(planProvider(plan.id));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> deletePlan(String id, DateTime date) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deletePlan(id);
      state = const AsyncValue.data(null);
      _ref.invalidate(plansProvider);
      _ref.invalidate(plansByDateProvider(date));
      _ref.invalidate(planProvider(id));
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final planNotifierProvider =
    StateNotifierProvider<PlanNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(planRepositoryProvider);
  return PlanNotifier(repository, ref);
});

