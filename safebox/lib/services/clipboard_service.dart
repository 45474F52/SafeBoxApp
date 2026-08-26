import 'dart:async';

import 'package:flutter/services.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClipboardService {
  static const String _keyText = 'sb_cb_text';
  static const String _keyDelay = 'sb_cb_delay';
  static const String _keyTime = 'sb_cb_time';

  static final ClipboardService _instance = ClipboardService._();
  static ClipboardService get instance => _instance;
  ClipboardService._() {
    AppSettings.autoclearClipboard.addListener(_updateIsEnabled);
    AppSettings.clearDelay.addListener(_onSettingsChanged);
    _updateIsEnabled();
  }

  Timer? _timer;
  bool _isEnabled = false;

  Future<void> copy(String text) async {
    final delayInSeconds = AppSettings.clearDelay.cached;

    _timer?.cancel();
    await Clipboard.setData(ClipboardData(text: text));

    if (delayInSeconds > 0) {
      await _saveState(text, delayInSeconds);
      _startTimer(delayInSeconds);
    } else {
      _clearSavedState();
    }
  }

  Future<void> checkOnResume() async {
    final prefs = await SharedPreferences.getInstance();
    final time = prefs.getInt(_keyTime);
    final delay = prefs.getInt(_keyDelay);

    if (time != null && delay != null && delay > 0 && _isEnabled) {
      final elapsed = DateTime.now().millisecondsSinceEpoch - time;

      if (elapsed >= delay * 1000) {
        await _clear();
      }
    }
  }

  Future<void> dispose() async {
    _timer?.cancel();
    await _clear();
    AppSettings.autoclearClipboard.removeListener(_updateIsEnabled);
    AppSettings.clearDelay.removeListener(_onSettingsChanged);
  }

  Future<void> _saveState(String text, int delay) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyText, text);
    await prefs.setInt(_keyDelay, delay);
    await prefs.setInt(_keyTime, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _clearSavedState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyText);
    await prefs.remove(_keyDelay);
    await prefs.remove(_keyTime);
  }

  void _startTimer(int delay) {
    _timer?.cancel();
    _timer = Timer(Duration(seconds: delay), () async => await _clear());
  }

  Future<void> _clear() async {
    await Clipboard.setData(const ClipboardData(text: ''));

    _timer?.cancel();
    _timer = null;
    
    await _clearSavedState();
  }

  void _updateIsEnabled() => _isEnabled = AppSettings.autoclearClipboard.cached;
  void _onSettingsChanged() => unawaited(_handleSettingsChanged());

  Future<void> _handleSettingsChanged() async {
    final prefs = await SharedPreferences.getInstance();
    final time = prefs.getInt(_keyTime);
    final text = prefs.getString(_keyText);
    final delay = AppSettings.clearDelay.cached;
    final isEnabled = AppSettings.autoclearClipboard.cached;

    if (!isEnabled || delay == 0) {
      _timer?.cancel();
      _timer = null;
      return;
    }

    if (time == null || text == null) {
      _timer?.cancel();
      _timer = null;
      return;
    }

    final elapsed = DateTime.now().millisecondsSinceEpoch - time;
    final remaining = (delay * 1000) - elapsed;

    if (remaining <= 0) {
      await _clear();
    } else {
      _timer?.cancel();
      _startTimer(remaining ~/ 1000);
    }
  }
}