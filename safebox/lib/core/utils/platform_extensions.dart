import 'dart:io';

import 'package:flutter/foundation.dart';

abstract final class PlatformExtensions {
  static bool get isDesktop =>
      Platform.isWindows || Platform.isLinux || Platform.isMacOS;
  static bool get isMobile => Platform.isAndroid || Platform.isIOS;
  static bool get isWeb => kIsWeb || kIsWasm;
}
