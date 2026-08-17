import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/core/crypto/vault_generation.dart';
import 'package:safebox/domain/vault/entities/bank_card.dart';
import 'package:safebox/core/utils/app_files_helper.dart';
import 'package:safebox/core/crypto/encryptor.dart';
import 'package:safebox/data/storage/storage_base.dart';

final class BankCardsStorage extends StorageBase<BankCard> {
  static const _fileName = 'sbbcf.enc';

  BankCardsStorage._(super.encryptor, super.file);

  static Future<BankCardsStorage> create(encrypt.Key key) async {
    final file = await AppFilesHelper.initializeFile(_fileName);
    
    final encryptor = Encryptor(
      key,
      purpose: 'vault-cards',
      generationId: await VaultGeneration.id(),
    );

    final storage = BankCardsStorage._(encryptor, file);
    await storage.cleanExpired();
    return storage;
  }

  @override
  BankCard parseJson(json) => BankCard.fromJson(json);
}
