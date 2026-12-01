// import 'dart:async';

// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:safebox/shared/custom_controls/login_dialog.dart';
// import 'package:safebox/main.dart' as main;
// import 'package:safebox/models/settings/lock_option.dart';
// import 'package:safebox/app/settings/app_settings.dart';
// import 'package:safebox/core/utils/platform_extensions.dart';
// import 'package:safebox/services/session_manager.dart';

// final class InactivityShell extends StatefulWidget {
//   final Widget child;

//   const InactivityShell({super.key, required this.child});

//   @override
//   State<StatefulWidget> createState() => _InactivityShellState();
// }

// final class _InactivityShellState extends State<InactivityShell>
//     with WidgetsBindingObserver {
//   Timer? _timer;
//   bool _isDialogShowing = false;
//   DateTime? _pausedTime;
//   final _gracePeriod = const Duration(seconds: 5);

//   late SessionManager _sessionManager;

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _sessionManager = context.read<SessionManager>()
//       ..sessionActive.addListener(_resetTimer);
//     AppSettings.autolockEnabled.addListener(_dropTimer);
//     AppSettings.autolockTime.addListener(_resetTimer);
//     _resetTimer();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final sessionActive = context.read<SessionManager>().sessionActive.value;
//     final autolockEnabled = AppSettings.autolockEnabled.cached;
//     final deactivateEnabled = AppSettings.deactivateSession.cached;

//     if (!sessionActive || !autolockEnabled) {
//       return;
//     }

//     bool pauseInit = PlatformExtensions.isMobile
//         ? (state == AppLifecycleState.paused)
//         : (state == AppLifecycleState.paused ||
//               state == AppLifecycleState.hidden);

//     if (pauseInit) {
//       _pausedTime = DateTime.now();
//     }

//     if (state == AppLifecycleState.resumed && _pausedTime != null) {
//       final now = DateTime.now();
//       final timeInBackground = now.difference(_pausedTime!);

//       if (deactivateEnabled && timeInBackground > _gracePeriod) {
//         _showDialog();
//       }

//       _pausedTime = null;
//     }

//     super.didChangeAppLifecycleState(state);
//   }

//   @override
//   void didUpdateWidget(covariant InactivityShell oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     _resetTimer();
//   }

//   @override
//   void dispose() {
//     _dropTimer();
//     WidgetsBinding.instance.removeObserver(this);
//     _sessionManager.sessionActive.removeListener(_resetTimer);
//     AppSettings.autolockEnabled.removeListener(_dropTimer);
//     AppSettings.autolockTime.removeListener(_resetTimer);
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Listener(
//       behavior: HitTestBehavior.translucent,
//       onPointerUp: (_) => _resetTimer(),
//       onPointerDown: (_) => _resetTimer(),
//       onPointerMove: (_) => _resetTimer(),
//       onPointerHover: (_) => _resetTimer(),
//       onPointerSignal: (event) {
//         if (event is PointerScrollEvent) {
//           _resetTimer();
//         }
//       },
//       child: widget.child,
//     );
//   }

//   void _dropTimer() {
//     _timer?.cancel();
//     _timer = null;
//   }

//   void _resetTimer() {
//     _dropTimer();

//     if (!context.read<SessionManager>().sessionActive.value ||
//         !AppSettings.autolockEnabled.cached) {
//       return;
//     }

//     final duration = LockOption.parse(AppSettings.autolockTime.cached).duration;
//     _timer = Timer(duration, _showDialog);
//   }

//   void _showDialog() async {
//     if (_isDialogShowing) {
//       return;
//     }

//     final sessionManager =
//         main.navigatorKey.currentContext!.read<SessionManager>();

//     if (sessionManager.windowIsHidden.value) {
//       // Полный teardown: ключ, серверы, репозитории.
//       await sessionManager.logout();
//       return;
//     }

//     _isDialogShowing = true;

//     await showDialog(
//       context: main.navigatorKey.currentContext!,
//       barrierDismissible: false,
//       builder: (context) => const LoginDialog(),
//     );

//     _isDialogShowing = false;
//     _resetTimer();
//   }
// }
