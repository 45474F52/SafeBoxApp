import 'package:safebox/app/l10n/app_localizations.dart';

/// Константы messageKey — опечатка ловится компилятором, не AAD-сюрпризом.
/// Новый ключ: константа здесь + ARB + ветка в resolveUndoTexts.
abstract final class UndoMessageKeys {
  static const passwordDeleted = 'undo.passwordDeleted';
  static const passwordsDeleted = 'undo.passwordsDeleted';
  static const cardDeleted = 'undo.cardDeleted';
  static const cardsDeleted = 'undo.cardsDeleted';
  static const noteDeleted = 'undo.noteDeleted';
  static const notesDeleted = 'undo.notesDeleted';
  static const identityDeleted = 'undo.identityDeleted';
  static const identitiesDeleted = 'undo.identitiesDeleted';
  static const otpDeleted = 'undo.otpDeleted';
  static const otpsDeleted = 'undo.otpsDeleted';
}

typedef UndoTexts = ({String message, String commitLabel});

/// messageKey → строки. Контроллер l10n не резолвит — только виджет.
/// [count] — размер пачки для bulk-ключей (плюрализация в ARB).
UndoTexts resolveUndoTexts(
  AppLocalizations strings,
  String messageKey, {
  int count = 1,
}) {
  final commitLabel = strings.undoDeleteNow;
  return switch (messageKey) {
    UndoMessageKeys.passwordDeleted => (
      message: strings.undoPasswordDeleted,
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.passwordsDeleted => (
      message: strings.undoPasswordsDeleted(count),
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.cardDeleted => (
      message: strings.undoCardDeleted,
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.cardsDeleted => (
      message: strings.undoCardsDeleted(count),
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.noteDeleted => (
      message: strings.undoNoteDeleted,
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.notesDeleted => (
      message: strings.undoNotesDeleted(count),
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.identityDeleted => (
      message: strings.undoIdentityDeleted,
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.identitiesDeleted => (
      message: strings.undoIdentitiesDeleted(count),
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.otpDeleted => (
      message: strings.undoOtpDeleted,
      commitLabel: commitLabel,
    ),
    UndoMessageKeys.otpsDeleted => (
      message: strings.undoOtpsDeleted(count),
      commitLabel: commitLabel,
    ),
    // Неизвестный ключ — ошибка разработчика; показываем нейтральный текст.
    _ => (
      message: strings.undoGenericMessage,
      commitLabel: strings.undoApplyNow,
    ),
  };
}
