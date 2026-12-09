import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/domain/entities/vault_item.dart';

/// Расшифрованная запись, готовая к сохранению:
/// новый id, свежие timestamps, пустой vectorClock.
final class ReceivedShare {
  const ReceivedShare({
    required this.entityType,
    required this.item,
    required this.title,
    this.subtitle,
  });

  final VaultEntityType entityType;
  final VaultItem item;
  final String title;
  final String? subtitle;

  @override
  String toString() => 'ReceivedShare(entityType: $entityType, id: ${item.id})';
}
