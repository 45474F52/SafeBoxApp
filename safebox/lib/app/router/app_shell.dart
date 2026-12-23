import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/domain/entities/nav_section.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/autofill/presentation/widgets/cross_device_autofill_confirmation_host.dart';
import 'package:safebox/features/cards/application/cards_list_controller.dart';
import 'package:safebox/features/cards/application/cards_list_state.dart';
import 'package:safebox/features/cards/presentation/list/cards_app_bar_actions.dart';
import 'package:safebox/features/cards/presentation/list/cards_selection_header.dart';
import 'package:safebox/features/history/application/history_list_controller.dart';
import 'package:safebox/features/history/application/history_list_state.dart';
import 'package:safebox/features/history/presentation/history_app_bar_actions.dart';
import 'package:safebox/features/history/presentation/history_selection_header.dart';
import 'package:safebox/features/identities/application/identities_list_controller.dart';
import 'package:safebox/features/identities/application/identities_list_state.dart';
import 'package:safebox/features/identities/presentation/list/identities_app_bar_actions.dart';
import 'package:safebox/features/identities/presentation/list/identities_selection_header.dart';
import 'package:safebox/features/notes/application/notes_list_controller.dart';
import 'package:safebox/features/notes/application/notes_list_state.dart';
import 'package:safebox/features/notes/presentation/list/notes_app_bar_actions.dart';
import 'package:safebox/features/notes/presentation/list/notes_selection_header.dart';
import 'package:safebox/features/otp/application/otp_list_controller.dart';
import 'package:safebox/features/otp/application/otp_list_state.dart';
import 'package:safebox/features/otp/presentation/list/otp_app_bar_actions.dart';
import 'package:safebox/features/passwords/application/passwords_list_controller.dart';
import 'package:safebox/features/passwords/application/passwords_list_state.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_app_bar_actions.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_selection_header.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_decision_host.dart';
import 'package:safebox/features/settings/application/settings_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/master_password_reminder_host.dart';
import 'package:safebox/features/sync/presentation/sync_app_bar_actions.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_dialog_host.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/undo/undo_banner.dart';

List<Widget> branchActions(int index) => switch (index) {
  0 => const [PasswordsAppBarActions()],
  1 => const [OtpAppBarActions()],
  2 => const [CardsAppBarActions()],
  3 => const [NotesAppBarActions()],
  4 => const [IdentitiesAppBarActions()],
  5 => const [HistoryAppBarActions()],
  6 => const <Widget>[],
  7 => const [SyncAppBarActions()],
  _ => const <Widget>[],
};

AppBar selectionAppBar(int index) {
  final Widget header = switch (index) {
    0 => const PasswordsSelectionHeader(),
    1 => const CardsSelectionHeader(),
    2 => const CardsSelectionHeader(),
    3 => const NotesSelectionHeader(),
    4 => const IdentitiesSelectionHeader(),
    5 => const HistorySelectionHeader(),
    _ => const SizedBox.shrink(),
  };
  return AppBar(
    automaticallyImplyLeading: false,
    titleSpacing: 0,
    title: header,
  );
}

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
    final selectionMode = _isSelectionMode(currentIndex, ref);

    return CrossDeviceAutofillConfirmationHost(
      child: PairingDialogHost(
        child: LegacyKitDecisionHost(
          child: MasterPasswordReminderHost(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                if (width < Breakpoints.rail) {
                  return _CompactShell(
                    navigationShell: navigationShell,
                    currentIndex: currentIndex,
                    sections: sections,
                    selectionMode: selectionMode,
                    ref: ref,
                  );
                } else if (width < Breakpoints.wide) {
                  return _RailShell(
                    navigationShell: navigationShell,
                    currentIndex: currentIndex,
                    selectionMode: selectionMode,
                    ref: ref,
                    extended: false,
                  );
                } else {
                  return _RailShell(
                    navigationShell: navigationShell,
                    currentIndex: currentIndex,
                    selectionMode: selectionMode,
                    ref: ref,
                    extended: true,
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
  }

  bool _isSelectionMode(int index, WidgetRef ref) => switch (index) {
    0 => ref.watch(
      passwordsListControllerProvider.select(
        (s) =>
            s.value is PasswordsListLoaded &&
            (s.value as PasswordsListLoaded).isSelectionMode,
      ),
    ),
    1 => ref.watch(
      otpListControllerProvider.select(
        (s) =>
            s.value is OtpListLoaded &&
            (s.value as OtpListLoaded).isSelectionMode,
      ),
    ),
    2 => ref.watch(
      cardsListControllerProvider.select(
        (s) =>
            s.value is CardsListLoaded &&
            (s.value as CardsListLoaded).isSelectionMode,
      ),
    ),
    3 => ref.watch(
      notesListControllerProvider.select(
        (s) =>
            s.value is NotesListLoaded &&
            (s.value as NotesListLoaded).isSelectionMode,
      ),
    ),
    4 => ref.watch(
      identitiesListControllerProvider.select(
        (s) =>
            s.value is IdentitiesListLoaded &&
            (s.value as IdentitiesListLoaded).isSelectionMode,
      ),
    ),
    5 => ref.watch(
      historyListControllerProvider.select(
        (s) =>
            s.value is HistoryListLoaded &&
            (s.value as HistoryListLoaded).isSelectionMode,
      ),
    ),
    _ => false,
  };
}

class _CompactShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final List<NavSection> sections;
  final bool selectionMode;
  final WidgetRef ref;

  const _CompactShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.sections,
    required this.selectionMode,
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
      appBar: selectionMode
          ? selectionAppBar(currentIndex)
          : AppBar(
              title: width < Breakpoints.mobile
                  ? null
                  : Text(_getTitle(currentIndex, l10n)),
              leading: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: _kActionSize,
                    height: _kActionSize,
                    child: PopupMenuButton<int>(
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
                  ),
                  SizedBox(
                    width: _kActionSize,
                    height: _kActionSize,
                    child: IconButton(
                      icon: const Icon(Icons.lock_outline),
                      tooltip: l10n.lock,
                      onPressed: () =>
                          ref.read(lockControllerProvider.notifier).lock(),
                    ),
                  ),
                  SizedBox(
                    width: _kActionSize,
                    height: _kActionSize,
                    child: IconButton(
                      icon: const Icon(Icons.search),
                      tooltip: l10n.searchAction,
                      onPressed: () => context.push('/vault/search'),
                    ),
                  ),
                ],
              ),
              leadingWidth: _kActionSize * 3,
              actions: branchActions(currentIndex),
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

const double _kActionSize = 48;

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
  final bool selectionMode;
  final WidgetRef ref;
  final bool extended;

  const _RailShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.selectionMode,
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
              appBar: selectionMode
                  ? selectionAppBar(currentIndex)
                  : AppBar(
                      title: Text(_getTitle(currentIndex, context.l10n)),
                      leading: SizedBox(
                        width: _kActionSize,
                        height: _kActionSize,
                        child: IconButton(
                          icon: const Icon(Icons.search),
                          tooltip: context.l10n.searchAction,
                          onPressed: () => context.push('/vault/search'),
                        ),
                      ),
                      leadingWidth: _kActionSize,
                      actions: branchActions(currentIndex),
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
