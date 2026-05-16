import 'package:flutter/material.dart';

enum ScreenSize {
  mobile(0.0),
  tablet(480),
  desktop(840);

  final double minWidth;
  const ScreenSize(this.minWidth);

  static ScreenSize fromWidth(double width) {
    if (width >= desktop.minWidth) return desktop;
    if (width >= tablet.minWidth) return tablet;
    return mobile;
  }
}

abstract final class AppGlobals {
  static String version = '';
}

@Deprecated('Unuseless')
abstract final class AppConstants {
  static const wideScreenMinWidth = 735.0;
}

@Deprecated('Unuseless')
abstract final class AppTextSizes {
  static const headlineLarge = 32.0;
  static const headlineMedium = 28.0;
  static const headlineSmall = 24.0;

  static const titleLarge = 22.0;
  static const titleMedium = 18.0;
  static const titleSmall = 16.0;

  static const bodyLarge = 16.0;
  static const bodyMedium = 14.0;
  static const bodySmall = 12.0;

  static const caption = 11.0;
  static const overline = 10.0;
}

@Deprecated('Unuseless')
abstract final class AppColors {
  static const lightPrimary = Color(0xFF2196F3);
  static const lightBackground = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFF5F5F5);
  static const lightOnPrimary = Color(0xFFFFFFFF);
  static const lightText = Color(0xFF333333);

  static const darkPrimary = Color(0xFFBB86FC);
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF1E1E1E);
  static const darkOnPrimary = Color(0xFF121212);
  static const darkText = Color(0xFFFFFFFF);

  static final lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: lightPrimary,
      onPrimary: lightOnPrimary,
      surface: lightSurface,
      background: null,
      onSurface: lightText,
    ),
    scaffoldBackgroundColor: lightBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: lightSurface,
      foregroundColor: lightText,
    ),
    textTheme: TextTheme(
      bodyMedium: TextStyle(color: lightText),
    ),
  );

  static final darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkText,
  ),
  scaffoldBackgroundColor: AppColors.darkBackground,
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.darkSurface,
    foregroundColor: AppColors.darkText,
  ),
  textTheme: TextTheme(
    bodyMedium: TextStyle(color: AppColors.darkText),
  ),
);
}