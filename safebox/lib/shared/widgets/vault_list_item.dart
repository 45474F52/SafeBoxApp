import 'package:material_ui/material_ui.dart';

/// Единая геометрия строки списка ваулта (все 5 фич).
const double kVaultRowExtent = _rowContentHeight + 8;
const double _rowContentHeight = 80;
const double _avatarRadius = 20;
const double _tagsLineHeight = 20;
const SizedBox _tagsGap = SizedBox(height: 4);
const SizedBox _hGap = SizedBox(width: 12);
const SizedBox _vGap = SizedBox(height: 2);
const EdgeInsets _rowMargin = EdgeInsets.symmetric(vertical: 4);
const EdgeInsets _rowPadding = EdgeInsets.symmetric(
  horizontal: 16,
  vertical: 8,
);
const BorderRadius _rowRadius = BorderRadius.all(Radius.circular(12));

/// Каркас строки: селекция/аватар слева, тайтлы в центре, трейлинг справа.
class VaultListItemFrame extends StatelessWidget {
  const VaultListItemFrame({
    super.key,
    required this.onTap,
    required this.onLongPress,
    required this.leading,
    required this.title,
    this.trailing,
    this.onSecondaryTap,
    this.isSelected = false,
    this.isSelectionMode = false,
  });

  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback? onSecondaryTap;
  final Widget leading;
  final Widget title;
  final Widget? trailing;
  final bool isSelected;
  final bool isSelectionMode;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: _rowMargin,
      color: isSelected
          ? Theme.of(context).colorScheme.secondaryContainer
          : null,
      child: InkWell(
        borderRadius: _rowRadius,
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: _rowContentHeight),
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
                leading,
              _hGap,
              Expanded(child: title),
              if (trailing != null) ...[_hGap, trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Аватар: буква (initial) или иконка.
class VaultAvatar extends StatelessWidget {
  const VaultAvatar({super.key, this.initial, this.icon});
  final String? initial;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: _avatarRadius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      child: icon != null ? Icon(icon, size: 20) : Text(initial ?? '?'),
    );
  }
}

/// Заголовок + подзаголовок + теги. [titleTrailing] — напр. звезда у заметок/OTP.
class VaultTitles extends StatelessWidget {
  const VaultTitles({
    super.key,
    required this.title,
    required this.tags,
    this.subtitle = '',
    this.titleTrailing,
  });
  final String title;
  final String subtitle;
  final List<String> tags;
  final Widget? titleTrailing;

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
            if (titleTrailing != null) ...[
              const SizedBox(width: 4),
              titleTrailing!,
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
        if (tags.isNotEmpty) ...[_tagsGap, VaultTagsLine(tags: tags)],
      ],
    );
  }
}

/// Линия тегов: до 3 видимых + «+N».
class VaultTagsLine extends StatelessWidget {
  const VaultTagsLine({super.key, required this.tags});
  final List<String> tags;
  static const _maxVisible = 3;

  @override
  Widget build(BuildContext context) {
    final visible = tags.take(_maxVisible).toList(growable: false);
    final extra = tags.length - visible.length;
    final height = MediaQuery.textScalerOf(context).scale(_tagsLineHeight);
    return SizedBox(
      height: height,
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

/// Первая заглавная буква для аватара.
String vaultInitial(String source) {
  if (source.isEmpty) return '?';
  return String.fromCharCode(source.runes.first).toUpperCase();
}
