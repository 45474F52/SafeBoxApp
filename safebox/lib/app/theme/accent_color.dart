import 'package:flutter/material.dart';

enum AppAccentColor {
  purple('app.colors.purple', Color(0xFF6750A4)),
  blue('app.colors.blue', Color(0xFF1976D2)),
  green('app.colors.green', Color(0xFF388E3C)),
  red('app.colors.red', Color(0xFFD32F2F)),
  orange('app.colors.orange', Color(0xFFF57C00)),
  teal('app.colors.teal', Color(0xFF00796B));

  final String localizationKey;
  final Color color;

  const AppAccentColor(this.localizationKey, this.color);

  static AppAccentColor fromId(String id) {
    return AppAccentColor.values.firstWhere(
      (e) => e.name == id,
      orElse: () => AppAccentColor.purple,
    );
  }
}