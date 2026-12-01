import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';

part 'identity_document.freezed.dart';

enum DocumentType {
  passport,
  nationalId,
  driverLicense,
  taxId,
  insurance,
  other,
}

/// Документ внутри Identity. Без id — редактируется по индексу списка.
/// [label] — кастомное отображаемое имя (для other и уточнений).
@Freezed(toStringOverride: false)
abstract class IdentityDocument with _$IdentityDocument {
  const IdentityDocument._();

  const factory IdentityDocument({
    @Default(DocumentType.other) DocumentType type,
    @Default('') String label,
    required Sensitive<String> number,
    @Default('') String issuedBy,
    DateTime? expiresAt,
  }) = _IdentityDocument;

  @override
  String toString() => 'IdentityDocument(type: $type)';
}
