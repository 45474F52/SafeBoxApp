abstract final class Breakpoints {
  static const double mobile = 600;
  static const double rail = 840;
  static const double wide = 1024;

  static bool isMobile(double width) => width < mobile;
  static bool isMedium(double width) => width >= mobile && width < wide;
  static bool isWide(double width) => width >= wide;
  static bool isRailExtended(double width) => width >= rail;
  static bool isTabletOrWider(double width) => width >= mobile;
}
