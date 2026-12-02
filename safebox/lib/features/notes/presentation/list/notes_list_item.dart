import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/secure_note.dart';

const double kNoteRowExtent = _rowContentHeight + 8;
const double _rowContentHeight = 88;
const double _avatarRadius = 20;
const double _tagsLineHeight = 20;

const SizedBox _tagsGap = SizedBox(height: 4);
const EdgeInsets _rowMargin = EdgeInsets.symmetric(vertical: 4);
const EdgeInsets _rowPadding = EdgeInsets.symmetric(horizontal: 16);
const BorderRadius _rowRadius = BorderRadius.all(Radius.circular(12));
const SizedBox _hGap = SizedBox(width: 12);
const SizedBox _vGap = SizedBox(height: 2);

class NotesListItem extends ConsumerWidget {
  const NotesListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final SecureNote item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final title = _displayTitle();
    final preview = _preview();

    return Card(
      margin: _rowMargin,
      color: isSelected
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      child: InkWell(
        borderRadius: _rowRadius,
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: () => _showContextMenu(context, ref, strings),
        child: Container(
          height: _rowContentHeight,
          padding: _rowPadding,
          alignment: Alignment.center,
          child: Row(
            children: [
              if (isSelectionMode)
                SizedBox(
                  width: _avatarRadius * 2,
                  child: Center(
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (_) => onTap(),
                    ),
                  ),
                )
              else
                _Avatar(initial: _initial(title)),
              _hGap,
              Expanded(
                child: _Titles(title: title, preview: preview, tags: item.tags),
              ),
              _hGap,
              _Badges(item: item),
            ],
          ),
        ),
      ),
    );
  }

  String _displayTitle() {
    if (item.title.isNotEmpty) return item.title;
    return item.id;
  }

  /// Превью контента. Значение берётся из расшифрованного `Sensitive.value`,
  /// но нигде не логируется и не попадает в `toString`.
  String _preview() {
    final raw = item.content.value;
    if (raw.isEmpty) return '';

    // Схлопываем переносы строк в пробелы, чтобы превью было в одну «ленту».
    final collapsed = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    return collapsed;
  }

  String _initial(String title) {
    if (title.isEmpty) return '?';
    return String.fromCharCode(title.runes.first).toUpperCase();
  }

  void _showContextMenu(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations strings,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(strings.notesDelete),
              onTap: () {
                Navigator.of(ctx).pop();
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return CircleAvatar(
      radius: _avatarRadius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      child: Icon(Icons.description, size: 20),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles({
    required this.title,
    required this.preview,
    required this.tags,
  });

  final String title;
  final String preview;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleMedium,
        ),
        if (preview.isNotEmpty) ...[
          _vGap,
          Text(
            preview,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (tags.isNotEmpty) ...[_tagsGap, _TagsLine(tags: tags)],
      ],
    );
  }
}

class _TagsLine extends StatelessWidget {
  const _TagsLine({required this.tags});

  final List<String> tags;

  static const _maxVisible = 3;

  @override
  Widget build(BuildContext context) {
    final visible = tags.take(_maxVisible).toList(growable: false);
    final extra = tags.length - visible.length;

    return SizedBox(
      height: _tagsLineHeight,
      width: double.infinity,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: double.infinity,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final tag in visible) ...[
                _TagChip(label: tag),
                const SizedBox(width: 4),
              ],
              if (extra > 0) _TagChip(label: '+$extra'),
            ],
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: scheme.onSecondaryContainer),
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.item});

  final SecureNote item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (!item.favorite) return const SizedBox.shrink();

    return Icon(Icons.star, size: 16, color: scheme.tertiary);
  }
}
