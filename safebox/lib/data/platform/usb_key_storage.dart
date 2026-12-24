import 'package:safebox/domain/entities/usb_key_info.dart';

/// IO-слой USB-ключа. Desktop — файловая система, Android — SAF.
abstract class UsbKeyStorage {
  /// Доступные накопители (desktop: съёмные; Android: granted+mounted).
  Future<List<UsbDrive>> findDrives();

  /// Содержимое safebox_usb_key.json; null — файла нет.
  Future<String?> read(String drivePath);

  /// Создаёт/перезаписывает файл.
  Future<void> write(String drivePath, String content);

  /// Удаляет файл; true — если он существовал.
  Future<bool> delete(String drivePath);

  /// Android: одноразовый SAF-grant флешки (системный пикер).
  /// Desktop: null (используется выбор папки в UI).
  Future<UsbDrive?> grantDrive();
}
