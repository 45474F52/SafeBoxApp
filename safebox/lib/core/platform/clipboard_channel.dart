import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';

const MethodChannel _channel = MethodChannel('safebox/clipboard');

final class ClipboardServiceImpl implements ClipboardService {
  const ClipboardServiceImpl();

  @override
  Future<void> copySensitive(Sensitive<String> text, {Duration? ttl}) async {
    if (text.value.isEmpty) return;
    // Считаем SHA-256 на Dart-стороне — нативу не нужно тянуть bcrypt/libcrypto.
    final hash = sha256.convert(text.value.codeUnits).toString();
    try {
      await _channel.invokeMethod<void>('copySensitive', {
        'text': text.value,
        'hash': hash,
        'ttlMs': ttl?.inMilliseconds,
      });
    } catch (e) {
      // Логируем только тип: содержимое/хэш — секреты.
      AppLogger.error('Clipboard copy failed (${e.runtimeType})');
    }
  }

  @override
  Future<void> applyConfig({
    required bool enabled,
    required Duration ttl,
    required ClipboardClearMode mode,
  }) async {
    // Desktop: нативная часть всегда жива, настройки применяем сразу.
    // Android: FGS уже запущен (BackgroundServiceManager), просто шлём конфиг.
    try {
      await _channel.invokeMethod<void>('applyConfig', {
        'enabled': enabled,
        'ttlMs': ttl.inMilliseconds,
        'mode': mode.name,
      });
    } catch (e) {
      AppLogger.warning('Clipboard config apply failed (${e.runtimeType})');
    }
  }

  @override
  Future<void> cancelPendingClear() async {
    try {
      await _channel.invokeMethod<void>('cancelPendingClear');
    } catch (_) {
      // Best-effort: если канал недоступен — и отменять нечего.
    }
  }
}
