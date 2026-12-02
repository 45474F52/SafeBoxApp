import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/services/clipboard_service.dart';
import 'package:safebox/domain/entities/otp_account.dart';
import 'package:safebox/features/otp/application/otp_code_generator.dart';
import 'package:safebox/features/otp/presentation/list/widgets/otp_list_display.dart';

const double kOtpRowExtent = _rowContentHeight + 8;
const double _rowContentHeight = 80;
const double _avatarRadius = 20;
const double _tagsLineHeight = 20;
const SizedBox _tagsGap = SizedBox(height: 4);
const EdgeInsets _rowMargin = EdgeInsets.symmetric(vertical: 4);
const EdgeInsets _rowPadding = EdgeInsets.symmetric(horizontal: 16);
const BorderRadius _rowRadius = BorderRadius.all(Radius.circular(12));
const SizedBox _hGap = SizedBox(width: 12);
const SizedBox _vGap = SizedBox(height: 2);

class OtpListItem extends ConsumerWidget {
  const OtpListItem({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDelete,
    required this.onLongPress,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final OtpAccount item;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onLongPress;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final title = _displayTitle();
    final subtitle = item.account.isNotEmpty && item.account != title
        ? item.account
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
                  favorite: item.favorite,
                ),
              ),
              _hGap,
              OtpCodeDisplay(account: item),
            ],
          ),
        ),
      ),
    );
  }

  String _displayTitle() {
    if (item.issuer.isNotEmpty) return item.issuer;
    if (item.account.isNotEmpty) return item.account;
    return item.id;
  }

  String _initial() {
    final source = item.issuer.isNotEmpty ? item.issuer : item.account;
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
              leading: const Icon(Icons.security),
              title: Text(strings.otpCopyCode),
              onTap: () async {
                Navigator.of(ctx).pop();
                final code = OtpCodeGenerator.generate(item);
                if (code == null) return;
                final left = OtpCodeGenerator.remainingSeconds(
                  item.periodSeconds,
                );
                await ref
                    .read(clipboardServiceProvider)
                    .copy(code, autoClear: Duration(seconds: left));
                messenger.showSnackBar(
                  SnackBar(content: Text(strings.otpCopied)),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(strings.otpCopyAccount),
              onTap: () async {
                Navigator.of(ctx).pop();
                if (item.account.isEmpty) return;
                await ref.read(clipboardServiceProvider).copy(item.account);
                messenger.showSnackBar(SnackBar(content: Text(strings.copied)));
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Theme.of(ctx).colorScheme.error,
              ),
              title: Text(strings.otpDelete),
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
    required this.favorite,
  });

  final String title;
  final String subtitle;
  final List<String> tags;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (favorite) ...[
              const SizedBox(width: 4),
              Icon(Icons.star, size: 16, color: theme.colorScheme.tertiary),
            ],
          ],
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
