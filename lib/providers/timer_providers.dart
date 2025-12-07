import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/timer_session.dart';
import '../repositories/timer_session_repository.dart';
import 'repository_providers.dart';

/// TimerSession 목록 Provider
final timerSessionsProvider =
    FutureProvider.autoDispose<List<TimerSession>>((ref) async {
  final repository = ref.watch(timerSessionRepositoryProvider);
  return await repository.getAllSessions();
});

/// 계획별 TimerSession 목록 Provider
final timerSessionsByPlanProvider =
    FutureProvider.autoDispose.family<List<TimerSession>, String>(
  (ref, planId) async {
    final repository = ref.watch(timerSessionRepositoryProvider);
    return await repository.getSessionsByPlanId(planId);
  },
);

/// 기간별 TimerSession 목록 Provider
final timerSessionsByDateRangeProvider =
    FutureProvider.autoDispose.family<List<TimerSession>, ({DateTime start, DateTime end})>(
  (ref, dateRange) async {
    final repository = ref.watch(timerSessionRepositoryProvider);
    return await repository.getSessionsByDateRange(
      dateRange.start,
      dateRange.end,
    );
  },
);

/// TimerSession Notifier
class TimerSessionNotifier extends StateNotifier<AsyncValue<void>> {
  final TimerSessionRepository _repository;
  final Ref _ref;

  TimerSessionNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> createSession(TimerSession session) async {
    state = const AsyncValue.loading();
    try {
      await _repository.createSession(session);
      state = const AsyncValue.data(null);
      _ref.invalidate(timerSessionsProvider);
      if (session.planId != null) {
        _ref.invalidate(timerSessionsByPlanProvider(session.planId!));
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }

  Future<void> deleteSession(String id, String? planId) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteSession(id);
      state = const AsyncValue.data(null);
      _ref.invalidate(timerSessionsProvider);
      if (planId != null) {
        _ref.invalidate(timerSessionsByPlanProvider(planId));
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final timerSessionNotifierProvider =
    StateNotifierProvider<TimerSessionNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(timerSessionRepositoryProvider);
  return TimerSessionNotifier(repository, ref);
});

