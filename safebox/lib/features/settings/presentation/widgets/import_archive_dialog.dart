import 'package:desktop_drop/desktop_drop.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/domain/entities/vault_entity_type.dart';
import 'package:safebox/features/settings/application/encrypted_archive_import_controller.dart';
import 'package:safebox/features/settings/application/entity_labels.dart';
import 'package:safebox/features/settings/presentation/widgets/import_report.dart';
import 'package:safebox/shared/widgets/app_secure_field.dart';

/// Диалог импорта архива: тип → файл → пароль → отчёт.
class ImportArchiveDialog extends ConsumerStatefulWidget {
  const ImportArchiveDialog({super.key});

  @override
  ConsumerState<ImportArchiveDialog> createState() =>
      _ImportArchiveDialogState();
}

class _ImportArchiveDialogState extends ConsumerState<ImportArchiveDialog> {
  final _password = TextEditingController();
  VaultEntityType _entityType = VaultEntityType.password;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _anotherFile() {
    _password.clear();
    ref.read(encryptedArchiveImportControllerProvider.notifier).reset();
  }

  void _importMore() {
    _password.clear();
    final controller = ref.read(
      encryptedArchiveImportControllerProvider.notifier,
    );
    controller.reset();
    controller.pickFile();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(encryptedArchiveImportControllerProvider);
    final controller = ref.read(
      encryptedArchiveImportControllerProvider.notifier,
    );
    final busy = async.isLoading;
    final state = async.value;
    final typeLocked = busy || state is ArchiveImportSuccess;

    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(context.l10n.importArchiveTitle),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: DropTarget(
            onDragDone: (details) {
              if (!PlatformExtensions.isDesktop) return;
              if (details.files.isEmpty || busy) return;
              controller.dragAndDrop(details.files.first);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<VaultEntityType>(
                  initialValue: _entityType,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: context.l10n.importEntityType,
                  ),
                  onChanged: typeLocked
                      ? null
                      : (v) => setState(() => _entityType = v ?? _entityType),
                  items: [
                    for (final t in VaultEntityType.values)
                      DropdownMenuItem(
                        value: t,
                        child: Text(entityTypeLabel(context.l10n, t)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (busy)
                  const _ImportProgress()
                else
                  switch (state) {
                    ArchiveImportPassword(:final errorKey) => _PasswordStep(
                      text: _password,
                      errorKey: errorKey,
                      onChanged: (_) => ref
                          .read(
                            encryptedArchiveImportControllerProvider.notifier,
                          )
                          .clearError(),
                    ),
                    ArchiveImportSuccess(:final result) => ImportReport(
                      result: result,
                    ),
                    ArchiveImportFailure(:final messageKey) => _FailureText(
                      messageKey: messageKey,
                    ),
                    _ => const _PickView(),
                  },
              ],
            ),
          ),
        ),
        actions: switch (state) {
          ArchiveImportPassword() => [
            TextButton(
              onPressed: busy ? null : _anotherFile,
              child: Text(context.l10n.importArchiveAnotherFile),
            ),
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () => controller.importArchive(_entityType, _password.text),
              child: Text(context.l10n.importArchiveConfirm),
            ),
          ],
          ArchiveImportSuccess() => [
            TextButton(
              onPressed: _importMore,
              child: Text(context.l10n.import_more),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(context.l10n.import_done),
            ),
          ],
          ArchiveImportFailure() => [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: busy ? null : controller.pickFile,
              child: Text(context.l10n.import_retry),
            ),
          ],
          _ => [
            TextButton(
              onPressed: busy ? null : () => Navigator.of(context).pop(),
              child: Text(context.l10n.cancel),
            ),
            FilledButton(
              onPressed: busy ? null : controller.pickFile,
              child: Text(context.l10n.import_pick_file),
            ),
          ],
        },
      ),
    );
  }
}

class _PasswordStep extends StatelessWidget {
  const _PasswordStep({
    required this.text,
    required this.errorKey,
    required this.onChanged,
  });

  final TextEditingController text;
  final String? errorKey;
  final void Function(String) onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final errorText = switch (errorKey) {
      'importArchiveWrongPassword' => context.l10n.importArchiveWrongPassword,
      'importArchiveTypeMismatch' => context.l10n.importArchiveTypeMismatch,
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSecureField(
          controller: text,
          label: context.l10n.importArchivePassword,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
        Text(
          context.l10n.importArchivePasswordHint,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(errorText, style: TextStyle(color: scheme.error)),
          ),
      ],
    );
  }
}

class _ImportProgress extends StatelessWidget {
  const _ImportProgress();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(context.l10n.import_parsing)),
      ],
    );
  }
}

class _PickView extends StatelessWidget {
  const _PickView();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.upload_file_outlined, size: 48, color: scheme.primary),
          const SizedBox(height: 16),
          Text(
            PlatformExtensions.isDesktop
                ? context.l10n.importArchiveDragDrop
                : context.l10n.importArchivePickHint,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _FailureText extends StatelessWidget {
  const _FailureText({required this.messageKey});

  final String messageKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final message = switch (messageKey) {
      'import_empty' => context.l10n.import_empty,
      'importArchiveCorrupt' => context.l10n.importArchiveCorrupt,
      _ => context.l10n.import_failed,
    };
    return Row(
      children: [
        Icon(Icons.error_outline, color: scheme.error),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
      ],
    );
  }
}
