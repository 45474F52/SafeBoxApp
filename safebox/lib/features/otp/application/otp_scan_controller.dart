import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/otp_auth_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/otp/otp_auth_uri.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';

typedef OtpScanParse = ({OtpAuthParams? params, String? errorKey});

/// keepAlive: вызывается из двух экранов, состояние — isSaving.
final otpScanControllerProvider = NotifierProvider<OtpScanController, bool>(
  OtpScanController.new,
);

final class OtpScanController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Разбор + нормализация/валидация Base32. Ошибка — ключ ARB.
  OtpScanParse parse(String raw) {
    try {
      final parsed = OtpauthUri.parse(raw);
      final secret = OtpSecret.normalize(parsed.secret.value);
      if (!OtpSecret.isValid(secret)) {
        return (params: null, errorKey: 'otpQrInvalidSecret');
      }
      return (
        params: OtpAuthParams(
          secret: Sensitive(secret),
          issuer: parsed.issuer,
          account: parsed.account,
          algorithm: parsed.algorithm,
          digits: parsed.digits,
          periodSeconds: parsed.periodSeconds,
        ),
        errorKey: null,
      );
    } on OtpAuthException catch (e) {
      return (params: null, errorKey: _errorKey(e.reason));
    } catch (e) {
      AppLogger.error('otpauth parse failed (${e.runtimeType})');
      return (params: null, errorKey: 'otpQrInvalidUri');
    }
  }

  /// Создание записи из подтверждённого QR. null = успех.
  Future<String?> save(OtpAuthParams params) async {
    if (state) return null;
    state = true;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final account = OtpAccount.create(
        secret: params.secret,
        issuer: params.issuer,
        account: params.account,
        algorithm: params.algorithm,
        digits: params.digits,
        periodSeconds: params.periodSeconds,
      );
      await ref.read(otpRepositoryProvider).add(account);
      // add() журнал не пишет; список перечитает по revision.
      ref
          .read(vaultRevisionProvider.notifier)
          .touch(VaultEntityType.otp, withHistory: false);
      return null;
    } catch (e) {
      AppLogger.error('OTP from QR save failed (${e.runtimeType})');
      return 'otpSaveFailed';
    } finally {
      busy.end();
      state = false;
    }
  }

  static String _errorKey(OtpAuthError reason) => switch (reason) {
    OtpAuthError.invalidUri => 'otpQrInvalidUri',
    OtpAuthError.unsupportedType => 'otpQrUnsupportedType',
    OtpAuthError.missingSecret => 'otpQrNoSecret',
    OtpAuthError.invalidAlgorithm => 'otpQrInvalidParams',
    OtpAuthError.invalidDigits => 'otpQrInvalidParams',
    OtpAuthError.invalidPeriod => 'otpQrInvalidParams',
  };
}
