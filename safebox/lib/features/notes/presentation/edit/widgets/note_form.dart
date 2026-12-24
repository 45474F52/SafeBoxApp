import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/sensitive.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_controller.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_view_state.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/tags_field.dart';

class NoteForm extends ConsumerStatefulWidget {
  const NoteForm({super.key, required this.state, required this.controller});

  final NotesEditViewState state;
  final NotesEditController controller;

  @override
  ConsumerState<NoteForm> createState() => _NoteFormState();
}

class _NoteFormState extends ConsumerState<NoteForm> {
  late final TextEditingController _titleCtl;
  late final TextEditingController _contentCtl;

  @override
  void initState() {
    super.initState();
    final d = widget.state.draft;
    _titleCtl = TextEditingController(text: d.title);
    _contentCtl = TextEditingController(text: d.content.value);
  }

  @override
  void dispose() {
    _titleCtl.dispose();
    _contentCtl.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant NoteForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    final d = widget.state.draft;
    _sync(_titleCtl, d.title);
    _sync(_contentCtl, d.content.value);
  }

  @override
  Widget build(BuildContext context) {
    final errors = widget.state.errors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _titleCtl,
            label: context.l10n.notesFieldTitle,
            textInputAction: TextInputAction.next,
            autofocus: widget.state.mode == NotesEditMode.create,
            errorText: errors[NoteEditField.title] != null
                ? context.l10n.validationRequired
                : null,
            onChanged: (value) {
              widget.controller.setTitle(value);
              widget.controller.clearError(NoteEditField.title);
            },
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 200),
            child: TextField(
              controller: _contentCtl,
              maxLines: null,
              expands: false,
              textAlignVertical: TextAlignVertical.top,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              // Полная SecureField-политика для секретного контента.
              enableSuggestions: false,
              autocorrect: false,
              enableIMEPersonalizedLearning: false,
              autofillHints: const [],
              smartDashesType: SmartDashesType.disabled,
              smartQuotesType: SmartQuotesType.disabled,
              decoration: InputDecoration(
                labelText: context.l10n.notesFieldContent,
                alignLabelWithHint: true,
              ),
              onChanged: (value) {
                widget.controller.setContent(Sensitive(value));
              },
            ),
          ),
          const SizedBox(height: 16),
          TagsField(
            tags: widget.state.draft.tags,
            onAdd: widget.controller.addTag,
            onRemove: widget.controller.removeTag,
            addLabel: context.l10n.notesFieldTag,
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: Text(context.l10n.notesFieldFavorite),
            value: widget.state.draft.favorite,
            onChanged: (_) => widget.controller.toggleFavorite(),
            contentPadding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }

  void _sync(TextEditingController ctl, String value) {
    if (ctl.text == value) return;
    ctl.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }
}
