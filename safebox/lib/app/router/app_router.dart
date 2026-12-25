import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/app/router/app_shell.dart';
import 'package:safebox/domain/scanner/qr_payload.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/auth/presentation/create_master_password_screen.dart';
import 'package:safebox/features/auth/presentation/login_screen.dart';
import 'package:safebox/features/cards/presentation/edit/cards_edit_screen.dart';
import 'package:safebox/features/cards/presentation/list/cards_list_screen.dart';
import 'package:safebox/features/generator/presentation/generator_screen.dart';
import 'package:safebox/features/history/presentation/history_list_screen.dart';
import 'package:safebox/features/identities/presentation/edit/identities_edit_screen.dart';
import 'package:safebox/features/identities/presentation/list/identities_list_screen.dart';
import 'package:safebox/features/notes/presentation/edit/notes_edit_screen.dart';
import 'package:safebox/features/notes/presentation/list/notes_list_screen.dart';
import 'package:safebox/features/otp/presentation/edit/otp_edit_screen.dart';
import 'package:safebox/features/otp/presentation/list/otp_list_screen.dart';
import 'package:safebox/features/otp/presentation/scan/otp_scan_screen.dart';
import 'package:safebox/features/passwords/presentation/edit/password_edit_screen.dart';
import 'package:safebox/features/passwords/presentation/list/passwords_list_screen.dart';
import 'package:safebox/features/recovery/presentation/backup_screen.dart';
import 'package:safebox/features/recovery/presentation/emergency_recovery_screen.dart';
import 'package:safebox/features/recovery/presentation/emergency_setup_screen.dart';
import 'package:safebox/features/recovery/presentation/reset_password_screen.dart';
import 'package:safebox/features/recovery/presentation/shares_screen.dart';
import 'package:safebox/features/scanner/presentation/smart_scan_screen.dart';
import 'package:safebox/features/search/presentation/command_palette_screen.dart';
import 'package:safebox/features/security_analysis/presentation/security_analysis_screen.dart';
import 'package:safebox/features/settings/presentation/archive_transfer_screen.dart';
import 'package:safebox/features/settings/presentation/audit_log_screen.dart';
import 'package:safebox/features/settings/presentation/csv_transfer_screen.dart';
import 'package:safebox/features/settings/presentation/hotkeys_screen.dart';
import 'package:safebox/features/settings/presentation/integrity_check_screen.dart';
import 'package:safebox/features/settings/presentation/notifications_settings_screen.dart';
import 'package:safebox/features/settings/presentation/settings_backup_screen.dart';
import 'package:safebox/features/settings/presentation/settings_screen.dart';
import 'package:safebox/features/share/presentation/scan/share_qr_scan_screen.dart';
import 'package:safebox/features/share/presentation/share_receive_screen.dart';
import 'package:safebox/features/share/presentation/share_screen.dart';
import 'package:safebox/features/splash_screen.dart';
import 'package:safebox/features/sync/presentation/qr/qr_pairing_screen.dart';
import 'package:safebox/features/sync/presentation/qr/qr_scan_screen.dart';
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
      if (path == '/') return null;

      final isLocked = ref.read(sessionControllerProvider) is SessionLocked;
      const lockedOk = {
        '/login',
        '/create-master',
        '/recovery/reset',
        '/recovery/emergency',
      };

      if (isLocked) {
        return lockedOk.contains(path) ? null : '/login';
      }
      if (path == '/login' ||
          path == '/create-master' ||
          path == '/recovery/reset' ||
          path == '/recovery/emergency') {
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
        path: '/recovery/backup',
        builder: (context, state) => const BackupScreen(),
      ),
      GoRoute(
        path: '/recovery/reset',
        builder: (context, state) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/recovery/emergency-setup',
        builder: (context, state) => const EmergencySetupScreen(),
      ),
      GoRoute(
        path: '/recovery/emergency',
        builder: (context, state) => const EmergencyRecoveryScreen(),
      ),
      GoRoute(
        path: '/recovery/shares',
        builder: (context, state) => const SharesScreen(),
      ),
      GoRoute(
        path: '/generator',
        builder: (context, state) =>
            GeneratorScreen(selectionMode: state.extra == true),
      ),
      GoRoute(
        path: '/vault/otp/scan',
        builder: (context, state) => const OtpScanScreen(),
      ),
      GoRoute(
        path: '/vault/share',
        builder: (context, state) => ShareScreen(
          entityType: state.uri.queryParameters['type'] ?? '',
          entityId: state.uri.queryParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: '/vault/share/receive',
        builder: (context, state) => ShareReceiveScreen(
          initialPayload: switch (state.extra) {
            final QrShareImport p => p.raw,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: '/vault/share/scan',
        builder: (context, state) => const ShareQrScanScreen(),
      ),
      GoRoute(
        path: '/vault/sync/qr',
        builder: (context, state) => const QrPairingScreen(),
      ),
      GoRoute(
        path: '/vault/sync/scan',
        builder: (context, state) => const QrScanScreen(),
      ),
      GoRoute(
        path: '/vault/security',
        builder: (context, state) => const SecurityAnalysisScreen(),
      ),
      GoRoute(
        path: '/vault/search',
        builder: (context, state) => const CommandPaletteScreen(),
      ),
      GoRoute(
        path: '/vault/scan',
        builder: (context, state) => const SmartScanScreen(),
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
                      return OtpEditScreen(
                        id: id,
                        otpUri: switch (state.extra) {
                          final QrOtpAuth p => p.raw,
                          _ => null,
                        },
                      );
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
                routes: [
                  GoRoute(
                    path: 'integrity-check',
                    builder: (context, state) => const IntegrityCheckScreen(),
                  ),
                  GoRoute(
                    path: 'audit-log',
                    builder: (context, state) => const AuditLogScreen(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    builder: (context, state) =>
                        const NotificationsSettingsScreen(),
                  ),
                  GoRoute(
                    path: 'csv',
                    builder: (context, state) => const CsvTransferScreen(),
                  ),
                  GoRoute(
                    path: 'archives',
                    builder: (context, state) => const ArchiveTransferScreen(),
                  ),
                  GoRoute(
                    path: 'settings-backup',
                    builder: (context, state) => const SettingsBackupScreen(),
                  ),
                  GoRoute(
                    path: 'hotkeys',
                    builder: (context, state) => const HotkeysScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/vault/sync',
                builder: (context, state) => SyncScreen(
                  initialPairingPayload: switch (state.extra) {
                    final QrSyncPairing p => p.raw,
                    _ => null,
                  },
                ),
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
