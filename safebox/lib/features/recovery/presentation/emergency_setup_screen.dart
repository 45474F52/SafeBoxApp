import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/features/recovery/application/emergency_setup_controller.dart';
import 'package:safebox/shared/widgets/app_card.dart';

class EmergencySetupScreen extends ConsumerWidget {
  const EmergencySetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(emergencySetupControllerProvider);
    final controller = ref.read(emergencySetupControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.emergencyAccessSetup)),
      body: AbsorbPointer(
        absorbing: state.isGenerating,
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                          onChanged: (v) =>
                              controller.setInactivityDays(v.round()),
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
                          onChanged: (v) =>
                              controller.setTotalShares(v.round()),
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
          ],
        ),
      ),
    );
  }

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(emergencySetupControllerProvider.notifier)
        .generate();
    if (!context.mounted) return;
    if (result.errorKey != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).emergencyGenerateFailed),
        ),
      );
      return;
    }
    context.push('/recovery/shares', extra: (result.shares, result.threshold));
  }
}
