import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/autofill_notification_l10n.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/router/app_router.dart';
import 'package:safebox/app/theme/device_icon.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/core/platform/tray_menu_labels.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/data/hibp/hibp_cache.dart';
import 'package:safebox/data/hibp/hibp_client.dart';
import 'package:safebox/data/mappers/sync_payload_mapper.dart';
import 'package:safebox/data/platform/autofill_sync_channel.dart';
import 'package:safebox/data/platform/hotkey_service.dart';
import 'package:safebox/data/platform/notification_service.dart';
import 'package:safebox/data/platform/tray_service.dart';
import 'package:safebox/data/security/asset_security_patterns_loader.dart';
import 'package:safebox/data/sync/crypto/sync_crypto_impl.dart';
import 'package:safebox/data/sync/crypto/sync_identity_store.dart';
import 'package:safebox/data/sync/engine/sync_change_collector.dart';
import 'package:safebox/data/sync/engine/sync_exchange_handler.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/data/sync/engine/sync_item_adapters.dart';
import 'package:safebox/data/sync/engine/sync_merge_engine.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/receiver_heartbeat.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/data/sync/repositories/sync_aware_repositories.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_server.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/autofill/cross_device_autofill_contracts.dart';
import 'package:safebox/domain/entities/app_settings.dart';
import 'package:safebox/domain/entities/device_icon.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/entities/paired_device.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/security/security_analysis_service.dart';
import 'package:safebox/domain/security/security_patterns_loader.dart';
import 'package:safebox/domain/security/security_report.dart';
import 'package:safebox/domain/session/session_controller.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/session/vault_busy.dart';
import 'package:safebox/domain/vault/app_reset_epoch.dart';
import 'package:safebox/domain/vault/vault_revision.dart';
import 'package:safebox/features/autofill/application/autofill_controller.dart';
import 'package:safebox/features/autofill/application/cross_device_autofill_confirmation_controller.dart';
import 'package:safebox/features/security_analysis/application/security_analysis_controller.dart';
import 'package:safebox/features/settings/application/master_password_reminder_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/shared/undo/undo_controller.dart';

// ── Session / vault state ───────────────────────────────────────────────────

final sessionControllerProvider =
    NotifierProvider<SessionController, SessionState>(SessionController.new);

/// Критическая секция vault (смена мастера, экспорт).
final vaultBusyProvider = NotifierProvider<VaultBusyController, bool>(
  VaultBusyController.new,
);

/// Счётчики ревизий vault — единственный разрешённый канал «фича → фича».
final vaultRevisionProvider =
    NotifierProvider<VaultRevisionController, VaultRevision>(
      VaultRevisionController.new,
    );

/// Счётчик полных сбросов.
final appResetEpochProvider = NotifierProvider<AppResetEpoch, int>(
  AppResetEpoch.new,
);

// ── Emergency access ────────────────────────────────────────────────────────

final emergencyAccessConfigProvider =
    FutureProvider.autoDispose<EmergencyAccessConfig?>(
      (ref) => ref.watch(emergencyAccessRepositoryProvider).getConfig(),
    );

// ── Sync server port (DI-холдер) ────────────────────────────────────────────

final class SyncServerPort {
  int value = 0;
}

final syncServerPortProvider = Provider<SyncServerPort>(
  (ref) => SyncServerPort(),
);

// ── Settings-derived UI ─────────────────────────────────────────────────────

final accentColorProvider = Provider<AppAccentColor>((ref) {
  return ref.watch(
        settingsControllerProvider.select((s) => s.value?.accentColor),
      ) ??
      AppAccentColor.purple;
});

/// null = системная локаль.
final appLocaleProvider = Provider<Locale?>((ref) {
  final tag = ref.watch(
    settingsControllerProvider.select((s) => s.value?.locale),
  );
  return tag == null ? null : Locale(tag);
});

/// Единственный источник темы — SettingsRepository.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode =
      ref.watch(settingsControllerProvider.select((s) => s.value?.theme)) ??
      AppThemeMode.system;
  return mode.toThemeMode;
});

extension AppThemeModeX on AppThemeMode {
  ThemeMode get toThemeMode => switch (this) {
    AppThemeMode.system => ThemeMode.system,
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
  };
}

final hotkeyServiceProvider = Provider<HotkeyService>((ref) {
  final service = HotkeyService();
  ref.onDispose(() => unawaited(service.dispose()));
  return service;
});

// ── Tray ────────────────────────────────────────────────────────────────────

