import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_radius.dart';
import 'package:safebox/app/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({super.key, required this.child, this.padding, this.onTap});
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.all_md),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.all_md,
        child: Padding(padding: padding ?? AppSpacing.all_lg, child: child),
      ),
    );
  }
}
