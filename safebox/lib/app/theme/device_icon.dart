import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/device_icon.dart';

extension DeviceIconX on DeviceIcon {
  /// Иконка ЛОКАЛЬНОГО устройства: auto → текущая платформа.
  IconData get icon => switch (this) {
    DeviceIcon.auto =>
      PlatformExtensions.isMobile ? Icons.smartphone : Icons.desktop_windows,
    DeviceIcon.phone => Icons.smartphone,
    DeviceIcon.tablet => Icons.tablet,
    DeviceIcon.laptop => Icons.laptop,
    DeviceIcon.desktop => Icons.desktop_windows,
    DeviceIcon.server => Icons.dns_outlined,
    DeviceIcon.watch => Icons.watch_outlined,
    DeviceIcon.other => Icons.devices_other,
  };

  /// Иконка ПИРА: auto = платформа отправителя неизвестна → нейтральная.
  IconData get peerIcon => this == DeviceIcon.auto ? Icons.devices_other : icon;

  /// Конкретное значение для протокола: auto резолвится на отправителе.
  DeviceIcon get resolved => switch (this) {
    DeviceIcon.auto =>
      PlatformExtensions.isMobile ? DeviceIcon.phone : DeviceIcon.desktop,
    _ => this,
  };

  String label(AppLocalizations l10n) => switch (this) {
    DeviceIcon.auto => l10n.deviceIconAuto,
    DeviceIcon.phone => l10n.deviceIconPhone,
    DeviceIcon.tablet => l10n.deviceIconTablet,
    DeviceIcon.laptop => l10n.deviceIconLaptop,
    DeviceIcon.desktop => l10n.deviceIconDesktop,
    DeviceIcon.server => l10n.deviceIconServer,
    DeviceIcon.watch => l10n.deviceIconWatch,
    DeviceIcon.other => l10n.deviceIconOther,
  };
}
