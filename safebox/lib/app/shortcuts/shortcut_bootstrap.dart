import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:safebox/app/shortcuts/shortcut_handler.dart';

/// Ставится над MaterialApp.router. На Windows/Linux/iOS — пустышка.
class ShortcutBootstrap extends ConsumerStatefulWidget {
  const ShortcutBootstrap({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ShortcutBootstrap> createState() => _ShortcutBootstrapState();
}

class _ShortcutBootstrapState extends ConsumerState<ShortcutBootstrap> {
  @override
  void initState() {
    super.initState();
    if (!Platform.isAndroid) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaitedStart();
    });
  }

  void unawaitedStart() => ref.read(shortcutHandlerProvider).start();

  @override
  Widget build(BuildContext context) => widget.child;
}
