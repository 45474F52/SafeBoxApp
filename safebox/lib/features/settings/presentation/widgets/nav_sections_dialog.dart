import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/shared/layout/dialog_tokens.dart';

class NavSectionsDialog extends StatefulWidget {
  const NavSectionsDialog({super.key, required this.initial});

  final List<NavSection> initial;

  @override
  State<NavSectionsDialog> createState() => _NavSectionsDialogState();
}

class _NavSectionsDialogState extends State<NavSectionsDialog> {
  late final List<NavSection> _ordered = [
    ...NavSection.normalizeBottomBar(widget.initial),
  ];

  bool get _canAdd => _ordered.length < NavSection.maxBottomBar;
  bool get _canRemove => _ordered.length > NavSection.minBottomBar;

  void _toggle(NavSection section, bool checked) {
    setState(() {
      if (checked) {
        if (_canAdd && !_ordered.contains(section)) _ordered.add(section);
      } else {
        if (_canRemove) _ordered.remove(section);
      }
    });
  }

  void _onReorderItem(int oldIndex, int newIndex) {
    setState(() {
      final section = _ordered.removeAt(oldIndex);
      _ordered.insert(newIndex, section);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    final hidden = [
      for (final section in NavSection.values)
        if (!_ordered.contains(section)) section,
    ];

    // min(420, 90% экрана): на 360dp диалог = 324dp, названия не обрезаются.
    final screenWidth = MediaQuery.sizeOf(context).width;
    final dialogWidth = math.min(DialogTokens.small, screenWidth * 0.9);
    const horizontalContentPadding = 24.0;
    final contentWidth = dialogWidth - horizontalContentPadding * 2;

    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
      title: Text(l10n.settingsNavPanel),
      content: SizedBox(
        width: contentWidth,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.navPanelDialogHint, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(l10n.navPanelOrderHint, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                l10n.navPanelSelectedCount(
                  _ordered.length,
                  NavSection.maxBottomBar,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              ReorderableListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                buildDefaultDragHandles: false,
                itemCount: _ordered.length,
                onReorderItem: _onReorderItem,
                itemBuilder: (context, index) {
                  final section = _ordered[index];
                  return _SectionRow(
                    key: ValueKey(section),
                    icon: _icon(section),
                    label: _label(section, l10n),
                    checked: true,
                    dragIndex: index,
                    dragTooltip: l10n.navPanelDragHandle,
                    onChanged: _canRemove
                        ? (_) => _toggle(section, false)
                        : null,
                  );
                },
              ),
              if (hidden.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.navPanelAvailableSections,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                for (final section in hidden)
                  _SectionRow(
                    key: ValueKey('hidden-${section.name}'),
                    icon: _icon(section),
                    label: _label(section, l10n),
                    checked: false,
                    dragIndex: null,
                    dragTooltip: l10n.navPanelDragHandle,
                    onChanged: _canAdd ? (_) => _toggle(section, true) : null,
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.of(context).pop(List<NavSection>.of(_ordered)),
          child: Text(l10n.apply),
        ),
      ],
    );
  }

  IconData _icon(NavSection section) => switch (section) {
    NavSection.passwords => Icons.key,
    NavSection.otp => Icons.security,
    NavSection.cards => Icons.credit_card,
    NavSection.notes => Icons.description,
    NavSection.identities => Icons.person_outline,
    NavSection.history => Icons.history,
    NavSection.sync => Icons.sync,
    NavSection.settings => Icons.settings,
  };

  String _label(NavSection section, AppLocalizations l10n) => switch (section) {
    NavSection.passwords => l10n.passwordsTab,
    NavSection.otp => l10n.otpTab,
    NavSection.cards => l10n.cardsTab,
    NavSection.notes => l10n.notesTab,
    NavSection.identities => l10n.identitiesTab,
    NavSection.history => l10n.historyTitle,
    NavSection.sync => l10n.syncTab,
    NavSection.settings => l10n.settingsTab,
  };
}

/// Строка раздела: компактная ручка + иконка, текст занимает основное место.
/// dragIndex == null → скрытый раздел (без ручки, место выровнено).
class _SectionRow extends StatelessWidget {
  const _SectionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.checked,
    required this.dragIndex,
    required this.dragTooltip,
    required this.onChanged,
  });

  final IconData icon;
  final String label;
  final bool checked;
  final int? dragIndex;
  final String dragTooltip;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (dragIndex != null)
            ReorderableDragStartListener(
              index: dragIndex!,
              child: Tooltip(
                message: dragTooltip,
                child: const SizedBox(
                  width: 32,
                  height: 48,
                  child: Icon(Icons.drag_handle, size: 20),
                ),
              ),
            )
          else
            const SizedBox(width: 32),
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          Checkbox(value: checked, onChanged: onChanged),
        ],
      ),
    );
  }
}
