import 'package:safebox/app/l10n/app_localizations.dart';

/// Константы messageKey — опечатка ловится компилятором, не AAD-сюрпризом.
/// Новый ключ: константа здесь + ARB + ветка в resolveUndoTexts.
abstract final class UndoMessageKeys {
  static const passwordDeleted = 'undo.passwordDeleted';
  static const passwordsDeleted = 'undo.passwordsDeleted';
}

typedef UndoTexts = ({String message, String commitLabel});

/// messageKey → строки. Контроллер l10n не резолвит — только виджет.
UndoTexts resolveUndoTexts(AppLocalizations strings, String messageKey) {
  return switch (messageKey) {
    UndoMessageKeys.passwordDeleted => (
      message: strings.undoPasswordDeleted,
      commitLabel: strings.undoDeleteNow,
    ),
    // Неизвестный ключ — ошибка разработчика; показываем нейтральный текст.
    _ => (
      message: strings.undoGenericMessage,
      commitLabel: strings.undoApplyNow,
    ),
  };
}
