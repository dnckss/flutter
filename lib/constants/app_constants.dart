/// 앱 전역 상수 정의
class AppConstants {
  // 타이머 설정
  static const int defaultFocusDuration = 25; // 기본 집중 시간 (분)
  static const int defaultBreakDuration = 5; // 기본 휴식 시간 (분)
  static const int longBreakDuration = 15; // 긴 휴식 시간 (분)
  static const int sessionsUntilLongBreak = 4; // 긴 휴식 전 세션 수

  // 데이터베이스
  static const String dbName = 'planner.db';
  static const int dbVersion = 1;

  // 테이블 이름
  static const String plansTable = 'plans';
  static const String timerSessionsTable = 'timer_sessions';
  static const String userStatsTable = 'user_stats';

  // 알림
  static const String timerEndChannelId = 'timer_end';
  static const String timerEndChannelName = '타이머 종료';
  static const String reminderChannelId = 'study_reminder';
  static const String reminderChannelName = '학습 리마인더';
}

