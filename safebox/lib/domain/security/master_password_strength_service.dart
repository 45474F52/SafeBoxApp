import 'package:riverpod/riverpod.dart';
import 'package:safebox/app/providers/security_analysis_providers.dart';
import 'package:safebox/domain/security/master_password_strength.dart';
import 'package:safebox/domain/security/security_patterns_loader.dart';

final masterPasswordStrengthServiceProvider =
    Provider<MasterPasswordStrengthService>(
      (ref) => MasterPasswordStrengthService(
        patternsLoader: ref.watch(securityPatternsLoaderProvider),
      ),
    );

/// Категориальная надёжность мастер-пароля. Только предупреждает, не блокирует.
/// Классы символов — те же regex, что в PasswordsEditController._computeStrength.
/// Паттерны — тот же SecurityPatternsLoader, что в SecurityAnalysisService.
final class MasterPasswordStrengthService {
  const MasterPasswordStrengthService({required this.patternsLoader});

  final SecurityPatternsLoader patternsLoader;

  /// Гарантированные подстроки из задания — даже если ассет не загрузился.
  static const List<String> _builtinSubstrings = [
    '123456',
    'qwerty',
    'password',
  ];

  Future<MasterPasswordStrength> check(String password) async {
    final length = password.length;
    if (length < 8) return MasterPasswordStrength.weak;

    final lower = password.toLowerCase();
    final patterns = await patternsLoader.load();
    if (patterns.exact.contains(lower) ||
        patterns.substring.any(lower.contains) ||
        _builtinSubstrings.any(lower.contains)) {
      return MasterPasswordStrength.weak;
    }

    if (length < 12) {
      // 8–11: со спецсимволом — medium, без — weak.
      return _hasSpecial(password)
          ? MasterPasswordStrength.medium
          : MasterPasswordStrength.weak;
    }

    final classes = _classCount(password);
    if (length >= 16 && classes >= 3) return MasterPasswordStrength.strong;
    if (classes >= 2) return MasterPasswordStrength.medium;
    return MasterPasswordStrength.weak; // 12+ с одним классом.
  }

  static bool _hasSpecial(String p) => RegExp(r'[^A-Za-z0-9]').hasMatch(p);

  static int _classCount(String p) {
    var n = 0;
    if (RegExp(r'[a-z]').hasMatch(p)) n++;
    if (RegExp(r'[A-Z]').hasMatch(p)) n++;
    if (RegExp(r'\d').hasMatch(p)) n++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(p)) n++;
    return n;
  }
}
