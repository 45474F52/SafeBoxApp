import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/providers/crypto_providers.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/generator_defaults.dart';
import 'package:safebox/domain/entities/generator_result.dart';
import 'package:safebox/domain/entities/passphrase_defaults.dart';
import 'package:safebox/domain/repositories/settings_repository.dart';
import 'package:safebox/features/generator/domain/passphrase_generator.dart';
import 'package:safebox/features/generator/domain/password_generator.dart';
import 'package:safebox/features/generator/presentation/generator_view_state.dart';

final generatorControllerProvider =
    NotifierProvider<GeneratorController, GeneratorViewState>(
      GeneratorController.new,
    );

final class GeneratorController extends Notifier<GeneratorViewState> {
  late final PasswordGenerator _generator;
  late final PassphraseGenerator _passphraseGenerator;

  @override
  GeneratorViewState build() {
    final rng = ref.read(randomServiceProvider);
    _generator = PasswordGenerator(rng);
    _passphraseGenerator = PassphraseGenerator(rng);
    Future.microtask(_init);
    return const GeneratorViewState();
  }

  Future<void> _init() async {
    var settings = state.settings;
    var passphrase = state.passphrase;
    try {
      final stored = await ref.read(settingsRepositoryProvider).get();
      settings = stored.generatorDefaults;
      passphrase = stored.passphraseDefaults;
    } catch (_) {}
    state = state.copyWith(settings: settings, passphrase: passphrase);
    regenerate();
  }

  void setMode(GeneratorMode mode) {
    if (mode == state.mode) return;
    state = state.copyWith(mode: mode);
    regenerate();
  }

  // --- режим «Пароль» ---
  void setLength(int v) => _update((s) => s.copyWith(length: v.clamp(4, 128)));
  void setLowercase(bool v) => _update((s) => s.copyWith(lowercase: v));
  void setUppercase(bool v) => _update((s) => s.copyWith(uppercase: v));
  void setDigits(bool v) => _update((s) => s.copyWith(digits: v));
  void setSymbols(bool v) => _update((s) => s.copyWith(symbols: v));
  void setExcludeSimilar(bool v) =>
      _update((s) => s.copyWith(excludeSimilar: v));
  void setExcludeAmbiguous(bool v) =>
      _update((s) => s.copyWith(excludeAmbiguous: v));

  // --- режим «Парольная фраза» ---
  void setWordCount(int v) => _updatePassphrase(
    (p) => p.copyWith(
      wordCount: v.clamp(
        PassphraseGenerator.minWords,
        PassphraseGenerator.maxWords,
      ),
    ),
  );
  void setSeparator(String v) =>
      _updatePassphrase((p) => p.copyWith(separator: v));
  void setCapitalize(bool v) =>
      _updatePassphrase((p) => p.copyWith(capitalize: v));
  void setAddNumber(bool v) =>
      _updatePassphrase((p) => p.copyWith(addNumber: v));

  void regenerate() {
    final result = _tryGenerate();
    state = state.copyWith(preview: result.value, hasError: result.hasError);
  }

  GeneratorResult? buildResult() {
    if (state.hasError || state.preview.isEmpty) return null;
    final p = state.passphrase;
    return GeneratorResult(
      value: Sensitive(state.preview),
      passphraseEntropyBits: state.mode == GeneratorMode.passphrase
          ? PassphraseGenerator.entropyBits(
              wordCount: p.wordCount,
              addNumber: p.addNumber,
            )
          : null,
    );
  }

  Future<void> persistSettings() async {
    try {
      final repo = ref.read(settingsRepositoryProvider);
      final current = await repo.get();
      await repo.save(
        current.copyWith(
          generatorDefaults: state.settings,
          passphraseDefaults: state.passphrase,
        ),
      );
    } catch (_) {}
  }

  void _update(GeneratorDefaults Function(GeneratorDefaults) update) {
    state = state.copyWith(settings: update(state.settings));
    regenerate();
  }

  void _updatePassphrase(
    PassphraseDefaults Function(PassphraseDefaults) update,
  ) {
    state = state.copyWith(passphrase: update(state.passphrase));
    regenerate();
  }

  _GenResult _tryGenerate() {
    try {
      final p = state.passphrase;
      final value = switch (state.mode) {
        GeneratorMode.password => _generator.generate(state.settings),
        GeneratorMode.passphrase =>
          _passphraseGenerator
              .generate(
                wordCount: p.wordCount,
                separator: p.separator,
                capitalize: p.capitalize,
                addNumber: p.addNumber,
              )
              .value,
      };
      return _GenResult(value, false);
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
