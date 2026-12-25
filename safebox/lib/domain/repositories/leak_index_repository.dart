import 'package:safebox/domain/entities/password_leak_info.dart';

abstract interface class LeakIndexRepository {
  Future<Map<String, PasswordLeakInfo>> getAll();

  /// Merge по id записи пароля.
  Future<void> putAll(Map<String, PasswordLeakInfo> entries);

  Future<void> removeMany(Iterable<String> ids);

  Future<void> clear();
}
