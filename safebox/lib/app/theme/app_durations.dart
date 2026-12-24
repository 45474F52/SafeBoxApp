import 'package:material_ui/material_ui.dart';

abstract final class AppDurations {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration shimmer = Duration(milliseconds: 1200);
  static const Curve curve = Curves.easeOutCubic;
}
