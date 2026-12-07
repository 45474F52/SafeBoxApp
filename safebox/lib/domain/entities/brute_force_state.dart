import 'package:freezed_annotation/freezed_annotation.dart';

part 'brute_force_state.freezed.dart';

/// Состояние progressive-backoff защиты мастер-пароля.
@freezed
abstract class BruteForceState with _$BruteForceState {
  const factory BruteForceState({
    required int failedAttempts,
    required DateTime? lockoutUntil,
    required DateTime lastAttemptAt,
  }) = _BruteForceState;

  static BruteForceState initial() => BruteForceState(
    failedAttempts: 0,
    lockoutUntil: null,
    lastAttemptAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
  );
}
