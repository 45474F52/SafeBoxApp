import 'package:safebox/core/error/otp_auth_exception.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';

/// Разобранные параметры otpauth://totp|hotp/... Не entity: не персистится,
/// живёт только в потоке сканирования/ссылок. Base32-валидация — в OTP-фиче
/// (единственный источник истины — OtpSecret).
final class OtpAuthParams {
  const OtpAuthParams({
    required this.secret,
    required this.issuer,
    required this.account,
    required this.algorithm,
    required this.digits,
    required this.periodSeconds,
    this.type = OtpType.totp,
    this.counter = 0,
  });

  final Sensitive<String> secret;
  final String issuer;
  final String account;
  final OtpAlgorithm algorithm;
  final int digits;
  final int periodSeconds;
  final OtpType type;
  final int counter;

  @override
  String toString() =>
      'OtpAuthParams(issuer: $issuer, type: $type, digits: $digits, '
      'period: $periodSeconds)';
}

abstract final class OtpauthUri {
  static const _maxPeriodSeconds = 3600;

  static OtpAuthParams parse(String raw) {
    try {
      final uri = Uri.tryParse(raw.trim());
      if (uri == null || uri.scheme.toLowerCase() != 'otpauth') {
        throw const OtpAuthException(OtpAuthError.invalidUri);
      }
      final host = uri.host.toLowerCase();
      if (host != 'totp' && host != 'hotp') {
        throw const OtpAuthException(OtpAuthError.unsupportedType);
      }
      final type = host == 'hotp' ? OtpType.hotp : OtpType.totp;
      final query = uri.queryParameters;
      final secret = (query['secret'] ?? '').trim();
      if (secret.isEmpty) {
        throw const OtpAuthException(OtpAuthError.missingSecret);
      }
      // HOTP: counter обязателен (RFC 4226). Отдельного кода ошибки в
      // OtpAuthError нет — битый/отсутствующий counter = invalidUri.
      var counter = 0;
      if (type == OtpType.hotp) {
        final parsed = int.tryParse((query['counter'] ?? '').trim());
        if (parsed == null || parsed < 0) {
          throw const OtpAuthException(OtpAuthError.invalidUri);
        }
        counter = parsed;
      }
      // pathSegments уже percent-decoded. Label = "Issuer:account" | "account".
      final label = uri.pathSegments.isEmpty ? '' : uri.pathSegments.join('/');
      final separator = label.indexOf(':');
      final labelIssuer = separator < 0
          ? ''
          : label.substring(0, separator).trim();
      final labelAccount = separator < 0
          ? label.trim()
          : label.substring(separator + 1).trim();
      final issuerParam = (query['issuer'] ?? '').trim();
      return OtpAuthParams(
        secret: Sensitive(secret),
        issuer: issuerParam.isNotEmpty ? issuerParam : labelIssuer,
        account: labelAccount,
        algorithm: _algorithm(query['algorithm']),
        digits: _digits(query['digits']),
        periodSeconds: _period(query['period']),
        type: type,
        counter: counter,
      );
    } on OtpAuthException {
      rethrow;
    } catch (_) {
      // FormatException от Uri/percent-decoding. Содержимое не логируем.
      throw const OtpAuthException(OtpAuthError.invalidUri);
    }
  }

  static OtpAlgorithm _algorithm(String? raw) {
    final value = (raw ?? '').trim().toUpperCase();
    return switch (value) {
      '' || 'SHA1' => OtpAlgorithm.sha1,
      'SHA256' => OtpAlgorithm.sha256,
      'SHA512' => OtpAlgorithm.sha512,
      _ => throw const OtpAuthException(OtpAuthError.invalidAlgorithm),
    };
  }

  static int _digits(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 6;
    final value = int.tryParse(raw.trim());
    // Ограничение модели OtpAccount: digits 6..8.
    if (value == null || value < 6 || value > 8) {
      throw const OtpAuthException(OtpAuthError.invalidDigits);
    }
    return value;
  }

  static int _period(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 30;
    final value = int.tryParse(raw.trim());
    if (value == null || value <= 0 || value > _maxPeriodSeconds) {
      throw const OtpAuthException(OtpAuthError.invalidPeriod);
    }
    return value;
  }
}
