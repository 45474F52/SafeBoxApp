import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/sync/notification_toast.dart';

final class SyncToast extends StatefulWidget {
  final int initialSeconds;
  final VoidCallback onDismissed;
  final VoidCallback onTap;

  const SyncToast({
    super.key,
    required this.initialSeconds,
    required this.onDismissed,
    required this.onTap,
  });
  
  @override
  State<StatefulWidget> createState() => _SyncToastState();
}

final class _SyncToastState extends State<SyncToast> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.paddingOf(context).top + 10.0,
      left: 10.0,
      right: 10.0,
      child: Material(
        color: Colors.transparent,
        child: SlideTransition(
          position: _offsetAnimation,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsetsGeometry.all(0.0),
              child: Dismissible(
                key: UniqueKey(),
                direction: DismissDirection.horizontal,
                onDismissed: (_) => widget.onDismissed(),
                child: NotificationToast(
                  initialSeconds: widget.initialSeconds,
                  onDismiss: _hideAndDismiss,
                  onTap: widget.onTap,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _hideAndDismiss() async {
    if (_controller.isAnimating) {
      return;
    }
    await _controller.reverse();
    widget.onDismissed();
  }
}