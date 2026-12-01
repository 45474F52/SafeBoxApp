// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:safebox/services/session_manager.dart';

// /// keepAlive: сессия живёт на всё время работы приложения.
// /// SessionManager остаётся ChangeNotifier; Riverpod просто держит ссылку.
// final sessionManagerProvider = Provider<SessionManager>((ref) {
//   final manager = SessionManager();
//   ref.onDispose(() {
//     // SessionManager не имеет dispose(), но ValueNotifier'ы внутри
//     // освободятся при GC. Явный logout вызывается из UI.
//   });
//   return manager;
// });