final trayServiceProvider = Provider<TrayService>((ref) {
  final service = TrayService(
    settings: ref.read(settingsRepositoryProvider),
    initialLabels: trayLabelsFor(ref.read(appLocaleProvider)),
    isSessionUnlocked: () =>
        ref.read(sessionControllerProvider) is SessionUnlocked,
    lockSession: () => ref.read(sessionControllerProvider.notifier).lock(),
    beforeExit: () => ref.read(autofillControllerProvider.notifier).shutdown(),
  );

  ref.listen<Locale?>(appLocaleProvider, (_, locale) {
    service.updateLabels(trayLabelsFor(locale));
  });
  ref.listen<SessionState>(
    sessionControllerProvider,
    (_, next) => service.setLockEnabled(next is SessionUnlocked),
    fireImmediately: true,
  );
  ref.onDispose(service.dispose);
  return service;
});

/// ARB → TrayMenuLabels. Трей нативный, BuildContext отсутствует как понятие.
TrayMenuLabels trayLabelsFor(Locale? locale) {
  final requested = locale ?? WidgetsBinding.instance.platformDispatcher.locale;
  final resolved = AppLocalizations.supportedLocales.firstWhere(
    (l) => l.languageCode == requested.languageCode,
    orElse: () => const Locale('en'),
  );
  final l10n = lookupAppLocalizations(resolved);
  return TrayMenuLabels(
    open: l10n.trayOpen,
    lock: l10n.trayLock,
    exit: l10n.trayExit,
    tooltip: l10n.appName,
  );
}

// ── Security analysis ───────────────────────────────────────────────────────

final securityPatternsLoaderProvider = Provider<SecurityPatternsLoader>((ref) {
  return AssetSecurityPatternsLoader();
});

final securityAnalysisServiceProvider = Provider<SecurityAnalysisService>((
  ref,
) {
  return SecurityAnalysisService(
    patternsLoader: ref.watch(securityPatternsLoaderProvider),
  );
});

final securityAnalysisControllerProvider =
    AsyncNotifierProvider<SecurityAnalysisController, SecurityReport>(
      SecurityAnalysisController.new,
    );

// ── HIBP ────────────────────────────────────────────────────────────────────

final hibpClientProvider = Provider<HibpClient>((ref) {
  final client = HibpClient();
  ref.onDispose(client.dispose);
  return client;
});

final hibpCacheProvider = Provider<HibpCache>((ref) => HibpCache());

// ── Sync infra ──────────────────────────────────────────────────────────────

final syncDeviceAliasProvider = Provider<String>(
  (ref) => ref.watch(
    settingsControllerProvider.select(
      (s) => s.value?.deviceAlias ?? Platform.localHostname,
    ),
  ),
);

final syncDeviceIconProvider = Provider<DeviceIcon>((ref) {
  final icon =
      ref.watch(
        settingsControllerProvider.select((s) => s.value?.deviceIcon),
      ) ??
      DeviceIcon.auto;
  return icon.resolved;
});

final syncCryptoProvider = Provider<SyncCrypto>(
  (ref) => SyncCryptoImpl(store: SyncIdentityStore()),
);

final syncSessionRegistryProvider = Provider<SyncSessionRegistry>((ref) {
  final registry = SyncSessionRegistry();
  ref.onDispose(registry.destroyAll);
  return registry;
});

final syncHttpClientProvider = Provider<SyncHttpClient>((ref) {
  final client = SyncHttpClient();
  ref.onDispose(client.close);
  return client;
});

/// Подтверждение cross-device autofill: диалог в AppShell.
/// Уведомление шлёт SyncServer через onLookupRequest — один сигнал на запрос.
final crossDeviceAutofillConfirmationServiceProvider =
    Provider<CrossDeviceAutofillConfirmationService>(
      (ref) => CrossDeviceAutofillConfirmationAdapter(ref: ref),
    );

