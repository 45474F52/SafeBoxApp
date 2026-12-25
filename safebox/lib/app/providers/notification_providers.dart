import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/notifications/notification_scheduler.dart';
import 'package:safebox/data/notifications/settings_notification_checks.dart';
import 'package:safebox/data/notifications/vault_notification_checks.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/repositories/leak_index_repository_impl.dart';
import 'package:safebox/data/repositories/notification_state_repository_impl.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/domain/entities/password_leak_info.dart';
import 'package:safebox/domain/entities/sync_report.dart';
import 'package:safebox/domain/notifications/notification_state.dart';
import 'package:safebox/domain/repositories/leak_index_repository.dart';
import 'package:safebox/domain/repositories/notification_state_repository.dart';
import 'package:safebox/domain/session/session_state.dart';

final notificationStateRepositoryProvider =
    Provider<NotificationStateRepository>(
      (ref) => NotificationStateRepositoryImpl(
        storage: PlainJsonStorage(fileName: 'notification_state.json'),
      ),
    );

final leakIndexRepositoryProvider = Provider<LeakIndexRepository>(
  (ref) => LeakIndexRepositoryImpl(
    storage: PlainJsonStorage(fileName: 'leak_index.json'),
  ),
);

/// Фасад для features: тип из data, но импорт data в фичах не нужен.
final notificationsProvider = Provider<NotificationService>(
  (ref) => ref.watch(notificationServiceProvider),
);

/// Метки HIBP для UI. Инвалидируется после проверки и при lock/unlock.
final leakIndexProvider = FutureProvider<Map<String, PasswordLeakInfo>>(
  (ref) => ref.watch(leakIndexRepositoryProvider).getAll(),
);

final leakedPasswordIdsProvider = Provider<Set<String>>((ref) {
  final index = ref.watch(leakIndexProvider).value ?? const {};
  return {
    for (final entry in index.entries)
      if (entry.value.leaked) entry.key,
  };
});

final settingsNotificationChecksProvider = Provider<SettingsNotificationChecks>(
  (ref) => SettingsNotificationChecks(
    settings: ref.watch(settingsRepositoryProvider),
    state: ref.watch(notificationStateRepositoryProvider),
    emergency: ref.watch(emergencyAccessRepositoryProvider),
    notifications: ref.watch(notificationServiceProvider),
  ),
);

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  final scheduler = NotificationScheduler(
    settings: ref.watch(settingsRepositoryProvider),
    settingsChecks: ref.watch(settingsNotificationChecksProvider),
    vaultChecks: () => VaultNotificationChecks(
      passwords: ref.read(passwordsRepositoryProvider),
      settings: ref.read(settingsRepositoryProvider),
      hibp: ref.read(hibpCheckerProvider),
      analysis: ref.read(securityAnalysisServiceProvider),
      leakIndex: ref.read(leakIndexRepositoryProvider),
      state: ref.read(notificationStateRepositoryProvider),
      notifications: ref.read(notificationServiceProvider),
      onLeakIndexUpdated: () => ref.invalidate(leakIndexProvider),
    ),
    isUnlocked: () => ref.read(sessionControllerProvider) is SessionUnlocked,
  );
  scheduler.start();
  ref.onDispose(scheduler.dispose);
  return scheduler;
});

/// Живёт независимо от сессии: pairing-запросы приходят и на залоченном vault.
final notificationsBootstrapProvider = Provider<void>((ref) {
  final scheduler = ref.watch(notificationSchedulerProvider);
  final notifications = ref.read(notificationServiceProvider);

  // ── Сопряжение: один сигнал на запрос, silent не попадает в pending ──
  final notified = <String>{};
  final pairingSub = ref.read(pairingServiceProvider).pendingRequests.listen((
    requests,
  ) {
    final alive = requests.map((r) => r.sessionId).toSet();
    notified.retainWhere(alive.contains);
    for (final request in requests) {
      if (!notified.add(request.sessionId)) continue;
      unawaited(notifications.showPairingRequest(request.alias));
    }
  });

  // ── Входящий sync: копим батчи, шлём один итог после паузы ──
  Timer? debounce;
  SyncReport? pending;
  final syncSub = ref.read(syncServiceProvider).incomingReports.listen((
    report,
  ) {
    debounce?.cancel();
    if (report == null) {
      pending = null;
      return;
    }
    pending = report;
    debounce = Timer(const Duration(seconds: 4), () {
      final ready = pending;
      pending = null;
      if (ready == null) return;
      unawaited(_notifyIncomingSync(ref, ready));
    });
  });

  ref.listen<SessionState>(sessionControllerProvider, (_, next) {
    ref.invalidate(leakIndexProvider);
    if (next is SessionUnlocked) unawaited(scheduler.runDue());
  });

  unawaited(scheduler.applySettings());

  ref.onDispose(() {
    debounce?.cancel();
    unawaited(pairingSub.cancel());
    unawaited(syncSub.cancel());
  });
});

Future<void> _notifyIncomingSync(Ref ref, SyncReport report) async {
  try {
    final state = ref.read(notificationStateRepositoryProvider);
    final current = await state.get();
    final signature =
        '${report.imported}/${report.updated}/${report.deleted}/'
        '${report.pushed}/${report.conflicts.length}';
    final last = current.at(NotificationStateKeys.syncCompleted);
    final now = DateTime.now().toUtc();
    if (current.marker(NotificationStateKeys.syncSignature) == signature &&
        last != null &&
        now.difference(last).inSeconds < 30) {
      return;
    }
    final shown = await ref
        .read(notificationServiceProvider)
        .showSyncCompleted(report);
    if (!shown) return;
    await state.markRun(NotificationStateKeys.syncCompleted, at: now);
    await state.setMarker(NotificationStateKeys.syncSignature, signature);
  } catch (e) {
    AppLogger.warning('Incoming sync notify failed (${e.runtimeType})');
  }
}
