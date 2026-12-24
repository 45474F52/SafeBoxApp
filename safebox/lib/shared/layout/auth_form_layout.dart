import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/auth_layout.dart';
import 'package:safebox/shared/layout/responsive_builder.dart';

class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CenteredScrollLayout(
      maxWidth: AuthLayout.maxWidth,
      padding: const EdgeInsets.all(24.0),
      child: child,
    );
  }
}
