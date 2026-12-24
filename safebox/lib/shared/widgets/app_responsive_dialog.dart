import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Диалог с размером min(maxWidth, 0.9·ширина окна) ×
/// min(maxHeight, 0.85·высота окна). Без клиппинга на низких окнах.
class AppResponsiveDialog extends StatelessWidget {
  const AppResponsiveDialog({
    super.key,
    required this.child,
    this.maxWidth = 800,
    this.maxHeight = 680,
  });

  final Widget child;
  final double maxWidth;
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Dialog(
      child: SizedBox(
        width: math.min(maxWidth, size.width * 0.9),
        height: math.min(maxHeight, size.height * 0.85),
        child: child,
      ),
    );
  }
}
