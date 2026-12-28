import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/otp/otp_auth_uri.dart';
import 'package:safebox/domain/otp/otp_uri_parser.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';

typedef OtpScanParse = ({OtpAuthParams? params, String? errorKey});

/// keepAlive: вызывается из экранов сканирования и диспетчера ссылок.
final otpScanControllerProvider = NotifierProvider<OtpScanController, bool>(
  OtpScanController.new,
);

final class OtpScanController extends Notifier<bool> {
  @override
  bool build() => false;

  /// Разбор + нормализация/валидация Base32. Ошибка — ключ ARB.
  OtpScanParse parse(String raw) {
    final result = OtpUriParser.parse(raw);
    if (result.data == null) {
      final errorKey = switch (result.error!) {
        OtpUriParseError.invalidUri => 'otpQrInvalidUri',
        OtpUriParseError.unsupportedType => 'otpQrUnsupportedType',
        OtpUriParseError.missingSecret => 'otpQrNoSecret',
        OtpUriParseError.invalidAlgorithm => 'otpQrInvalidParams',
        OtpUriParseError.invalidDigits => 'otpQrInvalidParams',
        OtpUriParseError.invalidPeriod => 'otpQrInvalidParams',
        OtpUriParseError.invalidSecret => 'otpQrInvalidSecret',
        OtpUriParseError.missingCounter => 'otpQrInvalidParams',
        OtpUriParseError.invalidCounter => 'otpQrInvalidParams',
      };
      return (params: null, errorKey: errorKey);
    }
    final data = result.data!;
    final secret = OtpSecret.normalize(data.secret.value);
    if (!OtpSecret.isValid(secret)) {
      return (params: null, errorKey: 'otpQrInvalidSecret');
    }
    return (
      params: OtpAuthParams(
        secret: Sensitive(secret),
        issuer: data.issuer,
        account: data.account,
        algorithm: data.algorithm,
        digits: data.digits,
        periodSeconds: data.periodSeconds,
        type: data.type,
        counter: data.counter,
      ),
      errorKey: null,
    );
  }

  /// Создание записи из подтверждённого QR/ссылки. null = успех.
  Future<String?> save(OtpAuthParams params) async {
    if (state) return null;
    state = true;
    final busy = ref.read(vaultBusyProvider.notifier)..begin();
    try {
      final account = OtpAccount.create(
        secret: params.secret,
        issuer: params.issuer,
        account: params.account,
        type: params.type,
        algorithm: params.algorithm,
        digits: params.digits,
        periodSeconds: params.periodSeconds,
        counter: params.counter,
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
}
