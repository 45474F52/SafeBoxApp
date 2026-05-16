import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:safebox/services/helpers/app_files_helper.dart';
import 'package:safebox/services/helpers/path_helper.dart';
import 'package:safebox/services/log/app_logger.dart';
import 'package:safebox/services/recover/digital_legacy_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safebox/services/app_settings.dart';
import 'package:safebox/services/security/secure_key_manager.dart';
import 'package:safebox/services/sync/device_persistence.dart';

abstract final class ResetService {
  static bool _isDataReset = false;
  
  static Future<void> resetAllData() async {
    _isDataReset = true;
    
    await Future.wait([
      SecureKeyManager.deleteEncryptedKey(),
      SecureKeyManager.deleteValidationSignature(),
      SecureKeyManager.deleteMnemonicBackup(),
      SecureKeyManager.removeBiometrics(),

      AppSettings.clear(),
      DevicePersistence.clear(),

      DigitalLegacyService.disableEmergencyAccess(),

      SharedPreferences.getInstance().then((prefs) => prefs.clear()),
    ]);
    
    await _clearRepositories();
  }
  
  static bool wasDataReset() {
    return _isDataReset;
  }
  
  static void clearResetFlag() {
    _isDataReset = false;
  }
  
  static Future<void> _clearRepositories() async {
    try {
      final pHistoryDir = await AppFilesHelper.getVersionhistoryDir('Passwords');
      final cHistoryDir = await AppFilesHelper.getVersionhistoryDir('Cards');

      final appDir = await getApplicationDocumentsDirectory();
      final passwordsFile = File(PathHelper.combine(appDir.path, 'sbpf.enc'));
      final cardsFile = File(PathHelper.combine(appDir.path, 'sbbcf.enc'));
      
      if (await pHistoryDir.exists()) await pHistoryDir.delete(recursive: true);
      if (await cHistoryDir.exists()) await cHistoryDir.delete(recursive: true);

      if (await passwordsFile.exists()) await passwordsFile.delete();
      if (await cardsFile.exists()) await cardsFile.delete();
    } catch (e) {
      AppLogger.error('Error while clear repositories: $e');
    }
  }
}