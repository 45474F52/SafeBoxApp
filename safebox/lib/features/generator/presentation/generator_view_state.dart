import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';

part 'generator_view_state.freezed.dart';

enum GeneratorMode { password, passphrase }

@Freezed(toStringOverride: false)
abstract class GeneratorViewState with _$GeneratorViewState {
  const factory GeneratorViewState({
    @Default(GeneratorMode.password) GeneratorMode mode,
    @Default(GeneratorDefaults()) GeneratorDefaults settings,
    @Default(PassphraseDefaults()) PassphraseDefaults passphrase,
    @Default('') String preview,
    @Default(false) bool hasError,
    String? errorMessageKey,
  }) = _GeneratorViewState;

  const GeneratorViewState._();

  @override
  String toString() =>
      'GeneratorViewState(mode: $mode, preview: ***, hasError: $hasError)';
}
