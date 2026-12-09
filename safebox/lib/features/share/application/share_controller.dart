import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/core/error/share_exception.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/repositories/share_repository.dart';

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
  Future<ShareTicket> build() {
    final type = VaultEntityType.values.asNameMap()[_args.entityType];
    if (type == null) throw const ShareFormatException();
    return ref
        .read(shareRepositoryProvider)
        .createShare(entityType: type, entityId: _args.entityId);
  }
}
