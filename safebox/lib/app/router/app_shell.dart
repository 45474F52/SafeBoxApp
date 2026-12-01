import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/shared/undo/undo_banner.dart';

class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getTitle(navigationShell.currentIndex)),
        actions: [
          IconButton(
            icon: const Icon(Icons.lock_outline),
            tooltip: 'Заблокировать',
            onPressed: () =>
                ref.read(sessionControllerProvider.notifier).lock(),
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
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: navigationShell.goBranch,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.key), label: 'Пароли'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Настройки'),
          NavigationDestination(icon: Icon(Icons.sync), label: 'Синхронизация'),
        ],
      ),
    );
  }

  String _getTitle(int index) {
    switch (index) {
      case 0:
        return 'Пароли';
      case 1:
        return 'Настройки';
      case 2:
        return 'Синхронизация';
      default:
        return 'SafeBox';
    }
  }
}
