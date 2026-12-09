// ignore: implementation_imports
import 'package:bip39/src/wordlists/english.dart' show WORDLIST;
import 'package:safebox/core/crypto/random_service.dart';
import 'package:safebox/core/utils/sensitive.dart';

/// Парольная фраза из BIP39-слов (english, 2048).
final class PassphraseGenerator {
  PassphraseGenerator(this._rng);

  final RandomService _rng;

  static const int minWords = 4;
  static const int maxWords = 8;

  /// 11 бит/слово (log2 2048): 4→44, 6→66, 8→88.
  /// Цифра: +log2(10) ≈ 3.32 бита. Детерминированный capitalize: +0.
  static double entropyBits({required int wordCount, bool addNumber = false}) =>
      wordCount * 11 + (addNumber ? 3.321928 : 0);

  Sensitive<String> generate({
    int wordCount = 4,
    String separator = '-',
    bool capitalize = false,
    bool addNumber = false,
  }) {
    assert(WORDLIST.length == 2048);
    final count = wordCount.clamp(minWords, maxWords);
    final words = List.generate(count, (_) {
      final word = WORDLIST[_rng.nextInt(WORDLIST.length)];
      return capitalize ? '${word[0].toUpperCase()}${word.substring(1)}' : word;
    });
    final phrase = words.join(separator);
    return Sensitive(addNumber ? '$phrase${_rng.nextInt(10)}' : phrase);
  }
}
