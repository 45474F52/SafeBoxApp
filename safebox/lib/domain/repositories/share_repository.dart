import 'package:safebox/core/share/share_config.dart';
import 'package:safebox/domain/entities/received_share.dart';
import 'package:safebox/domain/entities/share_ticket.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';

abstract interface class ShareRepository {
  Future<ShareTicket> createShare({
    required VaultEntityType entityType,
    required String entityId,
    Duration validFor = ShareConfig.qrTtl,
  });

  Future<ReceivedShare> receiveShare({required String qrData});

  Future<void> saveReceivedShare(ReceivedShare share);
}
