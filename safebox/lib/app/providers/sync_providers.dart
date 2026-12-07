import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:safebox/app/providers/sync_decorators.dart';
import 'package:safebox/core/crypto/sync_crypto.dart';
import 'package:safebox/core/error/sync_exception.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/data/mappers/sync_payload_mapper.dart';
import 'package:safebox/data/storage/plain_json_storage.dart';
import 'package:safebox/data/sync/crypto/sync_crypto_impl.dart';
import 'package:safebox/data/sync/crypto/sync_identity_store.dart';
import 'package:safebox/data/sync/discovery/discovery_service_impl.dart';
import 'package:safebox/data/sync/engine/sync_change_collector.dart';
import 'package:safebox/data/sync/engine/sync_exchange_handler.dart';
import 'package:safebox/data/sync/engine/sync_item_adapter.dart';
import 'package:safebox/data/sync/engine/sync_item_adapters.dart';
import 'package:safebox/data/sync/engine/sync_merge_engine.dart';
import 'package:safebox/data/sync/paired_services_repository_impl.dart';
import 'package:safebox/data/sync/pairing/pairing_service_impl.dart';
import 'package:safebox/data/sync/repositories/sync_aware_history_repository.dart';
import 'package:safebox/data/sync/repositories/sync_aware_repositories.dart';
import 'package:safebox/data/sync/state/sync_state_repository_impl.dart';
import 'package:safebox/data/sync/sync_repository_impl.dart';
import 'package:safebox/data/sync/sync_service_impl.dart';
import 'package:safebox/data/sync/transport/sync_http_client.dart';
import 'package:safebox/data/sync/transport/sync_server.dart';
import 'package:safebox/data/sync/transport/sync_session_registry.dart';
import 'package:safebox/domain/entities/paired_device.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/cards_repository.dart';
import 'package:safebox/domain/repositories/history_repository.dart';
import 'package:safebox/domain/repositories/identities_repository.dart';
import 'package:safebox/domain/repositories/notes_repository.dart';
import 'package:safebox/domain/repositories/otp_repository.dart';
import 'package:safebox/domain/repositories/paired_devices_repository.dart';
import 'package:safebox/domain/repositories/passwords_repository.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/domain/repositories/sync_repository.dart';
import 'package:safebox/domain/repositories/sync_state_repository.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/domain/sync/discovery_service.dart';
import 'package:safebox/domain/sync/pairing_service.dart';
import 'package:safebox/domain/sync/server_port_provider.dart';
import 'package:safebox/domain/sync/sync_service.dart';
import 'package:safebox/domain/vault/vault_revision.dart';

/// Имя устройства в LAN. Override в main при желании дать пользователю alias.
final syncDeviceAliasProvider = Provider<String>(
  (ref) => Platform.localHostname,
);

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

final syncServerProvider = Provider<SyncServer>(
  (ref) => SyncServer(
    crypto: ref.watch(syncCryptoProvider),
    pairing: ref.watch(pairingServiceProvider) as PairingServiceImpl,
    registry: ref.watch(syncSessionRegistryProvider),
    alias: () => ref.read(syncDeviceAliasProvider),
    exchange: ref.watch(syncExchangeHandlerProvider),
  ),
);

/// Сессионный счётчик ревизий → одно число для заглушки этапа 1.
/// Этап 2 заменит вектором по VaultEntityType.
final syncRevisionProvider = Provider<int>((ref) {
  final revision = ref.watch(vaultRevisionProvider);
  return revision.entities.values.fold<int>(0, (a, b) => a + b) +
      revision.history;
});

/// Список доверенных устройств (session-scoped, keepAlive).
final pairedDevicesProvider = FutureProvider<List<PairedDevice>>(
  (ref) => ref.watch(pairedDevicesRepositoryProvider).getAll(),
);

/// Только fingerprint'ы — для select() в UI этапа 3.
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

final List<Override> syncOverrides = [
  pairedDevicesRepositoryProvider.overrideWith(
    (ref) => PairedDevicesRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'paired_devices.json'),
    ),
  ),
  discoveryServiceProvider.overrideWith((ref) {
    final service = DiscoveryServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      paired: ref.watch(pairedDevicesRepositoryProvider),
      alias: () => ref.read(syncDeviceAliasProvider),
      port: () => ref.read(syncServerPortProvider).value,
    );
    ref.onDispose(service.dispose);
    return service;
  }),
  pairingServiceProvider.overrideWith((ref) {
    final service = PairingServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      registry: ref.watch(syncSessionRegistryProvider),
      client: ref.watch(syncHttpClientProvider),
      paired: ref.watch(pairedDevicesRepositoryProvider),
      alias: () => ref.read(syncDeviceAliasProvider),
      port: () => ref.read(syncServerPortProvider).value,
    );
    ref.onDispose(service.dispose);
    return service;
  }),
  syncServiceProvider.overrideWith(
    (ref) => SyncServiceImpl(
      crypto: ref.watch(syncCryptoProvider),
      server: ref.watch(syncServerProvider),
      discovery: ref.watch(discoveryServiceProvider),
      pairing: ref.watch(pairingServiceProvider),
      registry: ref.watch(syncSessionRegistryProvider),
      client: ref.watch(syncHttpClientProvider),
      state: ref.watch(syncStateRepositoryProvider),
      settings: ref.watch(settingsRepositoryProvider),
      collector: ref.watch(syncChangeCollectorProvider),
      engine: ref.watch(syncMergeEngineProvider),
      mapper: ref.watch(syncPayloadMapperProvider),
      serverPort: ref.watch(syncServerPortProvider),
      exchangeHandler: ref.watch(syncExchangeHandlerProvider),
    ),
  ),
  syncRepositoryProvider.overrideWith(
    (ref) => SyncRepositoryImpl(
      sync: ref.watch(syncServiceProvider),
      discovery: ref.watch(discoveryServiceProvider),
    ),
  ),
  syncStateRepositoryProvider.overrideWith(
    (ref) => SyncStateRepositoryImpl(
      storage: PlainJsonStorage(fileName: 'sync_state.json'),
    ),
  ),
];

/// Lifecycle: unlock → start, lock → stop + сброс кэша доверенных.
/// Активируется одной строкой в composition root (см. §7.2).
final syncBootstrapProvider = Provider<void>((ref) {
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
