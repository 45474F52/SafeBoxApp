import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/vault_item.dart';
import 'package:uuid/uuid.dart';

part 'otp_account.freezed.dart';

enum OtpAlgorithm { sha1, sha256, sha512 }

/// Тип OTP: TOTP (RFC 6238, по времени) / HOTP (RFC 4226, по счётчику).
enum OtpType { totp, hotp }

/// OTP-аккаунт. TOTP: periodSeconds; HOTP: counter.
@Freezed(toStringOverride: false)
abstract class OtpAccount with _$OtpAccount implements VaultItem {
  const OtpAccount._();

  @Assert('digits >= 6 && digits <= 8')
  @Assert('periodSeconds > 0')
  @Assert('counter >= 0')
  const factory OtpAccount({
    required String id,
    @Default('') String issuer,
    @Default('') String account,
    required Sensitive<String> secret,
    @Default(OtpType.totp) OtpType type,
    @Default(OtpAlgorithm.sha1) OtpAlgorithm algorithm,
    @Default(6) int digits,
    @Default(30) int periodSeconds,
    @Default(0) int counter,
    @Default(<String>[]) List<String> tags,
    @Default(false) bool favorite,
    required DateTime createdAt,
    required DateTime updatedAt,
    DateTime? deletedAt,
    @Default(<String, int>{}) Map<String, int> vectorClock,
  }) = _OtpAccount;

  factory OtpAccount.create({
    required Sensitive<String> secret,
    String issuer = '',
    String account = '',
    OtpType type = OtpType.totp,
    OtpAlgorithm algorithm = OtpAlgorithm.sha1,
    int digits = 6,
    int periodSeconds = 30,
    int counter = 0,
    List<String> tags = const [],
    bool favorite = false,
  }) {
    final now = DateTime.now().toUtc();
    return OtpAccount(
      id: const Uuid().v4(),
      issuer: issuer,
      account: account,
      secret: secret,
      type: type,
      algorithm: algorithm,
      digits: digits,
      periodSeconds: periodSeconds,
      counter: counter,
      tags: tags,
      favorite: favorite,
      createdAt: now,
      updatedAt: now,
    );
  }

  @override
  String toString() => 'OtpAccount(id: $id)';
}
