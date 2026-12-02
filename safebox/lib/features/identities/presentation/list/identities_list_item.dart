import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/domain/entities/identity.dart';

const double kIdentityRowExtent = _rowContentHeight + 8;
const double _rowContentHeight = 80;
const double _avatarRadius = 20;
const double _tagsLineHeight = 20;

const SizedBox _tagsGap = SizedBox(height: 4);
const EdgeInsets _rowMargin = EdgeInsets.symmetric(vertical: 4);
const EdgeInsets _rowPadding = EdgeInsets.symmetric(horizontal: 16);
const BorderRadius _rowRadius = BorderRadius.all(Radius.circular(12));
const SizedBox _hGap = SizedBox(width: 12);
const SizedBox _vGap = SizedBox(height: 2);

class IdentitiesListItem extends ConsumerWidget {
  const IdentitiesListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final Identity item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);

    final title = _displayTitle();
    final subtitle = _subtitle();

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
                child: _Titles(
                  title: title,
                  subtitle: subtitle,
                  tags: item.tags,
                ),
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
    final name = _fullName();
    if (name.isNotEmpty) return name;
    if (item.email.isNotEmpty) return item.email;
    return item.id;
  }

  String _subtitle() {
    if (item.email.isNotEmpty) return item.email;
    if (item.phone.isNotEmpty) return item.phone;
    return '';
  }

  String _fullName() {
    final parts = <String>[
      if (item.lastName.isNotEmpty) item.lastName,
      if (item.firstName.isNotEmpty) item.firstName,
      if (item.middleName.isNotEmpty) item.middleName,
    ];
    return parts.join(' ').trim();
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
    final messenger = ScaffoldMessenger.of(context);

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.email.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.alternate_email),
                title: Text(strings.identitiesCopyEmail),
                onTap: () async {
                  Navigator.of(ctx).pop();

                  // Строки захвачены до pop: ctx после pop невалиден.
                  final text = strings.copied;
                  await ref.read(clipboardServiceProvider).copy(
                    item.email,
                    autoClear: ClipboardPolicy.identifierTtl,
                  );

                  messenger.showSnackBar(SnackBar(content: Text(text)));
                },
              ),
            if (item.phone.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: Text(strings.identitiesCopyPhone),
                onTap: () async {
                  Navigator.of(ctx).pop();

                  final text = strings.copied;
                  await ref.read(clipboardServiceProvider).copy(
                    item.phone,
                    autoClear: ClipboardPolicy.identifierTtl,
                  );

                  messenger.showSnackBar(SnackBar(content: Text(text)));
                },
              ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(strings.identitiesDelete),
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
      child: Text(initial),
    );
  }
}

class _Titles extends StatelessWidget {
  const _Titles({
    required this.title,
    required this.subtitle,
    required this.tags,
  });

  final String title;
  final String subtitle;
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
        if (subtitle.isNotEmpty) ...[
          _vGap,
          Text(
            subtitle,
            maxLines: 1,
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

  final Identity item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (!item.favorite) return const SizedBox.shrink();

    return Icon(Icons.star, size: 16, color: scheme.tertiary);
  }
}