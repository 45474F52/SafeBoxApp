import 'package:freezed_annotation/freezed_annotation.dart';

part 'address.freezed.dart';

/// Структурированный адрес (autofill заполняет поля раздельно).
@freezed
abstract class Address with _$Address {
  const factory Address({
    @Default('') String country,
    @Default('') String region,
    @Default('') String city,
    @Default('') String street,
    @Default('') String postalCode,
  }) = _Address;
}
