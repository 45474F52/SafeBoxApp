import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/address_dto.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/data/mappers/identity_document_dto.dart';
import 'package:safebox/domain/entities/address.dart';
import 'package:safebox/domain/entities/identity.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'identity_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class IdentityDto {
  const IdentityDto({
    required this.id,
    this.firstName,
    this.lastName,
    this.middleName,
    this.email,
    this.phone,
    this.address,
    this.documents,
    this.notes,
    this.tags,
    this.favorite,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.vectorClock,
  });

  factory IdentityDto.fromJson(Map<String, dynamic> json) =>
      _$IdentityDtoFromJson(json);

  final String id;
  final String? firstName;
  final String? lastName;
  final String? middleName;
  final String? email;
  final String? phone;
  final AddressDto? address;
  final List<IdentityDocumentDto>? documents;
  final String? notes;
  final List<String>? tags;
  final bool? favorite;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final Map<String, int>? vectorClock;

  Map<String, dynamic> toJson() => _$IdentityDtoToJson(this);
}

abstract final class IdentityMapper {
  static Identity toEntity(IdentityDto dto) => Identity(
    id: dto.id,
    firstName: dto.firstName ?? '',
    lastName: dto.lastName ?? '',
    middleName: dto.middleName ?? '',
    email: dto.email ?? '',
    phone: dto.phone ?? '',
    address: dto.address == null
        ? const Address()
        : AddressMapper.toEntity(dto.address!),
    documents:
        dto.documents?.map(IdentityDocumentMapper.toEntity).toList() ??
        const [],
    notes: dto.notes == null ? null : Sensitive(dto.notes!),
    tags: dto.tags ?? const [],
    favorite: dto.favorite ?? false,
    createdAt: DtoUtils.requiredDate(dto.createdAt),
    updatedAt: DtoUtils.requiredDate(dto.updatedAt),
    deletedAt: DtoUtils.dateOrNull(dto.deletedAt),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
  );

  static IdentityDto fromEntity(Identity item) => IdentityDto(
    id: item.id,
    firstName: item.firstName,
    lastName: item.lastName,
    middleName: item.middleName,
    email: item.email,
    phone: item.phone,
    address: AddressMapper.fromEntity(item.address),
    documents: item.documents.map(IdentityDocumentMapper.fromEntity).toList(),
    notes: item.notes?.value,
    tags: item.tags,
    favorite: item.favorite,
    createdAt: DtoUtils.encodeDate(item.createdAt),
    updatedAt: DtoUtils.encodeDate(item.updatedAt),
    deletedAt: DtoUtils.encodeDateOrNull(item.deletedAt),
    vectorClock: item.vectorClock,
  );
}
