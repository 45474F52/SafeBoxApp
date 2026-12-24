/// Метаданные USB-ключа (без секретов).
final class UsbKeyInfo {
  const UsbKeyInfo({
    required this.label,
    required this.createdAt,
    required this.version,
  });

  final String label;
  final DateTime createdAt;
  final int version;
}

/// Съёмный накопитель-кандидат.
final class UsbDrive {
  const UsbDrive({required this.path, required this.displayName});

  final String path;
  final String displayName;
}

/// Ключ, найденный на подключённой флешке.
final class UsbKeyLocation {
  const UsbKeyLocation({required this.drive, required this.info});

  final UsbDrive drive;
  final UsbKeyInfo info;

  String get drivePath => drive.path;
}
