import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/identity_document.dart';

part 'identity_document_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class IdentityDocumentDto {
  const IdentityDocumentDto({
    this.type,
    this.label,
    required this.number,
    this.issuedBy,
    this.expiresAt,
  });

  factory IdentityDocumentDto.fromJson(Map<String, dynamic> json) =>
      _$IdentityDocumentDtoFromJson(json);

  final String? type;
  final String? label;
  final String number;
  final String? issuedBy;
  final String? expiresAt;

  Map<String, dynamic> toJson() => _$IdentityDocumentDtoToJson(this);
}

abstract final class IdentityDocumentMapper {
  static IdentityDocument toEntity(IdentityDocumentDto dto) => IdentityDocument(
    type: DtoUtils.enumOr(DocumentType.values, dto.type, DocumentType.other),
    label: dto.label ?? '',
    number: Sensitive(dto.number),
    issuedBy: dto.issuedBy ?? '',
    expiresAt: DtoUtils.dateOrNull(dto.expiresAt),
  );

  static IdentityDocumentDto fromEntity(IdentityDocument doc) =>
      IdentityDocumentDto(
        type: doc.type.name,
        label: doc.label,
        number: doc.number.value,
        issuedBy: doc.issuedBy,
        expiresAt: DtoUtils.encodeDateOrNull(doc.expiresAt),
      );
}
