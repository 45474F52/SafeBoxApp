import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/master_password_reminder_host.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_dialog_host.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/undo/undo_banner.dart';

/// Индексы веток StatefulShellRoute (см. app_router.dart):
/// 0 - passwords, 1 - otp, 2 - cards, 3 - notes, 4 - identity,
/// 5 - history, 6 - settings, 7 - sync.
class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = navigationShell.currentIndex;
    final sections = ref.watch(
      settingsControllerProvider.select(
        (s) => s.value?.bottomNavSections ?? NavSection.defaultBottomBar,
      ),
    );
    return PairingDialogHost(
      child: MasterPasswordReminderHost(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width < Breakpoints.rail) {
              return _CompactShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                sections: sections,
                ref: ref,
              );
            } else if (width < Breakpoints.wide) {
              return _RailShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                ref: ref,
                extended: false,
              );
            } else {
              return _RailShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                ref: ref,
                extended: true,
              );
            }
          },
        ),
      ),
    );
  }
}

class _CompactShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final List<NavSection> sections;
  final WidgetRef ref;
  const _CompactShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.sections,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final menuSections = [
      for (final section in NavSection.values)
        if (!sections.contains(section)) section,
    ];

    return Scaffold(
      appBar: AppBar(
        // На узких экранах title скрыт: контекст даёт подсвеченный таб.
        title: width < Breakpoints.mobile
            ? null
            : Text(_getTitle(currentIndex, l10n)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: l10n.searchAction,
            onPressed: () => context.push('/vault/search'),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: l10n.lock,
            onPressed: () => ref.read(lockControllerProvider.notifier).lock(),
          ),
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert),
            tooltip: l10n.moreActions,
            onSelected: (branch) => navigationShell.goBranch(branch),
            itemBuilder: (context) => [
              for (final section in menuSections)
                PopupMenuItem(
                  value: _sectionBranch(section),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_sectionIcon(section), size: 20),
                      const SizedBox(width: 12),
                      Text(_sectionLabel(section, l10n)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          navigationShell,
          const Positioned(left: 0, right: 0, bottom: 0, child: UndoBanner()),
        ],
      ),
      bottomNavigationBar: _CompactNavBar(
        sections: sections,
        currentIndex: currentIndex,
        onBranchSelected: navigationShell.goBranch,
      ),
    );
  }
}

class _CompactNavBar extends StatelessWidget {
  const _CompactNavBar({
    required this.sections,
    required this.currentIndex,
    required this.onBranchSelected,
  });

  final List<NavSection> sections;
  final int currentIndex;
  final ValueChanged<int> onBranchSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final branches = [for (final section in sections) _sectionBranch(section)];
    final navIndex = branches.indexOf(currentIndex);
    final hasSelection = navIndex >= 0;

    // selectedIndex non-nullable: при отсутствии совпадения подсветку
    // гасим визуально (прозрачный индикатор + unselected-цвета).
    Widget bar = NavigationBar(
      selectedIndex: hasSelection ? navIndex : 0,
      indicatorColor: hasSelection ? null : Colors.transparent,
      labelBehavior: hasSelection && width < Breakpoints.mobile
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysHide,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = hasSelection && states.contains(WidgetState.selected);
        return theme.textTheme.labelSmall?.copyWith(
          overflow: TextOverflow.ellipsis,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );
      }),
      onDestinationSelected: (index) => onBranchSelected(branches[index]),
      destinations: [
        for (final section in sections)
          NavigationDestination(
            icon: Icon(_sectionIcon(section)),
            label: _sectionLabel(section, l10n),
          ),
      ],
    );

    if (!hasSelection) {
      bar = NavigationBarTheme(
        data: NavigationBarTheme.of(context).copyWith(
          iconTheme: WidgetStatePropertyAll(
            IconThemeData(color: scheme.onSurfaceVariant),
          ),
        ),
        child: bar,
      );
    }
    return bar;
  }
}

class _RailShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final WidgetRef ref;
  final bool extended;
  const _RailShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.ref,
    required this.extended,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            selectedIndex: currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(index),
            labelType: extended
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.selected,
            leading: Column(
              children: [
                const SizedBox(height: 8),
                IconButton(
                  icon: const Icon(Icons.lock_outline),
                  tooltip: context.l10n.lock,
                  onPressed: () =>
                      ref.read(lockControllerProvider.notifier).lock(),
                ),
              ],
            ),
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.key),
                label: Text(context.l10n.passwordsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.security),
                label: Text(context.l10n.otpTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.credit_card),
                label: Text(context.l10n.cardsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.description),
                label: Text(context.l10n.notesTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.person_outline),
                label: Text(context.l10n.identitiesTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.history),
                label: Text(context.l10n.historyTitle),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.settings),
                label: Text(context.l10n.settingsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.sync),
                label: Text(context.l10n.syncTab),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Scaffold(
              appBar: AppBar(
                title: Text(_getTitle(currentIndex, context.l10n)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: context.l10n.searchAction,
                    onPressed: () => context.push('/vault/search'),
                  ),
                ],
              ),
              body: Stack(
                children: [
                  navigationShell,
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: UndoBanner(),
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

int _sectionBranch(NavSection section) => switch (section) {
  NavSection.passwords => 0,
  NavSection.otp => 1,
  NavSection.cards => 2,
  NavSection.notes => 3,
  NavSection.identities => 4,
  NavSection.history => 5,
  NavSection.settings => 6,
  NavSection.sync => 7,
};

IconData _sectionIcon(NavSection section) => switch (section) {
  NavSection.passwords => Icons.key,
  NavSection.otp => Icons.security,
  NavSection.cards => Icons.credit_card,
  NavSection.notes => Icons.description,
  NavSection.identities => Icons.person_outline,
  NavSection.history => Icons.history,
  NavSection.settings => Icons.settings,
  NavSection.sync => Icons.sync,
};

String _sectionLabel(NavSection section, AppLocalizations l10n) =>
    switch (section) {
      NavSection.passwords => l10n.passwordsTab,
      NavSection.otp => l10n.otpTab,
      NavSection.cards => l10n.cardsTab,
      NavSection.notes => l10n.notesTab,
      NavSection.identities => l10n.identitiesTab,
      NavSection.history => l10n.historyTitle,
      NavSection.settings => l10n.settingsTab,
      NavSection.sync => l10n.syncTab,
    };

String _getTitle(int index, AppLocalizations strings) {
  switch (index) {
    case 0:
      return strings.passwordsTab;
    case 1:
      return strings.otpTab;
    case 2:
      return strings.cardsTab;
    case 3:
      return strings.notesTab;
    case 4:
      return strings.identitiesTab;
    case 5:
      return strings.historyTitle;
    case 6:
      return strings.settingsTab;
    case 7:
      return strings.syncTab;
    default:
      return strings.appName;
  }
}
