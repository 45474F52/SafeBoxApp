import 'dart:async';

import 'package:flutter/services.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';

/// data → domain разрешён: таймаут берём из настроек, вызывающим фичам
/// не нужно знать про clipboardClearSeconds.
final class ClipboardServiceImpl implements ClipboardService {
  ClipboardServiceImpl({required SettingsRepository settings})
    : _settings = settings;

  final SettingsRepository _settings;
  Timer? _autoClearTimer;

  @override
  Future<void> copy(String text, {Duration? autoClear}) async {
    await Clipboard.setData(ClipboardData(text: text));
    _autoClearTimer?.cancel();
    _autoClearTimer = null;

    final timeout = autoClear ?? await _timeoutFromSettings();
    if (timeout == null || timeout <= Duration.zero) return;
    _autoClearTimer = Timer(timeout, () => unawaited(clear()));
  }

  @override
  Future<String?> read() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text;
  }

  @override
  Future<void> clear() async {
    _autoClearTimer?.cancel();
    _autoClearTimer = null;
    try {
      // TODO:
      // Надёжного «удалить» нет
      // await Clipboard.setData(const ClipboardData(text: ''));
    } catch (e) {
      AppLogger.warning('Clipboard clear failed (${e.runtimeType})');
    }
  }

  Future<Duration?> _timeoutFromSettings() async {
    try {
      final seconds = (await _settings.get()).clipboardClearSeconds;
      return seconds <= 0 ? null : Duration(seconds: seconds);
    } catch (e) {
      AppLogger.error('Clipboard timeout read failed (${e.runtimeType})');
      return const Duration(seconds: 30);
    }
  }
}
