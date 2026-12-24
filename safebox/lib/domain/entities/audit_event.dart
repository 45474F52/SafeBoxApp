import 'package:freezed_annotation/freezed_annotation.dart';

part 'audit_event.freezed.dart';

enum AuditEventType {
  unlockSuccess,
  unlockFailure,
  lockoutTriggered,
  masterPasswordCreated,
  masterPasswordChanged,
  biometricsEnabled,
  biometricsDisabled,
  usbKeyCreated,
  usbKeyDeleted,
  usbUnlockSuccess,
  usbUnlockFailure,
  vaultCleared,
  backupCreated,
  backupRestored,
  emergencyAccessActivated,
  syncCompleted,
  syncFailed,
  cloudBackupCreated,
  cloudBackupRestored,
  crossDeviceAutofillRequest,
  crossDeviceAutofillResult,
  crossDeviceAutofillServed,
}

@freezed
abstract class AuditEvent with _$AuditEvent {
  const factory AuditEvent({
    required DateTime timestamp,
    required AuditEventType type,
    String? details,
  }) = _AuditEvent;
}
