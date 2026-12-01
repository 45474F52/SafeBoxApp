import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';

part 'generator_view_state.freezed.dart';

@Freezed()
abstract class GeneratorViewState with _$GeneratorViewState {
  const factory GeneratorViewState({
    required GeneratorDefaults settings,
    @Default('') String preview,
    @Default(false) bool hasError,
    String? errorMessageKey,
  }) = _GeneratorViewState;
}
