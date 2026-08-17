import 'package:flutter/material.dart';

final class LayoutChanger extends StatelessWidget {
  final Map<double, WidgetBuilder> layouts;
  final Widget defaultLayout;
  final bool useScreenWidth;

  const LayoutChanger({
    super.key,
    required this.layouts,
    required this.defaultLayout,
    this.useScreenWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!useScreenWidth) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return _getLayout(constraints.maxWidth, context);
        },
      );
    } else {
      final screenWidth = MediaQuery.of(context).size.width;
      return _getLayout(screenWidth, context);
    }
  }

  Widget _getLayout(double width, BuildContext context) {
    final sortedBreakpoints = layouts.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    for (final breakpoint in sortedBreakpoints) {
      if (width >= breakpoint) {
        return layouts[breakpoint]!(context);
      }
    }

    return defaultLayout;
  }
}