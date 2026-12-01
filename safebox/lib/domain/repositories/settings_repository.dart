import 'package:riverpod/riverpod.dart';
import 'package:safebox/data/repositories/vault_participant.dart';
import 'package:safebox/domain/entities/app_settings.dart';

/// Настройки не шифруются vault-ключом и живут отдельно от vault-данных.
abstract interface class SettingsRepository implements VaultParticipant {
  /// Текущие настройки; при отсутствии — дефолты AppSettings.
  Future<AppSettings> get();

  /// Сохранить целиком (контроллер делает copyWith).
  Future<void> save(AppSettings settings);

  /// Сброс к дефолтам.
  Future<void> reset();
}

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => throw UnimplementedError(
    'SettingsRepository: нужен override в app/providers',
  ),
);
