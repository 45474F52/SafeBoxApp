import 'package:flutter/foundation.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/app/theme/accent_color.dart';

class AccentColorProvider extends ChangeNotifier {
  AppAccentColor _accentColor;

  AccentColorProvider() : _accentColor = _loadFromSettings() {
    AppSettings.accentColor.addListener(_onSettingsChanged);
  }

  static AppAccentColor _loadFromSettings() {
    final savedId = AppSettings.accentColor.cached;
    return AppAccentColor.fromId(savedId);
  }

  AppAccentColor get accentColor => _accentColor;

  set accentColor(AppAccentColor value) {
    if (_accentColor == value) return;

    _accentColor = value;
    AppSettings.accentColor.set(value.name);
    notifyListeners();
  }

  void _onSettingsChanged() {
    final newColor = _loadFromSettings();

    if (_accentColor != newColor) {
      _accentColor = newColor;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    AppSettings.accentColor.removeListener(_onSettingsChanged);
    super.dispose();
  }
}