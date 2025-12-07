// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timer_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TimerSessionImpl _$$TimerSessionImplFromJson(Map<String, dynamic> json) =>
    _$TimerSessionImpl(
      id: json['id'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: DateTime.parse(json['endTime'] as String),
      mode: $enumDecode(_$TimerModeEnumMap, json['mode']),
      planId: json['planId'] as String?,
    );

Map<String, dynamic> _$$TimerSessionImplToJson(_$TimerSessionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime.toIso8601String(),
      'mode': _$TimerModeEnumMap[instance.mode]!,
      'planId': instance.planId,
    };

const _$TimerModeEnumMap = {TimerMode.focus: 'focus', TimerMode.rest: 'rest'};
