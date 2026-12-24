import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/core/utils/platform_extensions.dart';
import 'package:safebox/features/recovery/application/emergency_recovery_controller.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_flow.dart';
import 'package:safebox/features/recovery/presentation/widgets/legacy_kit_shares_step.dart';
import 'package:safebox/features/recovery/presentation/widgets/new_mnemonic_step.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:safebox/shared/widgets/app_password_field.dart';
import 'package:safebox/shared/widgets/app_text_field.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';
import 'package:safebox/shared/widgets/app_form_skeleton.dart';

class EmergencyRecoveryScreen extends ConsumerStatefulWidget {
  const EmergencyRecoveryScreen({super.key});

  @override
  ConsumerState<EmergencyRecoveryScreen> createState() =>
      _EmergencyRecoveryScreenState();
}

class _EmergencyRecoveryScreenState
    extends ConsumerState<EmergencyRecoveryScreen> {
  final _newPassword = TextEditingController();
  final _repeatPassword = TextEditingController();
  final _manualShare = TextEditingController();

  MobileScannerController? _scanner;
  bool _useScanner = true;
  bool _scannerPaused = false;

  @override
  void initState() {
    super.initState();
    if (PlatformExtensions.isMobile) {
      _scanner = MobileScannerController();
      _useScanner = true;
    } else {
      _useScanner = false;
    }
  }

  @override
  void dispose() {
    _newPassword.dispose();
    _repeatPassword.dispose();
    _manualShare.dispose();
    _scanner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(emergencyRecoveryControllerProvider);

    // «Назад» запрещён во время операций и до решения по kit:
    // dispose занулит ключ, незавершённый reset оставит пользователя без recovery.
    return PopScope(
      canPop: !state.isSubmitting && !state.legacyDecisionRequired,
      child: Scaffold(
        appBar: AppBar(title: Text(context.l10n.emergencyRecoveryTitle)),
        body: state.config.when(
          loading: () => const AppFormSkeleton(),
          error: (_, _) => AppErrorRetry(
            message: context.l10n.emergencyConfigLoadFailed,
            retryLabel: context.l10n.commonRetry,
            onRetry: () => ref.invalidate(emergencyRecoveryControllerProvider),
          ),
          data: (config) {
            if (state.step == 2 && state.newShares.isNotEmpty) {
              return LegacyKitSharesStep(
                shares: state.newShares,
                onDone: () => context.go('/login'),
              );
            }
            if (state.step == 1 && state.newMnemonic != null) {
              return NewMnemonicStep(
                mnemonic: state.newMnemonic!,
                isSubmitting: state.isSubmitting,
                onConfirm: () => _confirmNewMnemonic(),
              );
            }
            if (config == null || !config.isEnabled) {
              return Center(child: Text(context.l10n.emergencyNotConfigured));
            }
            return _buildForm(state);
          },
        ),
      ),
    );
  }

  Widget _buildForm(EmergencyRecoveryState state) {
    final controller = ref.read(emergencyRecoveryControllerProvider.notifier);
    final progress = state.threshold > 0
        ? (state.shares.length / state.threshold).clamp(0.0, 1.0)
        : 0.0;

    return AbsorbPointer(
      absorbing: state.isSubmitting,
      child: CenteredFormLayout(
        maxWidth: 860,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.emergencyRecoveryHelp,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_scanner != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(
                      value: true,
                      label: Text(context.l10n.qrScanning),
                      icon: const Icon(Icons.qr_code_scanner),
                    ),
                    ButtonSegment(
                      value: false,
                      label: Text(context.l10n.loadFile),
                      icon: const Icon(Icons.upload_file),
                    ),
                  ],
                  selected: {_useScanner},
                  onSelectionChanged: (selection) {
                    setState(() => _useScanner = selection.first);
                    _syncScannerState();
                  },
                ),
              ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: progress),
                  const SizedBox(height: 8),
                  Text(
                    context.l10n.sharesLoadingProgress(
                      state.shares.length,
                      state.threshold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _manualShare,
                      label: context.l10n.manualShare,
                      hint: context.l10n.manualShareHint,
                      sensitive: true,
                      onChanged: (_) {},
                      onSubmitted: (_) => _addManualShare(controller),
                      textInputAction: TextInputAction.done,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: () => _addManualShare(controller),
                    icon: const Icon(Icons.add),
                    tooltip: context.l10n.addShare,
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: 240,
                      child: _useScanner && _scanner != null
                          ? _buildScanner(controller)
                          : _buildFileLoader(controller),
                    ),

                    if (state.shares.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        child: AppCard(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.loadedShares,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxHeight: 220,
                                ),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  itemCount: state.shares.length,
                                  itemBuilder: (context, index) {
                                    final share = state.shares[index];
                                    return ListTile(
                                      dense: true,
                                      leading: Icon(
                                        Icons.check_circle,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                      ),
                                      title: Text(
                                        context.l10n.emergencyShareItem(
                                          index + 1,
                                        ),
                                      ),
                                      subtitle: Text(
                                        share.value,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'monospace',
                                          fontSize: 12,
                                        ),
                                      ),
                                      trailing: IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.error,
                                        ),
                                        onPressed: () =>
                                            controller.removeShare(index),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppPasswordField(
                            controller: _newPassword,
                            label: context.l10n.newPassword,
                            errorText: state.passwordError == null
                                ? null
                                : _msg(state.passwordError!),
                            onChanged: (_) => controller.onPasswordChanged(
                              _newPassword.text,
                              _repeatPassword.text,
                            ),
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 12),
                          AppPasswordField(
                            controller: _repeatPassword,
                            label: context.l10n.repeatNewPassword,
                            onChanged: (_) => controller.onPasswordChanged(
                              _newPassword.text,
                              _repeatPassword.text,
                            ),
                            textInputAction: TextInputAction.done,
                          ),
                          if (state.errorKey != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _msg(state.errorKey!),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: state.canSubmit ? () => _submit() : null,
                            icon: state.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.restore),
                            label: Text(context.l10n.emergencyRestoreAction),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScanner(EmergencyRecoveryController c) {
    return MobileScanner(
      controller: _scanner,
      onDetect: (capture) {
        final code = capture.barcodes.first.rawValue;
        if (code == null || code.isEmpty) return;
        _handleShare(c, code);
      },
    );
  }

  void _syncScannerState() {
    final scanner = _scanner;
    if (scanner == null) return;

    if (_useScanner && !_scannerPaused) {
      unawaited(scanner.start());
    } else {
      unawaited(scanner.stop());
    }
  }

  Widget _buildFileLoader(EmergencyRecoveryController c) {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 16),
              Text(
                context.l10n.loadShareFile,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.selectShareFileHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.tonalIcon(
                onPressed: () => _loadFiles(c),
                icon: const Icon(Icons.file_open_outlined),
                label: Text(context.l10n.selectFiles),
              ),
              if (_scanner != null)
                TextButton.icon(
                  onPressed: () {
                    setState(() => _useScanner = true);
                    _syncScannerState();
                  },
                  icon: const Icon(Icons.qr_code_scanner),
                  label: Text(context.l10n.switchToScanner),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _addManualShare(EmergencyRecoveryController c) {
    final raw = _manualShare.text.trim();
    if (raw.isEmpty) return;

    final error = c.addShare(raw);
    if (error != null) {
      _toast(_msg(error), isError: true);
      return;
    }

    _manualShare.clear();
    final count = ref.read(emergencyRecoveryControllerProvider).shares.length;
    _toast(context.l10n.shareLoaded(count));
  }

  Future<void> _loadFiles(EmergencyRecoveryController c) async {
    try {
      final result = await FilePickerPlatform.instance.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt'],
        dialogTitle: context.l10n.selectShareFiles,
      );

      if (result.isEmpty) return;

      for (final file in result) {
        String? content;

        final bytes = await file.readAsBytes();

        if (bytes.isNotEmpty) {
          content = utf8.decode(bytes);
        } else if (file.path != null) {
          content = await File(file.path!).readAsString();
        }

        if (content == null) continue;

        final lines = content.split(RegExp(r'\r?\n'));
        for (final line in lines) {
          final trimmed = line.trim();
          if (trimmed.isEmpty) continue;
          _handleShare(c, trimmed);
        }
      }
    } catch (_) {
      if (mounted) {
        _toast(context.l10n.failedToLoadFile, isError: true);
      }
    }
  }

  void _handleShare(EmergencyRecoveryController c, String raw) {
    final error = c.addShare(raw);
    if (error != null) {
      _toast(_msg(error), isError: true);
      return;
    }

    final count = ref.read(emergencyRecoveryControllerProvider).shares.length;
    _toast(context.l10n.shareLoaded(count));

    if (_useScanner && _scanner != null) {
      _scannerPaused = true;
      unawaited(_scanner!.stop());

      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        _scannerPaused = false;

        final state = ref.read(emergencyRecoveryControllerProvider);
        if (_useScanner && state.shares.length < state.threshold) {
          unawaited(_scanner!.start());
        }
      });
    }
  }

  Future<void> _submit() async {
    final c = ref.read(emergencyRecoveryControllerProvider.notifier);
    final errorKey = await c.submit(
      newPassword: _newPassword.text,
      repeatPassword: _repeatPassword.text,
    );

    if (!mounted) return;

    if (errorKey == null) {
      _newPassword.clear();
      _repeatPassword.clear();
      _manualShare.clear();
      return;
    }

    _toast(_msg(errorKey), isError: true);
  }

  Future<void> _confirmNewMnemonic() async {
    final c = ref.read(emergencyRecoveryControllerProvider.notifier);
    final errorKey = await c.confirmNewMnemonic();

    if (!mounted) return;

    if (errorKey != null) {
      _toast(_msg(errorKey), isError: true);
      return;
    }

    final state = ref.read(emergencyRecoveryControllerProvider);
    if (!state.legacyDecisionRequired) {
      context.go('/login');
      return;
    }

    // P0 №5: kit был настроен — выбор regen/disable до закрытия flow.
    final outcome = await runLegacyKitDecisionFlow(
      context,
      regenerate: c.regenerateLegacyKit,
      disable: c.disableLegacyKit,
    );
    if (!mounted) return;

    switch (outcome) {
      case LegacyKitFlowOutcome.disabled:
        context.go('/login');
      case LegacyKitFlowOutcome.regenerated:
        break; // step 2 отрендерится через state.step
      case LegacyKitFlowOutcome.aborted:
        break;
    }
  }

  void _toast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError
              ? Theme.of(context).colorScheme.errorContainer
              : Theme.of(context).colorScheme.primaryContainer,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _msg(String key) => switch (key) {
    'fieldRequired' => context.l10n.fieldRequired,
    'passwordTooShort' => context.l10n.passwordTooShort,
    'passwordsDoNotMatch' => context.l10n.passwordsDoNotMatch,
    'invalidShareFormat' => context.l10n.invalidShareFormat,
    'shareHasBeenLoaded' => context.l10n.shareHasBeenLoaded,
    'duplicateShareIndex' => context.l10n.duplicateShareIndex,
    'recoveryNotEnoughShares' => context.l10n.recoveryNotEnoughShares,
    'recovery_invalid_key' => context.l10n.recoveryInvalidKey,
    'resetPasswordFailed' => context.l10n.resetPasswordFailed,
    'backupSaveFailed' => context.l10n.backupSaveFailed,
    'emergencyNotActive' => context.l10n.emergencyNotActive,
    'emergency_not_active' => context.l10n.emergencyNotActive,
    'kitRegenerationFailed' => context.l10n.kitRegenerationFailed,
    'kitDisableFailed' => context.l10n.kitDisableFailed,
    'legacyDisabledNoRecovery' => context.l10n.legacyDisabledNoRecovery,
    _ => context.l10n.resetPasswordFailed,
  };
}
