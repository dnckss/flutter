import '../models/user_stats.dart';

/// UserStats Repository 인터페이스
abstract class UserStatsRepository {
  Future<UserStats> getStats();
  Future<void> updateStats(UserStats stats);
}

