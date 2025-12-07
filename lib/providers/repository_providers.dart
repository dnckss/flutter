import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data_sources/local/plan_local_data_source.dart';
import '../data_sources/local/timer_session_local_data_source.dart';
import '../data_sources/local/user_stats_local_data_source.dart';
import '../repositories/plan_repository.dart';
import '../repositories/plan_repository_impl.dart';
import '../repositories/timer_session_repository.dart';
import '../repositories/timer_session_repository_impl.dart';
import '../repositories/user_stats_repository.dart';
import '../repositories/user_stats_repository_impl.dart';

/// Data Source Providers
final planLocalDataSourceProvider = Provider<PlanLocalDataSource>((ref) {
  return PlanLocalDataSource();
});

final timerSessionLocalDataSourceProvider =
    Provider<TimerSessionLocalDataSource>((ref) {
  return TimerSessionLocalDataSource();
});

final userStatsLocalDataSourceProvider =
    Provider<UserStatsLocalDataSource>((ref) {
  return UserStatsLocalDataSource();
});

/// Repository Providers
final planRepositoryProvider = Provider<PlanRepository>((ref) {
  final localDataSource = ref.watch(planLocalDataSourceProvider);
  return PlanRepositoryImpl(localDataSource);
});

final timerSessionRepositoryProvider =
    Provider<TimerSessionRepository>((ref) {
  final localDataSource = ref.watch(timerSessionLocalDataSourceProvider);
  return TimerSessionRepositoryImpl(localDataSource);
});

final userStatsRepositoryProvider = Provider<UserStatsRepository>((ref) {
  final localDataSource = ref.watch(userStatsLocalDataSourceProvider);
  return UserStatsRepositoryImpl(localDataSource);
});

