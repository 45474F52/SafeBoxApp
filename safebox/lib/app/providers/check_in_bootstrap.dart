import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/notification_providers.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/vault/vault_revision.dart';

/// Dead Man's Switch bootstrap (keepAlive, активируется listen-ом в main):
/// - unlock → авто-check-in (троттлинг в репозитории) + прогон reminders
///   (legacy-предупреждение/активация проверяются при старте сессии);
/// - мутации vault → авто-check-in («активность в приложении»).
/// Периодические проверки в фоне — существующий WorkManager-worker.
final checkInBootstrapProvider = Provider<void>((ref) {
  ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
    if (next is SessionUnlocked && previous is! SessionUnlocked) {
      unawaited(_onUnlock(ref));
    }
  });
  ref.listen<VaultRevision>(vaultRevisionProvider, (_, _) {
    if (ref.read(sessionControllerProvider) is SessionUnlocked) {
      unawaited(
        _guard(
          () => ref.read(emergencyAccessRepositoryProvider).checkIn(),
          'auto check-in',
        ),
      );
    }
  });
});

Future<void> _onUnlock(Ref ref) async {
  await _guard(
    () => ref.read(emergencyAccessRepositoryProvider).checkIn(),
    'unlock check-in',
  );
  await _guard(
    () => ref.read(notificationSchedulerProvider).runRemindersNow(),
    'unlock reminders check',
  );
}

Future<void> _guard(Future<void> Function() op, String label) async {
  try {
    await op();
  } catch (e) {
    AppLogger.warning('Check-in $label failed (${e.runtimeType})');
  }
}
