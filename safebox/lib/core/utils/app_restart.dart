import 'dart:io';

import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/utils/platform_extensions.dart';

/// Перезапуск desktop-приложения: старт нового процесса + выход текущего.
/// Старый процесс освобождает instance-lock при exit(0); новый успевает
/// подняться позже (инициализация Dart VM дольше, чем выход).
/// На mobile — no-op (там защита применяется мгновенно).
Future<void> restartApp() async {
  if (!PlatformExtensions.isDesktop) return;
  try {
    await Process.start(
      Platform.resolvedExecutable,
      const [],
      mode: ProcessStartMode.detached,
    );
  } catch (e) {
    AppLogger.error('App restart failed (${e.runtimeType})');
    return;
  }
  exit(0);
}
