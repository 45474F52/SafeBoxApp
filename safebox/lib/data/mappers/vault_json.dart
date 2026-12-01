import 'dart:convert';

import 'package:safebox/core/error/vault_exception.dart';

/// JSON-кодек vault-файлов. Любая ошибка формата → VaultException.
/// Детали не логируем: FormatException может содержать plaintext.
abstract final class VaultJson {
  static List<T> decodeList<T>(
    String raw,
    String label,
    T Function(Map<String, dynamic> json) map,
  ) {
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => map(e as Map<String, dynamic>)).toList();
    } on VaultException {
      rethrow;
    } catch (_) {
      throw VaultException('$label: corrupt data');
    }
  }

  static T decodeObject<T>(
    String raw,
    String label,
    T Function(Map<String, dynamic> json) map,
  ) {
    try {
      return map(jsonDecode(raw) as Map<String, dynamic>);
    } on VaultException {
      rethrow;
    } catch (_) {
      throw VaultException('$label: corrupt data');
    }
  }

  static String encode(Object? value, String label) {
    try {
      return jsonEncode(value);
    } catch (_) {
      throw VaultException('$label: cannot encode data');
    }
  }
}
