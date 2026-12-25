import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:safebox/app/l10n/l10n_extension.dart';
import 'package:safebox/app/providers/providers.dart';
import 'package:safebox/domain/entities/emergency_access_config.dart';
import 'package:safebox/features/recovery/application/emergency_setup_controller.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';
import 'package:safebox/shared/widgets/app_error_retry.dart';

class EmergencySetupScreen extends ConsumerWidget {
  const EmergencySetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configAsync = ref.watch(emergencyAccessConfigProvider);
    if (configAsync.hasError) {
      return Scaffold(
        appBar: AppBar(title: Text(context.l10n.emergencyAccessSetup)),
        body: AppErrorRetry(
          message: context.l10n.emergencyConfigLoadFailed,
          retryLabel: context.l10n.commonRetry,
          onRetry: () => ref.invalidate(emergencyAccessConfigProvider),
        ),
      );
    }
    final active = configAsync.value;
    final state = ref.watch(emergencySetupControllerProvider);
    final controller = ref.read(emergencySetupControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.emergencyAccessSetup)),
      body: AbsorbPointer(
        absorbing: state.isGenerating,
        child: CenteredScrollLayout(
          maxWidth: 640,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (active != null && active.isEnabled) ...[
                _ActiveStatusCard(
                  inactivityDays: active.inactivityDays,
                  threshold: active.threshold,
                  totalShares: active.totalShares,
                  busy: state.isGenerating,
                  onDisable: () => _disable(context, ref),
                ),
                const SizedBox(height: 16),
                _CheckInCard(config: active, busy: state.isGenerating),
                const SizedBox(height: 16),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.emergencyInactivityPeriod,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: state.inactivityDays.toDouble(),
                      min: 7,
                      max: 90,
                      divisions: 83,
                      label: context.l10n.emergencyDaysLabel(
                        state.inactivityDays,
                      ),
                      onChanged: (v) => controller.setInactivityDays(v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.emergencyNumberOfShares,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Slider(
                      value: state.totalShares.toDouble(),
                      min: 3,
                      max: 9,
                      divisions: 6,
                      label: '${state.totalShares}',
                      onChanged: (v) => controller.setTotalShares(v.round()),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      context.l10n.emergencyThreshold,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Slider(
                      value: state.threshold.toDouble(),
                      min: 2,
                      max: state.totalShares.toDouble(),
                      divisions: state.totalShares - 2,
                      label: '${state.threshold}',
                      onChanged: (v) => controller.setThreshold(v.round()),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Text(
                  context.l10n.emergencySharesExplanation(
                    state.threshold,
                    state.totalShares,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: state.isGenerating
                    ? null
                    : () => _generate(context, ref),
                icon: state.isGenerating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.qr_code),
                label: Text(context.l10n.emergencyGenerateAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final errorKey = await ref
        .read(emergencySetupControllerProvider.notifier)
        .generate();
    if (!context.mounted) return;
    if (errorKey != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.emergencyGenerateFailed)),
      );
      return;
    }
    context.push('/recovery/shares');
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: context.l10n.emergencyDisableConfirmTitle,
        message: context.l10n.emergencyDisableConfirmMessage,
        confirmLabel: context.l10n.emergencyDisableAction,
        cancelLabel: context.l10n.cancel,
        icon: Icons.block_outlined,
        destructive: true,
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final errorKey = await ref
        .read(emergencySetupControllerProvider.notifier)
        .disable();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errorKey == null
              ? context.l10n.emergencyDisabledMsg
              : context.l10n.emergencyDisableFailed,
        ),
      ),
    );
  }
}

class _ActiveStatusCard extends StatelessWidget {
  const _ActiveStatusCard({
    required this.inactivityDays,
    required this.threshold,
    required this.totalShares,
    required this.busy,
    required this.onDisable,
  });

  final int inactivityDays;
  final int threshold;
  final int totalShares;
  final bool busy;
  final VoidCallback onDisable;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: scheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.emergencyStatusActive(
                    inactivityDays,
                    threshold,
                    totalShares,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: busy ? null : onDisable,
            icon: const Icon(Icons.block_outlined),
            label: Text(context.l10n.emergencyDisableAction),
          ),
        ],
      ),
    );
  }
}

class _CheckInCard extends ConsumerWidget {
  const _CheckInCard({required this.config, required this.busy});

  final EmergencyAccessConfig config;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = config.lastCheckInAt;
    final lastText = last == null
        ? context.l10n.checkInNever
        : context.l10n.checkInLast(
            DateFormat('dd.MM.yyyy HH:mm').format(last.toLocal()),
          );
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.favorite_border),
            title: Text(context.l10n.checkInTitle),
            subtitle: Text(context.l10n.checkInHint(config.inactivityDays)),
            value: config.checkInEnabled,
            onChanged: busy ? null : (value) => _toggle(context, ref, value),
          ),
          if (config.checkInEnabled)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lastText,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.tonalIcon(
                    onPressed: busy ? null : () => _checkIn(context, ref),
                    icon: const Icon(Icons.favorite),
                    label: Text(context.l10n.checkInButton),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref, bool value) async {
    final errorKey = await ref
        .read(emergencySetupControllerProvider.notifier)
        .setCheckInEnabled(value);
    if (!context.mounted || errorKey == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.checkInFailed)));
  }

  Future<void> _checkIn(BuildContext context, WidgetRef ref) async {
    final errorKey = await ref
        .read(emergencySetupControllerProvider.notifier)
        .checkIn();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          errorKey == null
              ? context.l10n.checkInUpdated
              : context.l10n.checkInFailed,
        ),
      ),
    );
  }
}
