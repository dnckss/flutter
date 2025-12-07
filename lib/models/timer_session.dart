import 'package:freezed_annotation/freezed_annotation.dart';

part 'timer_session.freezed.dart';
part 'timer_session.g.dart';

enum TimerMode {
  focus,
  rest,
}

@freezed
class TimerSession with _$TimerSession {
  const TimerSession._();

  const factory TimerSession({
    required String id,
    required DateTime startTime,
    required DateTime endTime,
    required TimerMode mode,
    String? planId, // 연동된 계획 ID
  }) = _TimerSession;

  factory TimerSession.fromJson(Map<String, dynamic> json) =>
      _$TimerSessionFromJson(json);

  // 학습 시간을 분 단위로 계산
  int get durationInMinutes {
    return endTime.difference(startTime).inMinutes;
  }
}

