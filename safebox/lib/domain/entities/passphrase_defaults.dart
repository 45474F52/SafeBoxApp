import 'package:freezed_annotation/freezed_annotation.dart';

part 'passphrase_defaults.freezed.dart';

/// Настройки генератора парольных фраз.
@freezed
abstract class PassphraseDefaults with _$PassphraseDefaults {
  const factory PassphraseDefaults({
    @Default(6) int wordCount,
    @Default('-') String separator,
    @Default(true) bool capitalize,
    @Default(true) bool addNumber,
  }) = _PassphraseDefaults;
}
