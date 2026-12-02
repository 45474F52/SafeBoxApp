import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/entities/identity.dart';

const double kIdentityRowExtent = 88;
const double _avatarRadius = 20;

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
  final VoidCallback onTap, onDelete, onLongPress;
  final bool isSelected, isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final title = _fullName();
    final subtitle = item.email.isNotEmpty
        ? item.email
        : (item.phone.isNotEmpty ? item.phone : '');

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: isSelected
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: () => _showContextMenu(context, strings),
        child: Container(
          height: 80,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Row(
            children: [
              if (isSelectionMode)
                SizedBox(
                  width: 40,
                  child: Center(
                    child: Checkbox(
                      value: isSelected,
                      onChanged: (_) => onTap(),
                    ),
                  ),
                )
              else
                CircleAvatar(
                  radius: _avatarRadius,
                  child: Text(_initial(title)),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: _Titles(
                  title: title,
                  subtitle: subtitle,
                  tags: item.tags,
                ),
              ),
              const SizedBox(width: 12),
              if (item.favorite)
                Icon(
                  Icons.star,
                  size: 16,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _fullName() {
    final parts = <String>[
      if (item.lastName.isNotEmpty) item.lastName,
      if (item.firstName.isNotEmpty) item.firstName,
      if (item.middleName.isNotEmpty) item.middleName,
    ];
    return parts.join(' ').trim().isNotEmpty ? parts.join(' ').trim() : item.id;
  }

  String _initial(String name) => name.isNotEmpty
      ? String.fromCharCode(name.runes.first).toUpperCase()
      : '?';

  void _showContextMenu(BuildContext context, AppLocalizations strings) {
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

class _Titles extends StatelessWidget {
  const _Titles({
    required this.title,
    required this.subtitle,
    required this.tags,
  });
  final String title, subtitle;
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
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: tags
                .take(2)
                .map(
                  (t) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      t,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ],
    );
  }
}
