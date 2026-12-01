import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/features/generator/domain/password_generator.dart';
import 'package:safebox/features/generator/presentation/generator_view_state.dart';

final generatorControllerProvider =
    NotifierProvider<GeneratorController, GeneratorViewState>(
      GeneratorController.new,
    );

final class GeneratorController extends Notifier<GeneratorViewState> {
  late final PasswordGenerator _generator;

  @override
  GeneratorViewState build() {
    final rng = ref.read(randomServiceProvider);
    _generator = PasswordGenerator(rng);
    _init();
    return const GeneratorViewState(settings: GeneratorDefaults(), preview: '');
  }

  Future<void> _init() async {
    try {
      final settings = await ref.read(settingsRepositoryProvider).get();
      final initial = settings.generatorDefaults;
      final preview = _tryGenerate(initial);
      state = GeneratorViewState(
        settings: initial,
        preview: preview.value,
        hasError: preview.hasError,
      );
    } catch (_) {
      final preview = _tryGenerate(state.settings);
      state = state.copyWith(
        preview: preview.value,
        hasError: preview.hasError,
      );
    }
  }

  void setLength(int v) => _update((s) => s.copyWith(length: v.clamp(4, 128)));
  void setLowercase(bool v) => _update((s) => s.copyWith(lowercase: v));
  void setUppercase(bool v) => _update((s) => s.copyWith(uppercase: v));
  void setDigits(bool v) => _update((s) => s.copyWith(digits: v));
  void setSymbols(bool v) => _update((s) => s.copyWith(symbols: v));
  void setExcludeSimilar(bool v) =>
      _update((s) => s.copyWith(excludeSimilar: v));
  void setExcludeAmbiguous(bool v) =>
      _update((s) => s.copyWith(excludeAmbiguous: v));

  void regenerate() {
    final preview = _tryGenerate(state.settings);
    state = state.copyWith(preview: preview.value, hasError: preview.hasError);
  }

  Future<void> persistSettings() async {
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final current = await repo.get();
      await repo.save(current.copyWith(generatorDefaults: state.settings));
    } catch (_) {
      // Не блокируем UI
    }
  }

  void _update(GeneratorDefaults Function(GeneratorDefaults) update) {
    final next = update(state.settings);
    final preview = _tryGenerate(next);
    state = state.copyWith(
      settings: next,
      preview: preview.value,
      hasError: preview.hasError,
    );
  }

  _GenResult _tryGenerate(GeneratorDefaults s) {
    try {
      final v = _generator.generate(s);
      return _GenResult(v, false);
    } catch (_) {
      return const _GenResult('', true);
    }
  }
}

final class _GenResult {
  const _GenResult(this.value, this.hasError);
  final String value;
  final bool hasError;
}
