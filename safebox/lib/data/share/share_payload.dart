import 'package:safebox/core/error/share_exception.dart';

/// Транспортный DTO шеринга. JSON живёт только в data.
final class SharePayload {
  const SharePayload({
    required this.entityType,
    required this.data,
    required this.expiresAt,
    this.description,
  });

  /// password | card | note | identity | otp
  final String entityType;

  /// Сериализованная сущность, включая Sensitive-поля.
  final Map<String, dynamic> data;

  /// UTC.
  final DateTime expiresAt;

  final String? description;

  Map<String, dynamic> toJson() => {
    'entityType': entityType,
    'data': data,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    if (description != null) 'description': description,
  };

  factory SharePayload.fromJson(Map<String, dynamic> json) {
    final type = json['entityType'];
    final data = json['data'];
    final expires = json['expiresAt'];
    final description = json['description'];

    if (type is! String ||
        data is! Map<String, dynamic> ||
        expires is! String ||
        (description != null && description is! String)) {
      throw const ShareFormatException();
    }
    final expiresAt = DateTime.tryParse(expires);
    if (expiresAt == null) throw const ShareFormatException();

    return SharePayload(
      entityType: type,
      data: data,
      expiresAt: expiresAt.toUtc(),
      description: description as String?,
    );
  }

  @override
  String toString() =>
      'SharePayload(entityType: $entityType, expiresAt: $expiresAt)';
}
