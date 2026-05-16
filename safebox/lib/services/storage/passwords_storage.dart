import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:safebox/models/database/password_item.dart';
import 'package:safebox/services/helpers/app_files_helper.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/services/security/encryptor.dart';
import 'package:safebox/services/storage/storage_base.dart';

final class PasswordsStorage extends StorageBase<PasswordItem> {
  static const _fileName = 'sbpf.enc';

  PasswordsStorage._(super.encryptor, super.file);

  static Future<PasswordsStorage> create(encrypt.Key key) async {
    final file = await AppFilesHelper.initializeFile(_fileName);
    final encryptor = Encryptor(key);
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
