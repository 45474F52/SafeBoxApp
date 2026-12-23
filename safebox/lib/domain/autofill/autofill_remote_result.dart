import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'autofill_remote_result.freezed.dart';

/// Причина итога cross-device lookup. Уходит в аудит и в статус уведомления.
enum CrossDeviceAutofillReason {
  found,
  disabled,
  locked,
  noSession,
  notFound,
  denied,
  timeout,
  network,
  protocol,
  error,
}

extension CrossDeviceAutofillReasonX on CrossDeviceAutofillReason {
  String get wire => switch (this) {
    CrossDeviceAutofillReason.found => 'found',
    CrossDeviceAutofillReason.disabled => 'disabled',
    CrossDeviceAutofillReason.locked => 'locked',
    CrossDeviceAutofillReason.noSession => 'no_session',
    CrossDeviceAutofillReason.notFound => 'not_found',
    CrossDeviceAutofillReason.denied => 'denied',
    CrossDeviceAutofillReason.timeout => 'timeout',
    CrossDeviceAutofillReason.network => 'network',
    CrossDeviceAutofillReason.protocol => 'protocol',
    CrossDeviceAutofillReason.error => 'error',
  };
}

/// Одна запись, полученная по уже шифрованному sync-каналу.
@Freezed(toStringOverride: false)
abstract class AutofillRemoteResult with _$AutofillRemoteResult {
  const AutofillRemoteResult._();

  const factory AutofillRemoteResult({
    required String id,
    required String title,
    required String login,
    required Sensitive<String> password,
    required String peerAlias,
    required String host,
  }) = _AutofillRemoteResult;

  @override
  String toString() => 'AutofillRemoteResult(id: $id, host: $host)';
}

@Freezed(toStringOverride: false)
abstract class CrossDeviceAutofillOutcome with _$CrossDeviceAutofillOutcome {
  const CrossDeviceAutofillOutcome._();

  const factory CrossDeviceAutofillOutcome({
    required CrossDeviceAutofillReason reason,
    AutofillRemoteResult? result,
  }) = _CrossDeviceAutofillOutcome;

  @override
  String toString() => 'CrossDeviceAutofillOutcome($reason)';
}
