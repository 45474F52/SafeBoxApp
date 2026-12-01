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