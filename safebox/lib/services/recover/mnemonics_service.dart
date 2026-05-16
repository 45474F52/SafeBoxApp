import 'dart:typed_data';

import 'package:bip39/bip39.dart' as bip39;
import 'package:convert/convert.dart';

abstract final class MnemonicsService {
  /// 128 = 12 слов
  static String generateMnemonic({int strength = 128}) {
    return bip39.generateMnemonic(strength: strength);
  }

  static bool validateMnemonic(String mnemonic) {
    return bip39.validateMnemonic(mnemonic);
  }

  static Uint8List getSeedFromMnemonic(String mnemonic, {String passphrase = ''}) {
    return bip39.mnemonicToSeed(mnemonic, passphrase: passphrase);
  }

  static String getSeedHexFromMnemonic(String mnemonic, {String passphrase = ''}) {
    return hex.encode(getSeedFromMnemonic(mnemonic, passphrase: passphrase));
  }
}