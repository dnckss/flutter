import '../models/timer_session.dart';
import '../data_sources/local/timer_session_local_data_source.dart';
import 'timer_session_repository.dart';

/// TimerSession Repository 구현체
class TimerSessionRepositoryImpl implements TimerSessionRepository {
  final TimerSessionLocalDataSource _localDataSource;

  TimerSessionRepositoryImpl(this._localDataSource);

  @override
  Future<List<TimerSession>> getAllSessions() async {
    try {
      return await _localDataSource.getAllSessions();
    } catch (e) {
      throw Exception('타이머 세션 목록 조회 실패: $e');
    }
  }

  @override
  Future<List<TimerSession>> getSessionsByPlanId(String planId) async {
    try {
      return await _localDataSource.getSessionsByPlanId(planId);
    } catch (e) {
      throw Exception('계획별 타이머 세션 조회 실패: $e');
    }
  }

  @override
  Future<List<TimerSession>> getSessionsByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      return await _localDataSource.getSessionsByDateRange(start, end);
    } catch (e) {
      throw Exception('기간별 타이머 세션 조회 실패: $e');
    }
  }

  @override
  Future<void> createSession(TimerSession session) async {
    try {
      await _localDataSource.insertSession(session);
    } catch (e) {
      throw Exception('타이머 세션 생성 실패: $e');
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    try {
      await _localDataSource.deleteSession(id);
    } catch (e) {
      throw Exception('타이머 세션 삭제 실패: $e');
    }
  }
}

