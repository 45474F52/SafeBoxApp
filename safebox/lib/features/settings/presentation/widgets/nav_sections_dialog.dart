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
  late final Set<NavSection> _selected = {...widget.initial};

  void _toggle(NavSection section, bool checked) {
    setState(() {
      if (checked) {
        _selected.add(section);
      } else {
        _selected.remove(section);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final canAdd = _selected.length < NavSection.maxBottomBar;
    final canRemove = _selected.length > NavSection.minBottomBar;
    return AlertDialog(
      title: Text(l10n.settingsNavPanel),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: DialogTokens.small),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.navPanelDialogHint, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 8),
              Text(
                l10n.navPanelSelectedCount(
                  _selected.length,
                  NavSection.maxBottomBar,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              for (final section in NavSection.values)
                CheckboxListTile(
                  value: _selected.contains(section),
                  onChanged:
                      (!_selected.contains(section) && !canAdd) ||
                          (_selected.contains(section) && !canRemove)
                      ? null
                      : (checked) => _toggle(section, checked ?? false),
                  secondary: Icon(_icon(section)),
                  title: Text(_label(section, l10n)),
                  dense: true,
                ),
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
          onPressed: () => Navigator.of(context).pop([
            for (final section in NavSection.values)
              if (_selected.contains(section)) section,
          ]),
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
    NavSection.settings => Icons.settings,
    NavSection.sync => Icons.sync,
  };

  String _label(NavSection section, AppLocalizations l10n) => switch (section) {
    NavSection.passwords => l10n.passwordsTab,
    NavSection.otp => l10n.otpTab,
    NavSection.cards => l10n.cardsTab,
    NavSection.notes => l10n.notesTab,
    NavSection.identities => l10n.identitiesTab,
    NavSection.history => l10n.historyTitle,
    NavSection.settings => l10n.settingsTab,
    NavSection.sync => l10n.syncTab,
  };
}
