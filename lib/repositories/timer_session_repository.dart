import '../models/timer_session.dart';

/// TimerSession Repository 인터페이스
abstract class TimerSessionRepository {
  Future<List<TimerSession>> getAllSessions();
  Future<List<TimerSession>> getSessionsByPlanId(String planId);
  Future<List<TimerSession>> getSessionsByDateRange(
    DateTime start,
    DateTime end,
  );
  Future<void> createSession(TimerSession session);
  Future<void> deleteSession(String id);
}

