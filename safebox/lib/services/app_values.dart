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

abstract final class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

abstract final class AppBorderRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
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
