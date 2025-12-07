import '../models/user_stats.dart';
import '../data_sources/local/user_stats_local_data_source.dart';
import 'user_stats_repository.dart';

/// UserStats Repository 구현체
class UserStatsRepositoryImpl implements UserStatsRepository {
  final UserStatsLocalDataSource _localDataSource;

  UserStatsRepositoryImpl(this._localDataSource);

  @override
  Future<UserStats> getStats() async {
    try {
      return await _localDataSource.getStats() ?? const UserStats();
    } catch (e) {
      throw Exception('통계 조회 실패: $e');
    }
  }

  @override
  Future<void> updateStats(UserStats stats) async {
    try {
      await _localDataSource.updateStats(stats);
    } catch (e) {
      throw Exception('통계 수정 실패: $e');
    }
  }
}

