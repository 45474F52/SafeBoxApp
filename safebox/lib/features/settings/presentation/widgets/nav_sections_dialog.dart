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

    const itemHeight = 56.0;
    final listHeight = _ordered.length * itemHeight;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final maxListHeight = screenHeight * 0.4;
    final constrainedListHeight = listHeight > maxListHeight
        ? maxListHeight
        : listHeight;

    final screenWidth = MediaQuery.sizeOf(context).width;
    final maxDialogWidth = DialogTokens.small.isFinite
        ? DialogTokens.small
        : 400.0;

    final listWidth =
        (screenWidth < maxDialogWidth + 48
            ? screenWidth - 48
            : maxDialogWidth) -
        48;
    final safeListWidth = listWidth < 200 ? 200.0 : listWidth;

    return AlertDialog(
      title: Text(l10n.settingsNavPanel),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxDialogWidth),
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
              SizedBox(
                width: safeListWidth,
                height: constrainedListHeight,
                child: ReorderableListView.builder(
                  padding: EdgeInsets.zero,
                  buildDefaultDragHandles: false,
                  itemCount: _ordered.length,
                  onReorderItem: _onReorderItem,
                  itemBuilder: (context, index) {
                    final section = _ordered[index];
                    return CheckboxListTile(
                      key: ValueKey(section),
                      value: true,
                      onChanged: _canRemove
                          ? (_) => _toggle(section, false)
                          : null,
                      dense: true,
                      title: Row(
                        children: [
                          Icon(_icon(section), size: 20),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _label(section, l10n),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      secondary: ReorderableDragStartListener(
                        index: index,
                        child: Tooltip(
                          message: l10n.navPanelDragHandle,
                          child: const Icon(Icons.drag_handle),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (hidden.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.navPanelAvailableSections,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final section in hidden)
                  CheckboxListTile(
                    key: ValueKey('hidden-${section.name}'),
                    value: false,
                    onChanged: _canAdd ? (_) => _toggle(section, true) : null,
                    secondary: Icon(_icon(section)),
                    title: Text(
                      _label(section, l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    dense: true,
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
