import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/master_password_reminder_host.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_dialog_host.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/undo/undo_banner.dart';

/// 0 - passwords, 1 - otp, 2 - cards, 3 - notes, 4 - identity,
/// 5 - history, 6 - settings, 7 - sync
const List<int> _compactBranches = [0, 1, 2, 3, 5, 6];

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = navigationShell.currentIndex;
    return PairingDialogHost(
      child: MasterPasswordReminderHost(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            if (width < Breakpoints.rail) {
              return _CompactShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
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
  final WidgetRef ref;
  const _CompactShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final mapped = _compactBranches.indexOf(currentIndex);
    final navIndex = mapped < 0 ? 0 : mapped;
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(currentIndex, context.l10n)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: context.l10n.searchAction,
            onPressed: () => context.push('/vault/search'),
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: context.l10n.syncTab,
            onPressed: () => navigationShell.goBranch(7),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: context.l10n.identitiesTab,
            onPressed: () => navigationShell.goBranch(4),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: context.l10n.lock,
            onPressed: () => ref.read(lockControllerProvider.notifier).lock(),
          ),
        ],
      ),
      body: Stack(
        children: [
          navigationShell,
          const Positioned(left: 0, right: 0, bottom: 0, child: UndoBanner()),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navIndex,
        labelBehavior: MediaQuery.sizeOf(context).width < 420
            ? NavigationDestinationLabelBehavior.onlyShowSelected
            : NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          final branchIndex = _compactBranches[index];
          navigationShell.goBranch(branchIndex);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.key),
            label: context.l10n.passwordsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.security),
            label: context.l10n.otpTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.credit_card),
            label: context.l10n.cardsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.description),
            label: context.l10n.notesTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: context.l10n.historyTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: context.l10n.settingsTab,
          ),
        ],
      ),
    );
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
