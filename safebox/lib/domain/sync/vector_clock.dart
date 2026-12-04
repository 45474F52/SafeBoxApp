/// Причинность версий. Ключ — fingerprint устройства (identity из PairingService).
/// Неизвестный узел трактуется как 0 → «версия из будущего» принимается.
enum VectorClockOrder { equal, before, after, concurrent }

abstract final class VectorClock {
  static const empty = <String, int>{};
  static const _maxCounter = 0x7fffffff;
  static const _maxNodes = 64;

  static int at(Map<String, int> clock, String node) => clock[node] ?? 0;

  /// Чистка входных данных: пустые ключи, отрицательные и гигантские счётчики.
  static Map<String, int> sanitize(Map<String, int>? raw) {
    if (raw == null || raw.isEmpty) return empty;
    final result = <String, int>{};
    for (final entry in raw.entries) {
      if (result.length >= _maxNodes) break;
      if (entry.key.isEmpty || entry.key.length > 128) continue;
      if (entry.value <= 0) continue;
      result[entry.key] = entry.value > _maxCounter ? _maxCounter : entry.value;
    }
    return Map.unmodifiable(result);
  }

  static Map<String, int> merged(Map<String, int> a, Map<String, int> b) {
    final result = <String, int>{...a};
    b.forEach((node, value) {
      final current = result[node] ?? 0;
      if (value > current) result[node] = value;
    });
    return Map.unmodifiable(sanitize(result));
  }

  static Map<String, int> incremented(Map<String, int> clock, String node) =>
      Map.unmodifiable(sanitize({...clock, node: at(clock, node) + 1}));

  static VectorClockOrder compare(Map<String, int> a, Map<String, int> b) {
    var aGreater = false;
    var bGreater = false;
    for (final node in {...a.keys, ...b.keys}) {
      final x = at(a, node);
      final y = at(b, node);
      if (x > y) aGreater = true;
      if (y > x) bGreater = true;
    }
    if (!aGreater && !bGreater) return VectorClockOrder.equal;
    if (aGreater && !bGreater) return VectorClockOrder.after;
    if (!aGreater && bGreater) return VectorClockOrder.before;
    return VectorClockOrder.concurrent;
  }
}
