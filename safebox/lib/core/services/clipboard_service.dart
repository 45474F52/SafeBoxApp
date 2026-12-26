import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/domain/entities/clipboard_clear_mode.dart';

/// Единый контракт копирования sensitive-значений (пароли, OTP-коды,
/// мнемоника, карты, shares). Обычные значения (login, email, URL) идут
/// через [Clipboard.setData] напрямую — без таймера и хэш-проверки.
///
/// Реализация живёт в нативе: таймер НЕ зависит от Dart-изолята.
abstract interface class ClipboardService {
  /// Скопировать sensitive-значение.
  /// [ttl] перекрывает глобальную настройку для конкретного вызова
  /// (например, autofill-paste: 1 сек).
  ///
  /// На Android API 33+ устанавливает EXTRA_IS_SENSITIVE = true
  /// (превью в системном чипе/клавиатуре скрывается).
  Future<void> copySensitive(Sensitive<String> text, {Duration? ttl});

  /// Применить глобальные настройки (вызывается SettingsController
  /// при изменении любого из трёх полей).
  Future<void> applyConfig({
    required bool enabled,
    required Duration ttl,
    required ClipboardClearMode mode,
  });

  /// Отменить pending-очистку (используется AccessibilityFiller,
  /// когда пользователь уже вставил значение и скопировал новое).
  Future<void> cancelPendingClear();
}
