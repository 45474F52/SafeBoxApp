import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/router/app_shell.dart';
import 'package:safebox/domain/session/session_providers.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/presentation/create_master_password_screen.dart';
import 'package:safebox/features/auth/presentation/login_screen.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_screen.dart';
import 'package:safebox/features/cards/presentation/list/cards_list_screen.dart';
import 'package:safebox/features/generator/presentation/generator_screen.dart';
import 'package:safebox/features/history/presentation/history_list_screen.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_screen.dart';
import 'package:safebox/features/identities/presentation/list/identities_list_screen.dart';
import 'package:safebox/features/import_export/presentation/import_screen.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_screen.dart';
import 'package:safebox/features/notes/presentation/list/notes_list_screen.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_screen.dart';
import 'package:safebox/features/otp/presentation/list/otp_list_screen.dart';
import 'package:safebox/features/passwords/presentation/edit/password_edit_screen.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_list_screen.dart';
import 'package:safebox/features/settings/presentation/settings_screen.dart';
import 'package:safebox/features/splash_screen.dart';
import 'package:safebox/features/sync/presentation/sync_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final sessionNotifier = ValueNotifier<SessionState>(
    ref.read(sessionControllerProvider),
  );

  ref.listen<SessionState>(sessionControllerProvider, (_, next) {
    sessionNotifier.value = next;
  });

  ref.onDispose(sessionNotifier.dispose);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: sessionNotifier,
    redirect: (context, state) {
      final path = state.uri.path;
      final session = ref.read(sessionControllerProvider);
      final isLocked = session is SessionLocked;
      if (path == '/') return null;

      final isAuthRoute = path == '/login' || path == '/create-master';

      if (isLocked && !isAuthRoute) {
        return '/login';
      }
      if (!isLocked && isAuthRoute) {
        return '/vault/passwords';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const LoginScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      ),
      GoRoute(
        path: '/create-master',
        pageBuilder: (context, state) => CustomTransitionPage(
          child: const CreateMasterPasswordScreen(),
          transitionsBuilder: (context, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      ),
      GoRoute(
        path: '/generator',
        builder: (context, state) => const GeneratorScreen(),
      ),
      GoRoute(
        path: '/vault/import',
        builder: (context, state) => const ImportScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/passwords',
                builder: (context, state) => const PasswordsListScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = state.uri.queryParameters['id'];
                      return PasswordsEditScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/otp',
                builder: (context, state) => const OtpListScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = state.uri.queryParameters['id'];
                      return OtpEditScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/cards',
                builder: (context, state) => const CardsListScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = state.uri.queryParameters['id'];
                      return CardsEditScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/notes',
                builder: (context, state) => const NotesListScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = state.uri.queryParameters['id'];
                      return NotesEditScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/identities',
                builder: (context, state) => const IdentitiesListScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (context, state) {
                      final id = state.uri.queryParameters['id'];
                      return IdentitiesEditScreen(id: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/history',
                builder: (context, state) => const HistoryListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/settings',
                builder: (context, state) => const SettingsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/sync',
                builder: (context, state) => const SyncScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) =>
        Scaffold(body: Center(child: Text('Route not found: ${state.uri}'))),
  );
});
