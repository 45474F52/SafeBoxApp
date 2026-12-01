// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'identity_document_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IdentityDocumentDto _$IdentityDocumentDtoFromJson(Map<String, dynamic> json) =>
    IdentityDocumentDto(
      type: json['type'] as String?,
      label: json['label'] as String?,
      number: json['number'] as String,
      issuedBy: json['issuedBy'] as String?,
      expiresAt: json['expiresAt'] as String?,
    );

Map<String, dynamic> _$IdentityDocumentDtoToJson(
  IdentityDocumentDto instance,
) => <String, dynamic>{
  'type': ?instance.type,
  'label': ?instance.label,
  'number': instance.number,
  'issuedBy': ?instance.issuedBy,
  'expiresAt': ?instance.expiresAt,
};
