import 'package:safebox/core/error/vault_exception.dart';

/// Хелперы DTO: enum по имени с fallback, UTC-даты.
abstract final class DtoUtils {
  static T enumOr<T extends Enum>(List<T> values, String? name, T fallback) {
    if (name == null) return fallback;
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  static DateTime requiredDate(String? iso) {
    if (iso == null) throw const VaultException('missing timestamp');
    return date(iso);
  }

  static DateTime date(String iso) {
    try {
      return DateTime.parse(iso).toUtc();
    } on FormatException {
      throw const VaultException('corrupt timestamp');
    }
  }

  static DateTime? dateOrNull(String? iso) => iso == null ? null : date(iso);

  static String encodeDate(DateTime value) => value.toUtc().toIso8601String();

  static String? encodeDateOrNull(DateTime? value) =>
      value?.toUtc().toIso8601String();
}
