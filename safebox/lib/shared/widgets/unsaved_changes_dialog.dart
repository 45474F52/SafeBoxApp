import 'package:material_ui/material_ui.dart';

/// Возвращает выбор пользователя: save / discard / cancel.
enum UnsavedChoice { save, discard, cancel }

Future<UnsavedChoice?> showUnsavedChangesDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String saveLabel,
  required String discardLabel,
  required String cancelLabel,
}) {
  return showDialog<UnsavedChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(UnsavedChoice.cancel),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(UnsavedChoice.discard),
          child: Text(discardLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(UnsavedChoice.save),
          child: Text(saveLabel),
        ),
      ],
    ),
  );
}
