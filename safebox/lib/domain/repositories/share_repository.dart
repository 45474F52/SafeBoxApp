import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/domain/entities/received_share.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

abstract interface class ShareRepository {
  Future<ShareTicket> createShare({
    required VaultEntityType entityType,
    required String entityId,
    Duration validFor = const Duration(minutes: 5),
  });

  Future<ReceivedShare> receiveShare({
    required String qrData,
    required String decryptionKey,
  });

  Future<void> saveReceivedShare(ReceivedShare share);
}

final shareRepositoryProvider = Provider<ShareRepository>(
  (ref) => throw UnimplementedError(),
);
