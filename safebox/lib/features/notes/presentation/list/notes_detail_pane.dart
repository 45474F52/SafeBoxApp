import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_controller.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_view_state.dart';
import 'package:safebox/features/notes/presentation/edit/widgets/note_form.dart';
import 'package:safebox/features/share/presentation/share_screen.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

/// Правая панель master-detail: форма заметки без Scaffold и роута.
class NotesDetailPane extends ConsumerStatefulWidget {
  const NotesDetailPane({
    super.key,
    required this.id,
    required this.onClose,
    required this.onDeleted,
  });

  final String? id;
  final VoidCallback onClose;
  final VoidCallback onDeleted;

  @override
  ConsumerState<NotesDetailPane> createState() => _NotesDetailPaneState();
}

class _NotesDetailPaneState extends ConsumerState<NotesDetailPane> {
  void _handleStateChange(NotesEditViewState? prev, NotesEditViewState next) {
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_resolveError(next.errorMessageKey!))),
      );
      ref.read(notesEditControllerProvider(widget.id).notifier).dismissError();
    }
  }

  String _resolveError(String key) => switch (key) {
    'noteNotFound' => context.l10n.noteNotFound,
    'noteLoadFailed' => context.l10n.noteLoadFailed,
    'noteSaveFailed' => context.l10n.noteSaveFailed,
    'noteDeleteFailed' => context.l10n.noteDeleteFailed,
    _ => key,
  };

  @override
  Widget build(BuildContext context) {
    ref.listen<NotesEditViewState>(
      notesEditControllerProvider(widget.id),
      _handleStateChange,
    );
    final state = ref.watch(notesEditControllerProvider(widget.id));
    final ctl = ref.read(notesEditControllerProvider(widget.id).notifier);
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final title = state.mode == NotesEditMode.create
        ? context.l10n.notesEditTitleNew
        : (state.draft.title.isNotEmpty
              ? state.draft.title
              : context.l10n.notesEditTitleEdit);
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

              if (state.mode == NotesEditMode.edit) ...[
                IconButton(
                  icon: const Icon(Icons.qr_code),
                  tooltip: context.l10n.shareAction,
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
                                  entityType: 'note',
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
                  tooltip: context.l10n.notesDelete,
                  onPressed: ctl.delete,
                ),
              ],
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.close,
                onPressed: widget.onClose,
              ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1),
        Expanded(
          child: CenteredFormLayout(
            child: NoteForm(state: state, controller: ctl),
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
                  : Text(context.l10n.notesSave),
            ),
          ),
        ),
      ],
    );
  }
}
