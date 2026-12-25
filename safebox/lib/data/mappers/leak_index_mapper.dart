import 'package:safebox/domain/entities/password_leak_info.dart';

abstract final class LeakIndexMapper {
  static Map<String, dynamic> toJson(Map<String, PasswordLeakInfo> entries) => {
    for (final entry in entries.entries)
      entry.key: {
        'leaked': entry.value.leaked,
        'checkedAt': entry.value.checkedAt.toUtc().toIso8601String(),
        'pwnedCount': entry.value.pwnedCount,
      },
  };

  static Map<String, PasswordLeakInfo> fromJson(Map<String, dynamic> json) {
    final result = <String, PasswordLeakInfo>{};
    for (final entry in json.entries) {
      final value = entry.value;
      if (value is! Map<String, dynamic>) continue;
      final raw = value['checkedAt'];
      final checkedAt = raw is String ? DateTime.tryParse(raw) : null;
      if (checkedAt == null) continue;
      result[entry.key] = PasswordLeakInfo(
        leaked: value['leaked'] as bool? ?? false,
        checkedAt: checkedAt.toUtc(),
        pwnedCount: value['pwnedCount'] as int? ?? 0,
      );
    }
    return result;
  }
}
