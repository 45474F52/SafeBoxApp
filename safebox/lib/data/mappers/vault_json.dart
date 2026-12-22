import 'dart:convert';
import 'dart:isolate';

import 'package:safebox/core/error/vault_exception.dart';
import 'package:safebox/core/logging/perf_probe.dart';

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

  /// Пакетный decode per-entry JSON: один изолят на пачку,
  /// через границу идут строки, не List<Map>.
  static Future<List<Map<String, dynamic>>> decodeMapsBatchAsync(
    List<String> raws,
    String label,
  ) async {
    if (raws.isEmpty) return [];
    final probe = PerfProbe.start('json.decodeBatch <$label>');
    final total = raws.fold<int>(0, (a, s) => a + s.length);
    final List<Map<String, dynamic>> maps;
    if (total < _isolateRawChars) {
      maps = _decodeMapsBatch(raws, label);
    } else {
      maps = await Isolate.run(() => _decodeMapsBatch(raws, label));
    }
    probe?.stop({'items': raws.length, 'chars': total});
    return maps;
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

  /// Экспорт единым JSON-массивом из кэшированных per-entry строк.
  static String joinArray(List<String> jsons) => '[${jsons.join(',')}]';

  static List<Map<String, dynamic>> _decodeMaps(String raw, String label) {
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => e as Map<String, dynamic>).toList();
    } catch (_) {
      throw VaultException('$label: corrupt data');
    }
  }

  static List<Map<String, dynamic>> _decodeMapsBatch(
    List<String> raws,
    String label,
  ) {
    try {
      return [for (final raw in raws) jsonDecode(raw) as Map<String, dynamic>];
    } catch (_) {
      throw VaultException('$label: corrupt data');
    }
  }
}
