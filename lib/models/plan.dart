import 'package:freezed_annotation/freezed_annotation.dart';

part 'plan.freezed.dart';
part 'plan.g.dart';

@freezed
class Plan with _$Plan {
  const factory Plan({
    required String id,
    required String title,
    required String subject,
    required DateTime date,
    @Default(0) int targetTime, // 목표 시간 (분)
    @Default(0) int actualTime, // 실제 학습 시간 (분)
  }) = _Plan;

  factory Plan.fromJson(Map<String, dynamic> json) => _$PlanFromJson(json);
}

