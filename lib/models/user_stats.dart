import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_stats.freezed.dart';
part 'user_stats.g.dart';

@freezed
class UserStats with _$UserStats {
  const factory UserStats({
    @Default(0) int weeklyTotal, // 주간 총 학습 시간 (분)
    @Default(0) int monthlyTotal, // 월간 총 학습 시간 (분)
    @Default(0) int streak, // 연속 학습일
  }) = _UserStats;

  factory UserStats.fromJson(Map<String, dynamic> json) =>
      _$UserStatsFromJson(json);
}

