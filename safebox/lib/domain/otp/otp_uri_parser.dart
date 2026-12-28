import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/otp_account.dart';

final class OtpUriData {
  const OtpUriData({
    required this.issuer,
    required this.account,
    required this.secret,
    required this.algorithm,
    required this.digits,
    required this.periodSeconds,
    this.type = OtpType.totp,
    this.counter = 0,
  });

  final String issuer;
  final String account;
  final Sensitive<String> secret;
  final OtpAlgorithm algorithm;
  final int digits;
  final int periodSeconds;
  final OtpType type;
  final int counter;

  @override
  String toString() => 'OtpUriData(issuer: $issuer, account: $account)';
}

enum OtpUriParseError {
  invalidUri,
  unsupportedType,
  missingSecret,
  invalidAlgorithm,
  invalidDigits,
  invalidPeriod,
  invalidSecret,
  missingCounter,
  invalidCounter,
}

abstract final class OtpUriParser {
  static const _maxPeriodSeconds = 3600;
  static final _base32Pattern = RegExp(r'^[A-Z2-7]+=*$');

  static ({OtpUriData? data, OtpUriParseError? error}) parse(String raw) {
    try {
      final uri = Uri.tryParse(raw.trim());
      if (uri == null || uri.scheme.toLowerCase() != 'otpauth') {
        return (data: null, error: OtpUriParseError.invalidUri);
      }
      final host = uri.host.toLowerCase();
      if (host != 'totp' && host != 'hotp') {
        return (data: null, error: OtpUriParseError.unsupportedType);
      }
      final type = host == 'hotp' ? OtpType.hotp : OtpType.totp;
      final query = uri.queryParameters;
      final secret = (query['secret'] ?? '').trim().toUpperCase();
      if (secret.isEmpty) {
        return (data: null, error: OtpUriParseError.missingSecret);
      }
      if (!_base32Pattern.hasMatch(secret)) {
        return (data: null, error: OtpUriParseError.invalidSecret);
      }
      var counter = 0;
      if (type == OtpType.hotp) {
        final rawCounter = (query['counter'] ?? '').trim();
        if (rawCounter.isEmpty) {
          return (data: null, error: OtpUriParseError.missingCounter);
        }
        final parsed = int.tryParse(rawCounter);
        if (parsed == null || parsed < 0) {
          return (data: null, error: OtpUriParseError.invalidCounter);
        }
        counter = parsed;
      }
      final label = uri.pathSegments.isEmpty ? '' : uri.pathSegments.join('/');
      final separator = label.indexOf(':');
      final labelIssuer = separator < 0
          ? ''
          : label.substring(0, separator).trim();
      final labelAccount = separator < 0
          ? label.trim()
          : label.substring(separator + 1).trim();
      final issuerParam = (query['issuer'] ?? '').trim();
      final algorithm = _algorithm(query['algorithm']);
      if (algorithm == null) {
        return (data: null, error: OtpUriParseError.invalidAlgorithm);
      }
      final digits = _digits(query['digits']);
      if (digits == null) {
        return (data: null, error: OtpUriParseError.invalidDigits);
      }
      final period = _period(query['period']);
      if (period == null) {
        return (data: null, error: OtpUriParseError.invalidPeriod);
      }
      return (
        data: OtpUriData(
          issuer: issuerParam.isNotEmpty ? issuerParam : labelIssuer,
          account: labelAccount,
          secret: Sensitive(secret),
          algorithm: algorithm,
          digits: digits,
          periodSeconds: period,
          type: type,
          counter: counter,
        ),
        error: null,
      );
    } catch (_) {
      return (data: null, error: OtpUriParseError.invalidUri);
    }
  }

  static OtpAlgorithm? _algorithm(String? raw) {
    final value = (raw ?? '').trim().toUpperCase();
    return switch (value) {
      '' || 'SHA1' => OtpAlgorithm.sha1,
      'SHA256' => OtpAlgorithm.sha256,
      'SHA512' => OtpAlgorithm.sha512,
      _ => null,
    };
  }

  static int? _digits(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 6;
    final value = int.tryParse(raw.trim());
    if (value == null || value < 6 || value > 8) return null;
    return value;
  }

  static int? _period(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 30;
    final value = int.tryParse(raw.trim());
    if (value == null || value <= 0 || value > _maxPeriodSeconds) return null;
    return value;
  }
}
