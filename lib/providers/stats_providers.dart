import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_stats.dart';
import '../repositories/user_stats_repository.dart';
import 'repository_providers.dart';

/// UserStats Provider
final userStatsProvider = FutureProvider.autoDispose<UserStats>((ref) async {
  final repository = ref.watch(userStatsRepositoryProvider);
  return await repository.getStats();
});

/// UserStats Notifier
class UserStatsNotifier extends StateNotifier<AsyncValue<void>> {
  final UserStatsRepository _repository;
  final Ref _ref;

  UserStatsNotifier(this._repository, this._ref)
      : super(const AsyncValue.data(null));

  Future<void> updateStats(UserStats stats) async {
    state = const AsyncValue.loading();
    try {
      await _repository.updateStats(stats);
      state = const AsyncValue.data(null);
      _ref.invalidate(userStatsProvider);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

final userStatsNotifierProvider =
    StateNotifierProvider<UserStatsNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(userStatsRepositoryProvider);
  return UserStatsNotifier(repository, ref);
});

