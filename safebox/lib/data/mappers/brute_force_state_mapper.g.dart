// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brute_force_state_mapper.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BruteForceStateDto _$BruteForceStateDtoFromJson(Map<String, dynamic> json) =>
    BruteForceStateDto(
      failedAttempts: (json['failedAttempts'] as num).toInt(),
      lockoutUntil: json['lockoutUntil'] == null
          ? null
          : DateTime.parse(json['lockoutUntil'] as String),
      lastAttemptAt: DateTime.parse(json['lastAttemptAt'] as String),
    );

Map<String, dynamic> _$BruteForceStateDtoToJson(BruteForceStateDto instance) =>
    <String, dynamic>{
      'failedAttempts': instance.failedAttempts,
      'lockoutUntil': instance.lockoutUntil?.toIso8601String(),
      'lastAttemptAt': instance.lastAttemptAt.toIso8601String(),
    };
