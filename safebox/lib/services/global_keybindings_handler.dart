// import 'package:flutter/material.dart';
// import 'package:safebox/shared/custom_controls/debug_log_overlay.dart';
// import 'package:safebox/main.dart' show navigatorKey;

// abstract final class GlobalKeybindingsHandler {
//   static int _tapCount = 0;
//   static DateTime? _lastTapTime;
//   static bool _isLogOverlayOpen = false;

//   static void handleGlobalTap() {
//     final now = DateTime.now();

//     if (_lastTapTime == null ||
//         now.difference(_lastTapTime!) > const Duration(milliseconds: 300)) {
//       _tapCount = 1;
//     } else {
//       _tapCount++;
//     }

//     _lastTapTime = now;

//     if (_tapCount == 3) {
//       _tapCount = 0;
//       showDebugOverlay();
//     }
//   }

//   static void showDebugOverlay() {
//     if (_isLogOverlayOpen) return;

//     _isLogOverlayOpen = true;

//     Navigator.of(navigatorKey.currentContext!)
//         .push(MaterialPageRoute(builder: (_) => const DebugLogOverlay()))
//         .then((_) {
//           _isLogOverlayOpen = false;
//         });
//   }
// }
