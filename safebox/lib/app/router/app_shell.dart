import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/auth/application/lock_controller.dart';
import 'package:safebox/features/settings/presentation/widgets/master_password_reminder_host.dart';
import 'package:safebox/features/sync/presentation/widgets/pairing_dialog_host.dart';
import 'package:safebox/shared/undo/undo_banner.dart';

/// 0 - passwords, 1 - otp, 2 - cards, 3 - notes, 5 - history, 6 - settings.
/// 4 - identity, 7 - sync
const List<int> _compactBranches = [0, 1, 2, 3, 5, 6];

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppLocalizations.of(context);
    final currentIndex = navigationShell.currentIndex;

    return PairingDialogHost(
      child: MasterPasswordReminderHost(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            // Адаптивная навигация по ширине окна
            if (width < 600) {
              // Компактный режим: NavigationBar (5 основных + Sync в AppBar)
              return _CompactShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                strings: strings,
                ref: ref,
              );
            } else if (width < 840) {
              // Средний режим: NavigationRail (иконки + tooltip)
              return _RailShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                strings: strings,
                ref: ref,
                extended: false,
              );
            } else {
              // Широкий режим: NavigationRail extended (иконки + текст)
              return _RailShell(
                navigationShell: navigationShell,
                currentIndex: currentIndex,
                strings: strings,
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

/// Компактный режим: NavigationBar внизу + Sync в AppBar
class _CompactShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final AppLocalizations strings;
  final WidgetRef ref;

  const _CompactShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.strings,
    required this.ref,
  });

  @override
  Widget build(BuildContext context) {
    final mapped = _compactBranches.indexOf(currentIndex);
    final navIndex = mapped < 0 ? 0 : mapped;

    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(currentIndex, strings)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: strings.searchAction,
            onPressed: () => context.push('/vault/search'),
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: strings.syncTab,
            onPressed: () => navigationShell.goBranch(7),
          ),
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: strings.identitiesTab,
            onPressed: () => navigationShell.goBranch(4),
          ),
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: strings.lock,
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
        onDestinationSelected: (index) {
          final branchIndex = _compactBranches[index];
          navigationShell.goBranch(branchIndex);
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.key),
            label: strings.passwordsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.security),
            label: strings.otpTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.credit_card),
            label: strings.cardsTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.description),
            label: strings.notesTab,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history),
            label: strings.historyTitle,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings),
            label: strings.settingsTab,
          ),
        ],
      ),
    );
  }
}

/// Режим NavigationRail (средний и широкий)
class _RailShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  final int currentIndex;
  final AppLocalizations strings;
  final WidgetRef ref;
  final bool extended;

  const _RailShell({
    required this.navigationShell,
    required this.currentIndex,
    required this.strings,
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
                  tooltip: strings.lock,
                  onPressed: () =>
                      ref.read(lockControllerProvider.notifier).lock(),
                ),
              ],
            ),
            destinations: [
              NavigationRailDestination(
                icon: const Icon(Icons.key),
                label: Text(strings.passwordsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.security),
                label: Text(strings.otpTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.credit_card),
                label: Text(strings.cardsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.description),
                label: Text(strings.notesTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.person_outline),
                label: Text(strings.identitiesTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.history),
                label: Text(strings.historyTitle),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.settings),
                label: Text(strings.settingsTab),
              ),
              NavigationRailDestination(
                icon: const Icon(Icons.sync),
                label: Text(strings.syncTab),
              ),
            ],
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: Scaffold(
              appBar: AppBar(
                title: Text(_getTitle(currentIndex, strings)),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.search),
                    tooltip: strings.searchAction,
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
