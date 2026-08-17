import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/core/crypto/vault_generation.dart';
import 'package:safebox/domain/vault/entities/password_item.dart';
import 'package:safebox/core/utils/app_files_helper.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/core/crypto/encryptor.dart';
import 'package:safebox/data/storage/storage_base.dart';

final class PasswordsStorage extends StorageBase<PasswordItem> {
  static const _fileName = 'sbpf.enc';

  PasswordsStorage._(super.encryptor, super.file);

  static Future<PasswordsStorage> create(encrypt.Key key) async {
    final file = await AppFilesHelper.initializeFile(_fileName);

    final encryptor = Encryptor(
      key,
      purpose: 'vault-passwords',
      generationId: await VaultGeneration.id(),
    );
    
    final storage = PasswordsStorage._(encryptor, file);
    await storage.cleanExpired();
    return storage;
  }

  @override
  PasswordItem parseJson(json) => PasswordItem.fromJson(json);

  Future<bool> needUpdateAny() async {
    final items = await loadActive();
    return items.any((item) => PasswordSecurityChecker.isWeak(item.password));
  }
}
