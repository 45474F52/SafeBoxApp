import 'dart:async';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:safebox/domain/sync/entities/device.dart';
import 'package:safebox/shared/custom_controls/sync/sync_confirm_dialog.dart';
import 'package:safebox/shared/custom_controls/sync/sync_initiator_confirm_dialog.dart';
import 'package:safebox/shared/custom_controls/sync/sync_toast.dart';
import 'package:safebox/app/l10n/locale_provider.dart';
import 'package:safebox/app/l10n/strings.dart';
import 'package:safebox/main.dart' as main;
import 'package:safebox/domain/sync/entities/sync_result.dart';
import 'package:safebox/domain/sync/entities/sync_result_type.dart';
import 'package:safebox/app/settings/app_settings.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/core/utils/snackbar_provider.dart';
import 'package:safebox/services/passwords/strength/password_security_checker.dart';
import 'package:safebox/services/session_manager.dart';
import 'package:safebox/domain/sync/entities/sync_decision.dart';
import 'package:safebox/app/theme/theme_provider.dart';
import 'package:safebox/features/tabs/bank_cards.dart';
import 'package:safebox/data/sync/engine/background_worker.dart';
import 'package:safebox/features/tabs/otp_manager_screen.dart';
import 'package:safebox/features/tabs/passwords.dart';
import 'package:safebox/features/tabs/pass_gen.dart';
import 'package:safebox/features/screen/settings.dart';

class HomeScreen extends StatefulWidget {
  final encrypt.Key encryptedKey;
  const HomeScreen({super.key, required this.encryptedKey});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void>? _initFuture;

  @override
  void initState() {
    super.initState();

    _initFuture = context.read<SessionManager>().initSession(
      widget.encryptedKey,
      _showSyncNotification,
      _onShelfSendResult,
      requestInitiatorConfirmation: _requestInitiatorConfirmation,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      PasswordSecurityChecker.init();
      
      final localeProvider = Provider.of<LocaleProvider>(
        context,
        listen: false,
      );

      final themeProvider = Provider.of<ThemeProvider>(
        context,
        listen: false
      );

      localeProvider.locale = AppSettings.locale.cached;
      themeProvider.theme = AppSettings.themeMode.cached;

      BackgroundWorker.startAnnouncing();
      BackgroundWorker.startResponder();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = Strings.of(context);

    final tabs = [
      Tab(icon: const Icon(Icons.lock), text: strings.passwordsTab),
      Tab(icon: const Icon(Icons.create), text: strings.generatorTab),
      Tab(icon: const Icon(Icons.credit_card), text: strings.bankCardsTab),
      Tab(icon: const Icon(Icons.health_and_safety), text: '2FA'),
    ];

    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            appBar: AppBar(
              title: Text(strings.loadingMsg),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16.0),
                  Text(strings.initMsg),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(strings.error)),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, color: Colors.red, size: 48.0),
                  SizedBox(height: 16.0),
                  Text(strings.initError, style: TextStyle(fontSize: 16.0)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Text(
                      '${snapshot.error}',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return DefaultTabController(
          length: tabs.length,
          child: Scaffold(
            appBar: AppBar(
              bottom: TabBar(
                tabs: tabs,
                overlayColor: WidgetStateProperty.all(Colors.transparent),
              ),
              actions: [
                TextButton.icon(
                  icon: const Icon(Icons.settings),
                  label: Text(strings.settingsTab),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsTab(secret: widget.encryptedKey),
                    ),
                  ),
                ),
              ],
            ),
            body: TabBarView(
              physics: PlatformExtensions.isMobile
                  ? const AlwaysScrollableScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              children: [
                const PasswordsTab(),
                const PasswordGeneratorTab(),
                const BankCardsTab(),
                const OtpManagerScreen(),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<SyncDecision> _confirmationDialog({
  required int remainingTime,
  Device? remoteDevice,
  required String sasCode,
}) async {
  return await showDialog<SyncDecision>(
        context: main.navigatorKey.currentContext!,
        barrierDismissible: false,
        builder: (context) => SyncConfirmDialog(
          totalTime: remainingTime,
          remoteDevice: remoteDevice,
          sasCode: sasCode,
        ),
      ) ??
      SyncDecision.cancel;
}

Future<SyncDecision> _showSyncNotification({
  Device? remoteDevice,
  required String sasCode,
}) async {
  final completer = Completer<SyncDecision>();

  const notificationTime = 45;
  const decisionTime = 15;

  late OverlayEntry entry;

  entry = OverlayEntry(
    builder: (context) => SyncToast(
      initialSeconds: notificationTime,
      onDismissed: () {
        entry.remove();
        if (!completer.isCompleted) {
          completer.complete(SyncDecision.cancel);
        }
      },
      onTap: () async {
        entry.remove();

        final decision = await _confirmationDialog(
          remainingTime: decisionTime,
          remoteDevice: remoteDevice,
          sasCode: sasCode,
        );

        if (!completer.isCompleted) {
          completer.complete(decision);
        }
      },
    ),
  );

  main.navigatorKey.currentState!.overlay!.insert(entry);

  return completer.future;
}

Future<bool> _requestInitiatorConfirmation({
  required String ip,
  required String sasCode,
}) async {
  final context = main.navigatorKey.currentContext;

  if (context == null) return false;

  return await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (_) => SyncInitiatorConfirmDialog(
          remoteDevice: Device(name: ip, lastIp: ip),
          sasCode: sasCode,
        ),
      ) ??
      false;
}

  void _onShelfSendResult(SyncResult result) {
    final context = main.navigatorKey.currentContext;
    if (context == null || !context.mounted) {
      return;
    }

    switch (result.type) {
      case SyncResultType.done:
        SnackBarProvider.showSuccess(context, result.message);
        break;
      case SyncResultType.cancelled:
        SnackBarProvider.showWarning(context, result.message);
        break;
      case SyncResultType.error:
        SnackBarProvider.showError(context, result.message);
        break;
    }
  }
}
