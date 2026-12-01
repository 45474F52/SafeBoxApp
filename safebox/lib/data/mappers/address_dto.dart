import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/domain/entities/address.dart';

part 'address_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class AddressDto {
  const AddressDto({
    this.country,
    this.region,
    this.city,
    this.street,
    this.postalCode,
  });

  factory AddressDto.fromJson(Map<String, dynamic> json) =>
      _$AddressDtoFromJson(json);

  final String? country;
  final String? region;
  final String? city;
  final String? street;
  final String? postalCode;

  Map<String, dynamic> toJson() => _$AddressDtoToJson(this);
}

abstract final class AddressMapper {
  static Address toEntity(AddressDto dto) => Address(
    country: dto.country ?? '',
    region: dto.region ?? '',
    city: dto.city ?? '',
    street: dto.street ?? '',
    postalCode: dto.postalCode ?? '',
  );

  static AddressDto fromEntity(Address address) => AddressDto(
    country: address.country,
    region: address.region,
    city: address.city,
    street: address.street,
    postalCode: address.postalCode,
  );
}
