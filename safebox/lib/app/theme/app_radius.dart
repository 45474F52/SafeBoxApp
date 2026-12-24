// ignore_for_file: constant_identifier_names

import 'package:material_ui/material_ui.dart';

abstract final class AppRadius {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;

  static const BorderRadius all_xs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius all_sm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius all_md = BorderRadius.all(Radius.circular(md));
  static const BorderRadius all_lg = BorderRadius.all(Radius.circular(lg));
}
