// ignore_for_file: constant_identifier_names

import 'package:material_ui/material_ui.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;

  static const EdgeInsets all_xs = EdgeInsets.all(xs);
  static const EdgeInsets all_sm = EdgeInsets.all(sm);
  static const EdgeInsets all_md = EdgeInsets.all(md);
  static const EdgeInsets all_lg = EdgeInsets.all(lg);
  static const EdgeInsets all_xl = EdgeInsets.all(xl);

  static const EdgeInsets sym_h_lg = EdgeInsets.symmetric(horizontal: lg);
  static const EdgeInsets sym_v_sm = EdgeInsets.symmetric(vertical: sm);
  static const EdgeInsets sym_h_xl = EdgeInsets.symmetric(horizontal: xl);
}
