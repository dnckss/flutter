// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UserStatsImpl _$$UserStatsImplFromJson(Map<String, dynamic> json) =>
    _$UserStatsImpl(
      weeklyTotal: (json['weeklyTotal'] as num?)?.toInt() ?? 0,
      monthlyTotal: (json['monthlyTotal'] as num?)?.toInt() ?? 0,
      streak: (json['streak'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$$UserStatsImplToJson(_$UserStatsImpl instance) =>
    <String, dynamic>{
      'weeklyTotal': instance.weeklyTotal,
      'monthlyTotal': instance.monthlyTotal,
      'streak': instance.streak,
    };
