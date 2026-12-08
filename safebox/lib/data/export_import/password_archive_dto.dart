import 'package:safebox/domain/entities/password_item.dart';

final class PasswordArchiveDto {
  const PasswordArchiveDto(this.item);

  final PasswordItem item;

  Map<String, dynamic> toJson() => {
    'id': item.id,
    'title': item.title,
    'login': item.login,
    'password': item.password.value,
    'url': item.url,
    'notes': item.notes?.value,
    'totpSeed': item.totpSeed?.value,
    'tags': item.tags,
    'favorite': item.favorite,
    'strengthScore': item.strengthScore,
    'createdAt': item.createdAt.toUtc().toIso8601String(),
    'updatedAt': item.updatedAt.toUtc().toIso8601String(),
    'deletedAt': item.deletedAt?.toUtc().toIso8601String(),
    'vectorClock': item.vectorClock,
  };
}
