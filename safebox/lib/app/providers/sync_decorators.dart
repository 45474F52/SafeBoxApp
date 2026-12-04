import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/sync_providers.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/vault/vault_revision.dart';

/// Мост data → domain-счётчик ревизий (единственный канал фича → фича).
void Function(VaultEntityType type, {bool withHistory}) syncNotify(Ref ref) =>
    (type, {bool withHistory = false}) => ref
        .read(vaultRevisionProvider.notifier)
        .touch(type, withHistory: withHistory);

void Function() syncNotifyHistory(Ref ref) =>
    () => ref.read(vaultRevisionProvider.notifier).touchHistory();

Future<String> Function() syncNodeId(Ref ref) =>
    () async => (await ref.read(syncCryptoProvider).identity()).fingerprint;
