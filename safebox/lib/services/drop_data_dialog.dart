import 'package:flutter/material.dart';
import 'package:safebox/l10n/app_localizations.dart';
import 'package:safebox/services/helpers/snackbar_provider.dart';

Future<T?> dropDataDialogConfirmation<T>(
  BuildContext context,
  AppLocalizations strings,
  {
    required Future<void> Function() onOk,
  }
) => showDialog<T>(
  context: context,
  builder: (context) => AlertDialog(
    title: Text(strings.clearAllQuestion),
    content: Text(strings.clearAllQuestionDescription),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(strings.cancel),
      ),
      TextButton(
        onPressed: () async {
          Navigator.pop(context);
          await onOk();
          if (context.mounted) {
            SnackBarProvider.showSuccess(context, strings.allDataCleared);
          }
        },
        child: Text(strings.clear, style: TextStyle(color: Colors.red)),
      ),
    ],
  ),
);
