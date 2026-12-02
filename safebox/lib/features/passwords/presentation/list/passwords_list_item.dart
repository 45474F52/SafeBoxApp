import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/core/utils/clipboard_policy.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/shared/widgets/app_strength_indicator.dart';

const double kPasswordRowExtent = _rowContentHeight + 8;

const double _rowContentHeight = 80;
const double _avatarRadius = 20;
const double _tagsLineHeight = 20;
const SizedBox _tagsGap = SizedBox(height: 4);
const EdgeInsets _rowMargin = EdgeInsets.symmetric(vertical: 4);
const EdgeInsets _rowPadding = EdgeInsets.symmetric(horizontal: 16);
const BorderRadius _rowRadius = BorderRadius.all(Radius.circular(12));
const SizedBox _hGap = SizedBox(width: 12);
const SizedBox _vGap = SizedBox(height: 2);

class PasswordsListItem extends ConsumerWidget {
  const PasswordsListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final PasswordItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final title = _displayTitle();
    final subtitle = item.login.isNotEmpty && item.login != title
        ? item.login
        : '';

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
                _Avatar(initial: _initial()),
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
    if (item.title.isNotEmpty) return item.title;
    if (item.url.isNotEmpty) return _domainOf(item.url);
    return item.login;
  }

  String _domainOf(String url) {
    try {
      final host = Uri.parse(url).host;
      return host.isEmpty ? url : host;
    } catch (_) {
      return url;
    }
  }

  String _initial() {
    final source = item.title.isNotEmpty ? item.title : item.login;
    if (source.isEmpty) return '?';
    return String.fromCharCode(source.runes.first).toUpperCase();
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
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(strings.passwordsCopyLogin),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.login.isEmpty) return;
                final text = strings.copied;
                await ref.read(clipboardServiceProvider).copy(
                  item.login,
                  autoClear: ClipboardPolicy.identifierTtl,
                );
                messenger.showSnackBar(SnackBar(content: Text(text)));
              },
            ),
            ListTile(
              leading: const Icon(Icons.key),
              title: Text(strings.passwordsCopyPassword),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.password.value.isEmpty) return;
                final text = strings.passwordCopied;
                await ref.read(clipboardServiceProvider).copy(
                  item.password.value,
                  autoClear: ClipboardPolicy.secretTtl,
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
              title: Text(strings.passwordsDelete),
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

  final PasswordItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasTotp = item.totpSeed != null && item.totpSeed!.value.isNotEmpty;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (item.favorite) ...[
          Icon(Icons.star, size: 16, color: scheme.tertiary),
          const SizedBox(width: 8),
        ],
        if (hasTotp) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'TOTP',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: scheme.onTertiaryContainer,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
        AppStrengthIndicator(score: item.strengthScore),
      ],
    );
  }
}
