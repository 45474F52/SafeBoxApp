import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

class RestoreBackupDialog extends StatefulWidget {
  const RestoreBackupDialog({super.key});

  @override
  State<RestoreBackupDialog> createState() => _RestoreBackupDialogState();
}

class _RestoreBackupDialogState extends State<RestoreBackupDialog> {
  final _controller = TextEditingController();
  String? _filePath;
  String? _fileName;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePickerPlatform.instance.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['sbx'],
    );
    if (result.isNotEmpty && result.first.path != null) {
      setState(() {
        _filePath = result.first.path;
        _fileName = result.first.name;
        _error = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.cloudBackupRestore),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.folder_open),
              label: Text(
                _fileName ?? context.l10n.cloudBackupSelectFile,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 16),
            AppSecureField(
              controller: _controller,
              label: context.l10n.cloudBackupRestorePasswordTitle,
              onChanged: (_) => setState(() => _error = null),
              errorText: _error,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: _filePath == null
              ? null
              : () {
                  if (_controller.text.isEmpty) {
                    setState(
                      () => _error = context.l10n.cloudBackupPasswordRequired,
                    );
                    return;
                  }
                  Navigator.of(context).pop((_filePath!, _controller.text));
                },
          child: Text(context.l10n.commonConfirm),
        ),
      ],
    );
  }
}
