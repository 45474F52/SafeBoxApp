import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'breakpoints.dart';

typedef ResponsiveWidgetBuilder =
    Widget Function(BuildContext context, BoxConstraints constraints);

class ResponsiveBuilder extends StatelessWidget {
  const ResponsiveBuilder({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  final ResponsiveWidgetBuilder mobile;
  final ResponsiveWidgetBuilder? tablet;
  final ResponsiveWidgetBuilder? desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        if (Breakpoints.isWide(w) && desktop != null) {
          return desktop!(context, constraints);
        }
        if (Breakpoints.isTabletOrWider(w) && tablet != null) {
          return tablet!(context, constraints);
        }
        return mobile(context, constraints);
      },
    );
  }
}

/// Центрирует child и ограничивает ширину maxWidth на ЛЮБОЙ ширине окна.
/// На узких экранах (доступная ширина < maxWidth) визуально no-op.
/// В скролл-контейнере прижимает к верху, в body — растягивает по высоте.
class CenteredFormLayout extends StatelessWidget {
  const CenteredFormLayout({
    super.key,
    required this.child,
    this.maxWidth = 600,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Скролл-версия CenteredFormLayout: центрирует по ОБЕИМ осям,
/// если контент короче вьюпорта; иначе — обычный скролл с верха.
class CenteredScrollLayout extends StatelessWidget {
  const CenteredScrollLayout({
    super.key,
    required this.child,
    this.maxWidth = 600,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minHeight = math.max(
          0.0,
          constraints.maxHeight - padding.vertical,
        );
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}
