import 'package:otp/otp.dart';
import 'package:safebox/domain/entities/otp_account.dart';

/// Base32 (RFC 4648, алфавит A–Z2–7): нормализация и валидация.
abstract final class OtpSecret {
  static final _charset = RegExp(r'^[A-Z2-7]+$');
  static final _padding = RegExp(r'=+$');

  /// trim + upper + срез хвостового padding.
  /// Данные не теряются: регистр и '=' в Base32 информации не несут.
  static String normalize(String raw) =>
      raw.trim().toUpperCase().replaceAll(_padding, '');

  static bool isValid(String normalized) {
    if (normalized.isEmpty || !_charset.hasMatch(normalized)) return false;
    // RFC 4648: остаток длины по модулю 8 не может быть 1, 3 или 6.
    const allowedRemainders = {0, 2, 4, 5, 7};
    return allowedRemainders.contains(normalized.length % 8);
  }
}

/// Генерация TOTP/HOTP. Секрет и код не логируются никогда.
abstract final class OtpCodeGenerator {
  /// null — секрет невалиден (битый импорт). Исключения наружу не пускаем.
  /// Для HOTP использует сохранённый counter аккаунта.
  static String? generate(OtpAccount account, {int? nowMs}) {
    if (account.type == OtpType.hotp) return generateHotp(account);
    final secret = OtpSecret.normalize(account.secret.value);
    if (!OtpSecret.isValid(secret)) return null;
    try {
      return OTP.generateTOTPCodeString(
        secret,
        nowMs ?? DateTime.now().millisecondsSinceEpoch,
        algorithm: _algorithm(account.algorithm),
        interval: account.periodSeconds,
        length: account.digits,
        // Обязательно: base32-decode секрета без паддинга (Google Authenticator).
        // false => utf8-байты секрета + SHA256 => коды не совпадут ни с чем.
        isGoogle: true,
      );
    } catch (_) {
      return null;
    }
  }

  /// HOTP (RFC 4226) по счётчику. [counter] — override (превью следующего).
  static String? generateHotp(OtpAccount account, {int? counter}) {
    final secret = OtpSecret.normalize(account.secret.value);
    if (!OtpSecret.isValid(secret)) return null;
    final value = counter ?? account.counter;
    if (value < 0) return null;
    try {
      return OTP.generateHOTPCodeString(
        secret,
        value,
        algorithm: _algorithm(account.algorithm),
        length: account.digits,
        isGoogle: true,
      );
    } catch (_) {
      return null;
    }
  }

  /// Остаток текущего окна, 1..period. Считаем от epoch, не от монтирования.
  static int remainingSeconds(int periodSeconds, {int? nowMs}) {
    final ms = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return periodSeconds - ((ms ~/ 1000) % periodSeconds);
  }

  /// Номер окна TOTP. Смена step => код перегенерируется.
  static int step(int periodSeconds, {int? nowMs}) {
    final ms = nowMs ?? DateTime.now().millisecondsSinceEpoch;
    return ms ~/ (periodSeconds * 1000);
  }

  /// "123456" -> "123 456", "12345678" -> "1234 5678".
  static String format(String code) {
    if (code.length < 2) return code;
    final cut = code.length ~/ 2;
    return '${code.substring(0, cut)} ${code.substring(cut)}';
  }

  static Algorithm _algorithm(OtpAlgorithm a) => switch (a) {
    OtpAlgorithm.sha1 => Algorithm.SHA1,
    OtpAlgorithm.sha256 => Algorithm.SHA256,
    OtpAlgorithm.sha512 => Algorithm.SHA512,
  };
}