/// Session-independent: exchange/passwords берутся лениво, в момент запроса.
/// Иначе сервер пересоздавался бы на каждый lock/unlock и менял порт.
/// passwords/exchange = null в фоне (BackgroundReceiver).
final syncServerProvider = Provider<SyncServer>((ref) {
  final server = SyncServer(
    crypto: ref.watch(syncCryptoProvider),
    pairing: ref.watch(pairingServiceProvider) as PairingServiceImpl,
    registry: ref.watch(syncSessionRegistryProvider),
    alias: () => ref.read(syncDeviceAliasProvider),
    deviceIcon: () => ref.read(syncDeviceIconProvider),
    exchange: () => ref.read(syncExchangeHandlerProvider),
    settings: ref.watch(settingsRepositoryProvider),
    passwords: () => ref.read(passwordsRepositoryProvider),
    audit: ref.watch(auditLogRepositoryProvider),
    isUnlocked: () => ref.read(sessionControllerProvider) is SessionUnlocked,
    onLookupRequest: (peerAlias, host, locked) async {
      final texts = autofillNotificationTexts(ref.read(appLocaleProvider));
      await ref
          .read(notificationServiceProvider)
          .showAutofill(
            id: kCrossDeviceAutofillConfirmationNotificationId,
            title: locked ? texts.incomingLockedTitle : texts.confirmationTitle,
            body: locked
                ? texts.incomingLockedBody(peerAlias, host)
                : texts.confirmationBody(peerAlias, host),
            openApp: true,
            highPriority: true,
          );
    },
    confirmation: ref.watch(crossDeviceAutofillConfirmationServiceProvider),
  );
  ref.onDispose(() => unawaited(server.stop()));
  return server;
});

final syncRevisionProvider = Provider<int>((ref) {
  final revision = ref.watch(vaultRevisionProvider);
  return revision.entities.values.fold<int>(0, (a, b) => a + b) +
      revision.history;
});

/// Список доверенных устройств (session-scoped, keepAlive).
final pairedDevicesProvider = FutureProvider<List<PairedDevice>>(
  (ref) => ref.watch(pairedDevicesRepositoryProvider).getAll(),
);

final pairedFingerprintsProvider = Provider<Set<String>>(
  (ref) =>
      ref
          .watch(pairedDevicesProvider)
          .value
          ?.map((d) => d.fingerprint)
          .toSet() ??
      const <String>{},
);

final syncItemAdaptersProvider =
    Provider<Map<VaultEntityType, SyncItemAdapter>>(
      (ref) => SyncItemAdapters.build(
        passwords:
            ref.watch(passwordsRepositoryProvider)
                as SyncAwarePasswordsRepository,
        cards: ref.watch(cardsRepositoryProvider) as SyncAwareCardsRepository,
        notes: ref.watch(notesRepositoryProvider) as SyncAwareNotesRepository,
        identities:
            ref.watch(identitiesRepositoryProvider)
                as SyncAwareIdentitiesRepository,
        otp: ref.watch(otpRepositoryProvider) as SyncAwareOtpRepository,
      ),
    );

final syncPayloadMapperProvider = Provider<SyncPayloadMapper>(
  (ref) => SyncPayloadMapper(ref.watch(syncItemAdaptersProvider)),
);

final syncChangeCollectorProvider = Provider<SyncChangeCollector>(
  (ref) => SyncChangeCollector(
    adapters: ref.watch(syncItemAdaptersProvider),
    history: ref.watch(historyRepositoryProvider) as SyncAwareHistoryRepository,
    state: ref.watch(syncStateRepositoryProvider),
  ),
);

final syncMergeEngineProvider = Provider<SyncMergeEngine>(
  (ref) => SyncMergeEngine(
    adapters: ref.watch(syncItemAdaptersProvider),
    history: ref.watch(historyRepositoryProvider) as SyncAwareHistoryRepository,
    state: ref.watch(syncStateRepositoryProvider),
    nodeId: syncNodeId(ref),
    notify: syncNotify(ref),
    notifyHistory: syncNotifyHistory(ref),
  ),
);

final syncExchangeHandlerProvider = Provider<SyncExchangeHandler>(
  (ref) => SyncExchangeHandler(
    engine: ref.watch(syncMergeEngineProvider),
    collector: ref.watch(syncChangeCollectorProvider),
    mapper: ref.watch(syncPayloadMapperProvider),
    state: ref.watch(syncStateRepositoryProvider),
    settings: ref.watch(settingsRepositoryProvider),
    nodeId: syncNodeId(ref),
  ),
);

/// Транспорт живёт независимо от сессии: HTTP-сервер + UDP-анонс поднимаются
/// один раз при старте приложения и гасятся только при выходе/сбросе.
/// Пока транспорт жив, он пишет heartbeat — фоновый приёмник (Android)
/// по нему понимает, что поднимать свой сервер не нужно.
final syncTransportBootstrapProvider = Provider<void>((ref) {
  final crypto = ref.watch(syncCryptoProvider);
  final server = ref.watch(syncServerProvider);
  final discovery = ref.watch(discoveryServiceProvider);
  final port = ref.watch(syncServerPortProvider);
  final dir = ref.watch(appSupportDirProvider);
  final heartbeat = ReceiverHeartbeat.startWriter(dir);

  unawaited(
    _guard(() async {
      await crypto.identity();
      await server.start();
      port.value = server.port;
      await discovery.start();
    }, 'transport start'),
  );

  ref.onDispose(() {
    heartbeat.cancel();
    unawaited(ReceiverHeartbeat.clear(dir));
    port.value = 0;
    unawaited(_guard(discovery.stop, 'transport stop discovery'));
    unawaited(_guard(server.stop, 'transport stop server'));
  });
});

