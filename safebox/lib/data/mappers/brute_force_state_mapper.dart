import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/brute_force_state.dart';

part 'brute_force_state_mapper.g.dart';

@JsonSerializable()
final class BruteForceStateDto {
  const BruteForceStateDto({
    required this.failedAttempts,
    this.lockoutUntil,
    required this.lastAttemptAt,
  });

  factory BruteForceStateDto.fromJson(Map<String, dynamic> json) =>
      _$BruteForceStateDtoFromJson(json);

  final int failedAttempts;
  final DateTime? lockoutUntil;
  final DateTime lastAttemptAt;

  Map<String, dynamic> toJson() => _$BruteForceStateDtoToJson(this);
}

/// Бросает FormatException на невалидных данных — protector трактует как tamper.
BruteForceState bruteForceStateFromDto(BruteForceStateDto dto) {
  if (dto.failedAttempts < 0) {
    throw const FormatException('negative failedAttempts');
  }
  return BruteForceState(
    failedAttempts: dto.failedAttempts,
    lockoutUntil: dto.lockoutUntil?.toUtc(),
    lastAttemptAt: dto.lastAttemptAt.toUtc(),
  );
}

BruteForceStateDto bruteForceStateToDto(BruteForceState state) =>
    BruteForceStateDto(
      failedAttempts: state.failedAttempts,
      lockoutUntil: state.lockoutUntil?.toUtc(),
      lastAttemptAt: state.lastAttemptAt.toUtc(),
    );
