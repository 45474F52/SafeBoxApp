import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

/// Чистый Dart. Использует только RandomService (CSPRNG).
/// НЕ использует dart:math.Random.
final class PasswordGenerator {
  PasswordGenerator(this._rng);

  final RandomService _rng;

  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _digits = '0123456789';
  static const _symbols = '!@#\$%^&*()-_=+[]{};:,.<>?/|~';
  static const _similar = '0O1lI';
  static const _ambiguous = '{}[]()/\\\'"`~,;:.<>';

  /// Генерирует пароль по настройкам.
  /// Бросает [StateError], если не выбрано ни одного набора символов.
  String generate(GeneratorDefaults s) {
    final pools = <String>[];
    if (s.lowercase) pools.add(_lowercase);
    if (s.uppercase) pools.add(_uppercase);
    if (s.digits) pools.add(_digits);
    if (s.symbols) pools.add(_symbols);
    if (pools.isEmpty) {
      throw StateError('At least one character class must be selected');
    }

    final exclude = <String>{};
    if (s.excludeSimilar) exclude.addAll(_similar.split(''));
    if (s.excludeAmbiguous) exclude.addAll(_ambiguous.split(''));

    final filteredPools = pools
        .map((p) => p.split('').where((c) => !exclude.contains(c)).join())
        .where((p) => p.isNotEmpty)
        .toList(growable: false);

    if (filteredPools.isEmpty) {
      throw StateError('All characters excluded by filters');
    }

    final length = s.length.clamp(filteredPools.length, 128);

    // Гарантируем минимум 1 символ из каждого непустого пула.
    final result = <String>[];
    for (final p in filteredPools) {
      result.add(p[_rng.nextInt(p.length)]);
    }

    final allChars = filteredPools.join();
    while (result.length < length) {
      result.add(allChars[_rng.nextInt(allChars.length)]);
    }

    // Fisher–Yates shuffle через CSPRNG.
    for (var i = result.length - 1; i > 0; i--) {
      final j = _rng.nextInt(i + 1);
      final t = result[i];
      result[i] = result[j];
      result[j] = t;
    }

    return result.join();
  }
}
