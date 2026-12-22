import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

typedef ShareArgs = ({String entityType, String entityId});

final shareControllerProvider = AsyncNotifierProvider.autoDispose
    .family<ShareController, ShareTicket, ShareArgs>(
      ShareController.new,
      retry: (retryCount, error) => null,
    );

class ShareController extends AsyncNotifier<ShareTicket> {
  ShareController(this._args);

  final ShareArgs _args;

  @override
  Future<ShareTicket> build() => _create();

  /// Перегенерация QR: новый ключ, новый nonce, новый TTL.
  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_create);
  }

  Future<ShareTicket> _create() {
    final type = VaultEntityType.values.asNameMap()[_args.entityType];
    if (type == null) throw const ShareFormatException();
    return ref
        .read(shareRepositoryProvider)
        .createShare(entityType: type, entityId: _args.entityId);
  }
}
