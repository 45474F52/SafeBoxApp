import 'dart:convert';
import 'dart:isolate';

import 'package:safebox/core/error/vault_exception.dart';

abstract final class VaultJson {
  static const isolateItemCount = 500;

  static const _isolateRawChars = 256 * 1024;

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

  static Future<List<T>> decodeListAsync<T>(
    String raw,
    String label,
    T Function(Map<String, dynamic> json) map,
  ) async {
    final List<Map<String, dynamic>> maps;
    if (raw.length < _isolateRawChars) {
      maps = _decodeMaps(raw, label);
    } else {
      maps = await Isolate.run(() => _decodeMaps(raw, label));
    }
    try {
      return maps.map(map).toList();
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

  static Future<String> encodeAsync(
    List<Map<String, dynamic>> maps,
    String label,
  ) {
    if (maps.length <= isolateItemCount) {
      return Future.value(encode(maps, label));
    }
    return Isolate.run(() => encode(maps, label));
  }

  static List<Map<String, dynamic>> _decodeMaps(String raw, String label) {
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => e as Map<String, dynamic>).toList();
    } catch (_) {
      throw VaultException('$label: corrupt data');
    }
  }
}
