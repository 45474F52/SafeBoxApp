import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/core/logging/app_logger.dart';
import 'package:safebox/domain/entities/password_item.dart';
import 'package:safebox/domain/security/security_report.dart';
import 'package:safebox/features/security_analysis/application/security_analysis_controller.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';
import 'package:safebox/shared/widgets/app_skeleton_list.dart';

final class SecurityAnalysisScreen extends ConsumerWidget {
  const SecurityAnalysisScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(securityAnalysisControllerProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.securityAnalysisTitle)),
      body: state.when(
        data: (report) => _Body(report: report),
        loading: () => AppSkeletonList(),
        error: (e, _) => _ErrorView(
          onRetry: () {
            ref.read(securityAnalysisControllerProvider.notifier).refresh();
          },
        ),
      ),
    );
  }
}

final class _Body extends StatelessWidget {
  const _Body({required this.report});
  final SecurityReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return CenteredFormLayout(
      maxWidth: 900,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _ScoreHeader(report: report),
          const SizedBox(height: 24),
          _Section(
            title: l10n.securitySectionWeak,
            items: report.weak,
            accent: Theme.of(context).colorScheme.error,
          ),
          _Section(
            title: l10n.securitySectionReused,
            items: report.reused,
            accent: Colors.orange,
          ),
          _Section(
            title: l10n.securitySectionCompromised,
            items: report.compromised,
            accent: Colors.deepOrange,
          ),
          _Section(
            title: l10n.securitySectionOld,
            items: report.old,
            accent: Colors.amber.shade800,
          ),
          const SizedBox(height: 16),
          _Recommendations(l10n: l10n),
        ],
      ),
    );
  }
}

final class _ScoreHeader extends StatelessWidget {
  const _ScoreHeader({required this.report});
  final SecurityReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      children: [
        // Multi-segment circular indicator
        SizedBox(
          width: 140,
          height: 140,
          child: CustomPaint(
            painter: _SegmentedCirclePainter(
              segments: [
                _Segment(
                  count: report.weak.length,
                  color: theme.colorScheme.error,
                  label: l10n.securitySectionWeak,
                ),
                _Segment(
                  count: report.reused.length,
                  color: Colors.orange,
                  label: l10n.securitySectionReused,
                ),
                _Segment(
                  count: report.compromised.length,
                  color: Colors.deepOrange,
                  label: l10n.securitySectionCompromised,
                ),
                _Segment(
                  count: report.old.length,
                  color: Colors.amber.shade800,
                  label: l10n.securitySectionOld,
                ),
                _Segment(
                  count: report.goodCount,
                  color: Colors.green,
                  label: l10n.securityGoodPasswords(
                    report.goodCount,
                    report.total,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Summary text
        Text(
          l10n.securityGoodPasswords(report.goodCount, report.total),
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        // Legend
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _LegendItem(
              color: theme.colorScheme.error,
              label: '${l10n.securitySectionWeak}: ${report.weak.length}',
            ),
            _LegendItem(
              color: Colors.orange,
              label: '${l10n.securitySectionReused}: ${report.reused.length}',
            ),
            _LegendItem(
              color: Colors.deepOrange,
              label:
                  '${l10n.securitySectionCompromised}: ${report.compromised.length}',
            ),
            _LegendItem(
              color: Colors.amber.shade800,
              label: '${l10n.securitySectionOld}: ${report.old.length}',
            ),
            _LegendItem(
              color: Colors.green,
              label: l10n.securityGoodPasswords(report.goodCount, report.total),
            ),
          ],
        ),
      ],
    );
  }
}

final class _Segment {
  const _Segment({
    required this.count,
    required this.color,
    required this.label,
  });
  final int count;
  final Color color;
  final String label;
}

final class _SegmentedCirclePainter extends CustomPainter {
  _SegmentedCirclePainter({required this.segments})
    : total = segments.fold(0, (sum, s) => sum + s.count);

  final List<_Segment> segments;
  final int total;

  @override
  void paint(Canvas canvas, Size size) {
    if (total == 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = radius * 0.25;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double startAngle = -90 * 3.14159 / 180; // Start from top

    for (final segment in segments) {
      if (segment.count == 0) continue;

      final sweepAngle = (segment.count / total) * 2 * 3.14159;
      paint.color = segment.color;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

final class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

final class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.items,
    required this.accent,
  });
  final String title;
  final List<PasswordItem> items;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$title (${items.length})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: (items.length * 64).clamp(0.0, 320.0).toDouble(),
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (_, i) =>
                  _PasswordTile(key: ValueKey(items[i].id), item: items[i]),
            ),
          ),
        ],
      ),
    );
  }
}

final class _PasswordTile extends ConsumerWidget {
  const _PasswordTile({super.key, required this.item});
  final PasswordItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final subtitle = item.url.isNotEmpty ? item.url : item.login;
    return ListTile(
      leading: const Icon(Icons.vpn_key_outlined),
      title: Text(item.title.isNotEmpty ? item.title : item.login),
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
      trailing: TextButton(
        onPressed: () {
          try {
            context.go('/vault/passwords/edit?id=${item.id}');
          } catch (e, st) {
            AppLogger.error(
              'ANALYSIS ERR: ${e.toString()}. STACKTRACE: ${st.toString()}',
            );
          }
        },
        child: Text(l10n.securityGoToEdit),
      ),
    );
  }
}

final class _Recommendations extends StatelessWidget {
  const _Recommendations({required this.l10n});
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.securityRecommendationsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text('• ${l10n.securityRecWeak}'),
            Text('• ${l10n.securityRecReused}'),
            Text('• ${l10n.securityRecCompromised}'),
            Text('• ${l10n.securityRecOld}'),
          ],
        ),
      ),
    );
  }
}

final class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(AppLocalizations.of(context).retry),
          ),
        ],
      ),
    );
  }
}
