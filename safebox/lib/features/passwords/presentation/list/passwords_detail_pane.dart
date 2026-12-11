import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/generator/presentation/generator_dialog.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_controller.dart';
import 'package:safebox/features/passwords/presentation/edit/passwords_edit_view_state.dart';
import 'package:safebox/features/passwords/presentation/edit/widgets/password_form.dart';
import 'package:safebox/features/share/presentation/share_screen.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

/// Правая панель master-detail: форма записи без Scaffold и роута.
class PasswordsDetailPane extends ConsumerStatefulWidget {
  const PasswordsDetailPane({
    super.key,
    required this.id,
    required this.onClose,
    required this.onDeleted,
  });

  /// null = режим создания.
  final String? id;
  final VoidCallback onClose;
  final VoidCallback onDeleted;

  @override
  ConsumerState<PasswordsDetailPane> createState() =>
      _PasswordsDetailPaneState();
}

class _PasswordsDetailPaneState extends ConsumerState<PasswordsDetailPane> {
  void _handleStateChange(
    PasswordsEditViewState? prev,
    PasswordsEditViewState next,
  ) {
    if (!mounted) return;

    if (widget.id == null && next.isSaved && !(prev?.isSaved ?? false)) {
      widget.onClose();
      return;
    }

    if (next.isDeleted && !(prev?.isDeleted ?? false)) {
      widget.onDeleted();
      return;
    }

    if (next.errorMessageKey != null &&
        prev?.errorMessageKey != next.errorMessageKey) {
      final s = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(s, next.errorMessageKey!))),
      );
      ref
          .read(passwordsEditControllerProvider(widget.id).notifier)
          .dismissError();
    }
  }

  String _resolveError(AppLocalizations s, String key) => switch (key) {
    'passwordNotFound' => s.passwordNotFound,
    'passwordLoadFailed' => s.passwordLoadFailed,
    'passwordSaveFailed' => s.passwordSaveFailed,
    'passwordDeleteFailed' => s.passwordDeleteFailed,
    _ => key,
  };

  Future<void> _openGenerator() async {
    final generated = await showGeneratorDialog(
      context,
      initialFromState: ref
          .read(passwordsEditControllerProvider(widget.id))
          .draft
          .password
          .value,
    );
    if (!mounted || generated == null) return;
    ref
        .read(passwordsEditControllerProvider(widget.id).notifier)
        .applyGeneratedPassword(generated);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PasswordsEditViewState>(
      passwordsEditControllerProvider(widget.id),
      _handleStateChange,
    );
    final state = ref.watch(passwordsEditControllerProvider(widget.id));
    final ctl = ref.read(passwordsEditControllerProvider(widget.id).notifier);
    final s = AppLocalizations.of(context);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final title = state.mode == PasswordsEditMode.create
        ? s.passwordsEditTitleNew
        : (state.draft.title.isNotEmpty
              ? state.draft.title
              : s.passwordsEditTitleEdit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              if (state.mode == PasswordsEditMode.edit) ...[
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  tooltip: s.shareAction,
                  onPressed: state.isDirty
                      ? null
                      : () {
                          showDialog(
                            context: context,
                            builder: (ctx) => Dialog(
                              child: SizedBox(
                                width: 800,
                                height: 680,
                                child: ShareScreen(
                                  entityType: 'password',
                                  entityId: widget.id!,
                                ),
                              ),
                            ),
                          );
                        },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Theme.of(context).colorScheme.error,
                  tooltip: s.passwordsDelete,
                  onPressed: ctl.delete,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: s.close,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1),
        Expanded(
          child: CenteredFormLayout(
            child: PasswordForm(
              state: state,
              controller: ctl,
              onOpenGenerator: _openGenerator,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: state.canSave ? ctl.save : null,
              child: state.isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(s.passwordsSave),
            ),
          ),
        ),
      ],
    );
  }
}