/// Lifecycle обмена: unlock → start, lock → stop сессий (транспорт остаётся).
final syncBootstrapProvider = Provider<void>((ref) {
  ref.watch(syncTransportBootstrapProvider);
  ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
    final service = ref.read(syncServiceProvider);
    if (next is SessionUnlocked) {
      unawaited(_guard(service.start, 'start'));
    } else {
      unawaited(_guard(service.stop, 'stop'));
      ref.invalidate(pairedDevicesProvider);
    }
  }, fireImmediately: true);
});

Future<void> _guard(Future<void> Function() op, String label) async {
  try {
    await op();
  } on SyncException catch (e) {
    AppLogger.warning('Sync $label failed (${e.runtimeType})');
  } catch (e) {
    AppLogger.error('Sync $label failed (${e.runtimeType})');
  }
}

// ── Sync decorators (мост data → domain-счётчик ревизий) ────────────────────

void Function(VaultEntityType type, {bool withHistory}) syncNotify(Ref ref) =>
    (type, {bool withHistory = false}) => ref
        .read(vaultRevisionProvider.notifier)
        .touch(type, withHistory: withHistory);

void Function() syncNotifyHistory(Ref ref) =>
    () => ref.read(vaultRevisionProvider.notifier).touchHistory();

Future<String> Function() syncNodeId(Ref ref) =>
    () async => (await ref.read(syncCryptoProvider).identity()).fingerprint;

// ── Sync QR ─────────────────────────────────────────────────────────────────

final syncQrPayloadProvider = FutureProvider.autoDispose<String>(
  (ref) => ref.watch(pairingServiceProvider).generateQrPayload(),
);

// ── Autofill ────────────────────────────────────────────────────────────────

final autofillSyncProvider = Provider<AutofillSyncChannel>((ref) {
  if (!Platform.isAndroid) return NoopAutofillSync();
  return MethodChannelAutofillSync();
});

final autofillMutationProvider = Provider<void Function()>((ref) {
  final sync = ref.read(autofillSyncProvider);
  return () => unawaited(sync.invalidateCache());
});

// ── App reset bootstrap ─────────────────────────────────────────────────────

final appResetBootstrapProvider = Provider<void>((ref) {
  ref.listen<int>(appResetEpochProvider, (_, _) {
    _invalidateEverything(ref);
    ref.read(appRouterProvider).go('/create-master');
  });
});

void _invalidateEverything(Ref ref) {
  ref.invalidate(masterKeyServiceProvider);
  ref.invalidate(sessionMasterKeyProvider);
  ref.invalidate(vaultCipherProvider);
  ref.invalidate(recoveryCryptoProvider);
  ref.invalidate(biometricsRepositoryProvider);

  ref.invalidate(syncCryptoProvider);
  ref.invalidate(syncSessionRegistryProvider);
  ref.invalidate(syncServiceProvider);
  ref.invalidate(pairingServiceProvider);
  ref.invalidate(discoveryServiceProvider);
  ref.invalidate(syncServerProvider);
  ref.invalidate(syncRepositoryProvider);
  ref.invalidate(syncStateRepositoryProvider);
  ref.invalidate(pairedDevicesRepositoryProvider);
  ref.invalidate(pairedDevicesProvider);
  ref.invalidate(crossDeviceAutofillLookupProvider);
  ref.invalidate(syncTransportBootstrapProvider);

  ref.invalidate(historyRepositoryProvider);
  ref.invalidate(passwordsRepositoryProvider);
  ref.invalidate(cardsRepositoryProvider);
  ref.invalidate(notesRepositoryProvider);
  ref.invalidate(identitiesRepositoryProvider);
  ref.invalidate(otpRepositoryProvider);
  ref.invalidate(vaultRepositoryProvider);
  ref.invalidate(vaultRevisionProvider);
  ref.invalidate(undoControllerProvider);

  ref.invalidate(settingsControllerProvider);
  ref.invalidate(emergencyAccessRepositoryProvider);
  ref.invalidate(emergencyAccessConfigProvider);
  ref.invalidate(masterPasswordReminderControllerProvider);

  if (PlatformExtensions.isMobile) {
    unawaited(ref.read(screenshotProtectionProvider).setEnabled(true));
  }
}
