import 'package:material_ui/material_ui.dart';
import 'package:safebox/app/theme/app_durations.dart';
import 'package:safebox/app/theme/app_radius.dart';

class AppSkeletonList extends StatefulWidget {
  const AppSkeletonList({
    super.key,
    this.itemCount = 5,
    this.itemHeight = 88,
    this.padding = EdgeInsets.zero,
  });
  final int itemCount;
  final double itemHeight;
  final EdgeInsetsGeometry padding;

  @override
  State<AppSkeletonList> createState() => _AppSkeletonListState();
}

class _AppSkeletonListState extends State<AppSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmerCtl;
  late final Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerCtl = AnimationController(
      vsync: this,
      duration: AppDurations.shimmer,
    )..repeat();
    _shimmerAnim = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(parent: _shimmerCtl, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _shimmerCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerLow;
    final highlight = scheme.surfaceContainerHigh;
    return ListView.separated(
      padding: widget.padding,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => RepaintBoundary(
        child: _SkeletonAnimatedBuilder(
          animation: _shimmerAnim,
          builder: (context, child) {
            return Container(
              height: widget.itemHeight,
              decoration: BoxDecoration(
                borderRadius: AppRadius.all_md,
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [base, highlight, base],
                  stops: [
                    (_shimmerAnim.value - 0.3).clamp(0.0, 1.0),
                    _shimmerAnim.value.clamp(0.0, 1.0),
                    (_shimmerAnim.value + 0.3).clamp(0.0, 1.0),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SkeletonAnimatedBuilder extends StatelessWidget {
  const _SkeletonAnimatedBuilder({
    required this.animation,
    required this.builder,
  });
  final Animation<double> animation;
  final Widget Function(BuildContext, Widget?) builder;

  @override
  Widget build(BuildContext context) {
    return _SkeletonAnimatedWidget(animation: animation, builder: builder);
  }
}

class _SkeletonAnimatedWidget extends AnimatedWidget {
  const _SkeletonAnimatedWidget({
    required Animation<double> animation,
    required this.builder,
  }) : super(listenable: animation);
  final Widget Function(BuildContext, Widget?) builder;

  @override
  Widget build(BuildContext context) => builder(context, null);
}
