import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/l10n/app_localizations.dart';
import 'package:safebox/shared/layout/breakpoints.dart';
import 'package:safebox/shared/widgets/app_empty_state.dart';

/// Master-detail: на широких экранах (>=1024) master слева, detail справа.
/// На узких — только master. detailBuilder вызывается ТОЛЬКО в wide-режиме
/// при hasDetail=true: контроллеры правой панели не создаются на узких.
class MasterDetailScaffold extends StatelessWidget {
  const MasterDetailScaffold({
    super.key,
    required this.master,
    required this.hasDetail,
    required this.detailBuilder,
  });

  final Widget master;
  final bool hasDetail;
  final WidgetBuilder detailBuilder;

  static double masterWidth(double total) => (total * 0.38).clamp(320.0, 560.0);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!Breakpoints.isWide(constraints.maxWidth)) return master;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: masterWidth(constraints.maxWidth), child: master),
            const VerticalDivider(thickness: 1, width: 1),
            Expanded(
              child: hasDetail ? detailBuilder(context) : _DetailPlaceholder(),
            ),
          ],
        );
      },
    );
  }
}

class _DetailPlaceholder extends StatelessWidget {
  const _DetailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.vertical_split,
      title: AppLocalizations.of(context).detailSelectTitle,
    );
  }
}
