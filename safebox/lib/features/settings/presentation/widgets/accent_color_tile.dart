import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/theme/accent_color.dart';
import 'package:safebox/domain/entities/app_settings.dart';

const double _kSwatchRing = 42;
const double _kSwatchGap = 8;
const double _kRingStroke = 2;
const int _kColumns = 4;
const double _kGridWidth =
    _kSwatchRing * _kColumns + _kSwatchGap * (_kColumns - 1);
const EdgeInsets _kRingPadding = EdgeInsets.all(4);
const Duration _kAnim = Duration(milliseconds: 180);
const Curve _kCurve = Curves.easeOutCubic;

class AccentColorTile extends StatelessWidget {
  const AccentColorTile({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AppAccentColor selected;
  final ValueChanged<AppAccentColor> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TweenAnimationBuilder<Color?>(
                tween: ColorTween(end: selected.color),
                duration: _kAnim,
                curve: _kCurve,
                builder: (context, color, _) =>
                    Icon(Icons.palette_outlined, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.settingsAccentColor,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      selected.label(context.l10n),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Фиксированная сетка _kColumns колонок: ряды всегда симметричны.
          Center(
            child: SizedBox(
              width: _kGridWidth,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: _kSwatchGap,
                runSpacing: _kSwatchGap,
                children: [
                  for (final accent in AppAccentColor.values)
                    _AccentSwatch(
                      color: accent.color,
                      label: accent.label(context.l10n),
                      selected: accent == selected,
                      onTap: () => onChanged(accent),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSwatch extends StatefulWidget {
  const _AccentSwatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_AccentSwatch> createState() => _AccentSwatchState();
}

class _AccentSwatchState extends State<_AccentSwatch> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onColor =
        ThemeData.estimateBrightnessForColor(widget.color) == Brightness.dark
        ? Colors.white
        : Colors.black87;

    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.label,
      child: Tooltip(
        message: widget.label,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: AnimatedScale(
            scale: widget.selected ? 1.10 : (_hovered ? 1.06 : 1.0),
            duration: _kAnim,
            curve: _kCurve,
            child: AnimatedContainer(
              duration: _kAnim,
              curve: _kCurve,
              width: _kSwatchRing,
              height: _kSwatchRing,
              padding: _kRingPadding,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: widget.selected
                      ? scheme.onSurface
                      : Colors.transparent,
                  width: _kRingStroke,
                ),
              ),
              child: Material(
                color: widget.color,
                shape: const CircleBorder(),
                elevation: widget.selected ? 6 : 0,
                shadowColor: widget.color.withAlpha(150),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  splashColor: onColor.withAlpha(40),
                  highlightColor: onColor.withAlpha(28),
                  onTap: widget.onTap,
                  child: Center(
                    child: AnimatedOpacity(
                      opacity: widget.selected ? 1 : 0,
                      duration: _kAnim,
                      child: Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: onColor,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
