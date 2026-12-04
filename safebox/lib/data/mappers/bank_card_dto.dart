import 'package:json_annotation/json_annotation.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/data/mappers/dto_utils.dart';
import 'package:safebox/domain/entities/bank_card.dart';
import 'package:safebox/domain/sync/vector_clock.dart';

part 'bank_card_dto.g.dart';

@JsonSerializable(explicitToJson: true, includeIfNull: false)
final class BankCardDto {
  const BankCardDto({
    required this.id,
    required this.number,
    this.cvv,
    required this.expiryMonth,
    required this.expiryYear,
    this.holderName,
    this.bank,
    this.notes,
    this.tags,
    this.favorite,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.vectorClock,
  });

  factory BankCardDto.fromJson(Map<String, dynamic> json) =>
      _$BankCardDtoFromJson(json);

  final String id;
  final String number;
  final String? cvv;
  final int expiryMonth;
  final int expiryYear;
  final String? holderName;
  final String? bank;
  final String? notes;
  final List<String>? tags;
  final bool? favorite;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final Map<String, int>? vectorClock;

  Map<String, dynamic> toJson() => _$BankCardDtoToJson(this);
}

abstract final class BankCardMapper {
  static BankCard toEntity(BankCardDto dto) => BankCard(
    id: dto.id,
    number: Sensitive(dto.number),
    cvv: dto.cvv == null ? null : Sensitive(dto.cvv!),
    expiryMonth: dto.expiryMonth,
    expiryYear: dto.expiryYear,
    holderName: dto.holderName ?? '',
    bank: dto.bank ?? '',
    notes: dto.notes == null ? null : Sensitive(dto.notes!),
    tags: dto.tags ?? const [],
    favorite: dto.favorite ?? false,
    createdAt: DtoUtils.requiredDate(dto.createdAt),
    updatedAt: DtoUtils.requiredDate(dto.updatedAt),
    deletedAt: DtoUtils.dateOrNull(dto.deletedAt),
    vectorClock: VectorClock.sanitize(dto.vectorClock),
  );

  static BankCardDto fromEntity(BankCard item) => BankCardDto(
    id: item.id,
    number: item.number.value,
    cvv: item.cvv?.value,
    expiryMonth: item.expiryMonth,
    expiryYear: item.expiryYear,
    holderName: item.holderName,
    bank: item.bank,
    notes: item.notes?.value,
    tags: item.tags,
    favorite: item.favorite,
    createdAt: DtoUtils.encodeDate(item.createdAt),
    updatedAt: DtoUtils.encodeDate(item.updatedAt),
    deletedAt: DtoUtils.encodeDateOrNull(item.deletedAt),
    vectorClock: item.vectorClock,
  );
}
