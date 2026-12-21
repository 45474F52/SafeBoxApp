import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/contracts.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/core/crypto/vault_key.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/domain/session/session_state.dart';
import 'package:safebox/features/recovery/application/emergency_setup_controller.dart';

enum LegacyKitDecision { update, disable }

class LegacyKitDecisionHost extends ConsumerStatefulWidget {
  const LegacyKitDecisionHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LegacyKitDecisionHost> createState() =>
      _LegacyKitDecisionHostState();
}

class _LegacyKitDecisionHostState extends ConsumerState<LegacyKitDecisionHost> {
  bool _dialogOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(sessionControllerProvider);
      if (session is SessionUnlocked) {
        _checkAndShow(session.key);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SessionState>(sessionControllerProvider, (previous, next) {
      if (previous is! SessionUnlocked && next is SessionUnlocked) {
        _checkAndShow(next.key);
      }
    });
    return widget.child;
  }

  Future<void> _checkAndShow(VaultKey key) async {
    if (_dialogOpen) return;
    _dialogOpen = true;
    try {
      final repo = ref.read(emergencyAccessRepositoryProvider);
      final config = await repo.getConfig();
      if (config == null) return;

      if (!config.isEnabled) {
        if (config.needsReenrollment) {
          await repo.clearNeedsReenrollment();
        }
        return;
      }

      if (!config.needsReenrollment) return;
      if (!mounted) return;

      await _showDecisionDialog(context, key, config);
    } catch (_) {
      // best effort
    } finally {
      _dialogOpen = false;
    }
  }

  Future<void> _showDecisionDialog(
    BuildContext context,
    VaultKey key,
    EmergencyAccessConfig config,
  ) async {
    final decision = await showDialog<LegacyKitDecision>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: Text(context.l10n.legacyKitDecisionTitle),
          content: Text(context.l10n.legacyKitDecisionMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(LegacyKitDecision.disable),
              child: Text(context.l10n.legacyKitDecisionDisable),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(LegacyKitDecision.update),
              child: Text(context.l10n.legacyKitDecisionUpdate),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) return;

    if (decision == LegacyKitDecision.update) {
      final recoveryCrypto = ref.read(recoveryCryptoProvider);
      final emergencyRepo = ref.read(emergencyAccessRepositoryProvider);

      final overlay = Overlay.of(context);
      final overlayEntry = OverlayEntry(
        builder: (ctx) => ColoredBox(
          color: Colors.black54,
          child: const Center(child: CircularProgressIndicator()),
        ),
      );
      overlay.insert(overlayEntry);

      try {
        final shares = await recoveryCrypto.splitKey(
          key,
          total: config.totalShares,
          threshold: config.threshold,
        );

        await emergencyRepo.saveConfig(
          config.copyWith(
            lastActivity: DateTime.now().toUtc(),
            needsReenrollment: false,
          ),
        );

        // Подготавливаем состояние для готового SharesScreen
        ref
            .read(emergencySetupControllerProvider.notifier)
            .prepareReshare(shares, config.threshold);

        if (context.mounted) {
          context.push('/recovery/shares');
        }
      } catch (_) {
        // best effort: если упали, флаг needsReenrollment останется true,
        // и диалог покажется при следующем входе.
      } finally {
        overlayEntry.remove();
      }
      return;
    }

    if (decision == LegacyKitDecision.disable) {
      await ref.read(emergencyAccessRepositoryProvider).disable();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.legacyDisabledNoRecovery)),
          );
      }
    }
  }
}
