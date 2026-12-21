import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/device_icon.dart';
import 'package:safebox/domain/entities/device_icon.dart';

const double _kDialogWidth = 320;
const double _kGridGap = 8;
const double _kIconBox = 40;
const double _kIconSize = 22;
const double _kLabelGap = 6;
const double _kBorder = 2;
const double _kRadius = 12;
const int _kColumns = 4;

class DeviceIconDialog extends StatelessWidget {
  const DeviceIconDialog({super.key, required this.initial});

  final DeviceIcon initial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(context.l10n.settingsDeviceIcon),
      content: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _kDialogWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.settingsDeviceIconHint,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final itemWidth =
                      (constraints.maxWidth - (_kColumns - 1) * _kGridGap) /
                      _kColumns;
                  return Wrap(
                    spacing: _kGridGap,
                    runSpacing: _kGridGap,
                    children: [
                      for (final icon in DeviceIcon.values)
                        SizedBox(
                          width: itemWidth,
                          child: _IconCell(
                            icon: icon,
                            selected: icon == initial,
                            onTap: () => Navigator.of(context).pop(icon),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel),
        ),
      ],
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final DeviceIcon icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final label = icon.label(context.l10n);

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Tooltip(
        message: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(_kRadius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: _kIconBox,
                  height: _kIconBox,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    border: Border.all(
                      color: selected ? scheme.primary : Colors.transparent,
                      width: _kBorder,
                    ),
                  ),
                  child: Icon(
                    icon.icon,
                    size: _kIconSize,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: _kLabelGap),
                Text(
                  label,
                  style: theme.textTheme.labelSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
