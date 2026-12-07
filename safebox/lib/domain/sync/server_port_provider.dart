import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Порт HTTP-сервера. Пишет сервис при старте, читают анонс и сопряжение.
/// Держатель без зависимостей: чтение из замыканий не создаёт ребра к серверу.
final class SyncServerPort {
  int value = 0;
}

final syncServerPortProvider = Provider<SyncServerPort>(
  (ref) => SyncServerPort(),
);
