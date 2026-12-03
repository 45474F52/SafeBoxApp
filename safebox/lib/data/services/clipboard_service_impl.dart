import 'dart:async';
import 'package:flutter/services.dart';
import 'package:safebox/core/services/clipboard_service.dart';

final class ClipboardServiceImpl implements ClipboardService {
  Timer? _autoClearTimer;

  @override
  Future<void> copy(String text, {Duration? autoClear}) async {
    await Clipboard.setData(ClipboardData(text: text));
    _autoClearTimer?.cancel();
    _autoClearTimer = null;
    if (autoClear != null && autoClear > Duration.zero) {
      _autoClearTimer = Timer(autoClear, () {
        unawaited(clear());
      });
    }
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
    // TODO: Нет надёжного способа очистить буфер — кладём пустую строку.
    // await Clipboard.setData(const ClipboardData(text: ''));
  }
}
