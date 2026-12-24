import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/app_spacing.dart';

class TagsField extends StatefulWidget {
  const TagsField({
    super.key,
    required this.tags,
    required this.onAdd,
    required this.onRemove,
    required this.addLabel,
  });
  final List<String> tags;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;
  final String addLabel;

  @override
  State<TagsField> createState() => _TagsFieldState();
}

class _TagsFieldState extends State<TagsField> {
  final _ctl = TextEditingController();

  @override
  void dispose() {
    _ctl.dispose();
    super.dispose();
  }

  void _submit() {
    final v = _ctl.text.trim();
    if (v.isEmpty) return;
    widget.onAdd(v);
    _ctl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final t in widget.tags)
              Chip(label: Text(t), onDeleted: () => widget.onRemove(t)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _ctl,
                decoration: InputDecoration(
                  labelText: widget.addLabel,
                  isDense: true,
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Semantics(
              button: true,
              label: context.l10n.addTag,
              child: IconButton(
                icon: const Icon(Icons.add),
                tooltip: context.l10n.addTag,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
