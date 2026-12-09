import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/domain/repositories/emergency_access_repository.dart';
import 'package:safebox/features/recovery/application/emergency_setup_controller.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_card.dart';
import 'package:safebox/shared/widgets/app_confirm_dialog.dart';

class EmergencySetupScreen extends ConsumerWidget {
  const EmergencySetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(emergencySetupControllerProvider);
    final controller = ref.read(emergencySetupControllerProvider.notifier);
    final active = ref.watch(emergencyAccessConfigProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.emergencyAccessSetup)),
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
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.emergencyInactivityPeriod,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: state.inactivityDays.toDouble(),
                      min: 7,
                      max: 90,
                      divisions: 83,
                      label: l10n.emergencyDaysLabel(state.inactivityDays),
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
                      l10n.emergencyNumberOfShares,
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
                      l10n.emergencyThreshold,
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
                  l10n.emergencySharesExplanation(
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
                label: Text(l10n.emergencyGenerateAction),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final errorKey = await ref
        .read(emergencySetupControllerProvider.notifier)
        .generate();
    if (!context.mounted) return;
    if (errorKey != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.emergencyGenerateFailed)));
      return;
    }
    context.push('/recovery/shares');
  }

  Future<void> _disable(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AppConfirmDialog(
        title: l10n.emergencyDisableConfirmTitle,
        message: l10n.emergencyDisableConfirmMessage,
        confirmLabel: l10n.emergencyDisableAction,
        cancelLabel: l10n.cancel,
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
              ? l10n.emergencyDisabledMsg
              : l10n.emergencyDisableFailed,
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
    final l10n = AppLocalizations.of(context);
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
                  l10n.emergencyStatusActive(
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
            label: Text(l10n.emergencyDisableAction),
          ),
        ],
      ),
    );
  }
}
