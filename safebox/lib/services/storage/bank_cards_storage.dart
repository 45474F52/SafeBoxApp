import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/models/database/bank_card.dart';
import 'package:safebox/services/helpers/app_files_helper.dart';
import 'package:safebox/services/security/encryptor.dart';
import 'package:safebox/services/storage/storage_base.dart';

final class BankCardsStorage extends StorageBase<BankCard> {
  static const _fileName = 'sbbcf.enc';

  BankCardsStorage._(super.encryptor, super.file);

  static Future<BankCardsStorage> create(encrypt.Key key) async {
    final encryptor = Encryptor(key);
    final file = await AppFilesHelper.initializeFile(_fileName);
    final storage = BankCardsStorage._(encryptor, file);
    await storage.cleanExpired();
    return storage;
  }

  @override
  BankCard parseJson(json) => BankCard.fromJson(json);
}
