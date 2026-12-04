import 'package:freezed_annotation/freezed_annotation.dart';

part 'pairing_request.freezed.dart';

enum PairingRole { initiator, responder }

/// Незавершённое сопряжение. SAS не секрет: он одноразовый и сравнивается
/// визуально. Ключей здесь нет.
@freezed
abstract class PairingRequest with _$PairingRequest {
  const factory PairingRequest({
    required String sessionId,
    required String alias,
    required String fingerprint,
    required String ip,
    required int port,
    required String sas,
    required PairingRole role,

    /// false = обе стороны уже доверяют друг другу (тихий reconnect).
    required bool requiresApproval,
    required DateTime expiresAt,
  }) = _PairingRequest;
}
