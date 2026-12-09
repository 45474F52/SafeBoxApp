import 'package:safebox/core/utils/sensitive.dart';

/// Результат генератора для формы пароля.
final class GeneratorResult {
  const GeneratorResult({required this.value, this.passphraseEntropyBits});

  final Sensitive<String> value;

  /// null → обычный пароль (score обычным checker'ом);
  /// non-null → фраза (score по энтропии BIP39-словаря).
  final double? passphraseEntropyBits;

  @override
  String toString() =>
      'GeneratorResult(value: $value, '
      'passphraseEntropyBits: $passphraseEntropyBits)';
}
