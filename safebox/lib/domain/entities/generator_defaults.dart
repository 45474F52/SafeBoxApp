import 'package:freezed_annotation/freezed_annotation.dart';

part 'generator_defaults.freezed.dart';

@freezed
abstract class GeneratorDefaults with _$GeneratorDefaults {
  @Assert('length >= 4 && length <= 128')
  const factory GeneratorDefaults({
    @Default(20) int length,
    @Default(true) bool lowercase,
    @Default(true) bool uppercase,
    @Default(true) bool digits,
    @Default(true) bool symbols,
    @Default(false) bool excludeSimilar,
    @Default(false) bool excludeAmbiguous,
  }) = _GeneratorDefaults;
}
