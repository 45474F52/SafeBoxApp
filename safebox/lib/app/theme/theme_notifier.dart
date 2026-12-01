import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/settings/app_settings.dart';

final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);

final class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => AppSettings.themeMode.cached;

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await AppSettings.themeMode.set(mode);
  }
}
