// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PlanImpl _$$PlanImplFromJson(Map<String, dynamic> json) => _$PlanImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  subject: json['subject'] as String,
  date: DateTime.parse(json['date'] as String),
  targetTime: (json['targetTime'] as num?)?.toInt() ?? 0,
  actualTime: (json['actualTime'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$$PlanImplToJson(_$PlanImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'subject': instance.subject,
      'date': instance.date.toIso8601String(),
      'targetTime': instance.targetTime,
      'actualTime': instance.actualTime,
    };
