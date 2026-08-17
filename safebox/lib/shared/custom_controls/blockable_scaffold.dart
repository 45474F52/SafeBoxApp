import 'package:flutter/material.dart';

class BlockableScaffold extends StatelessWidget {
  final bool blocked;
  final String? title;
  final Widget body;
  final List<Widget>? actions;
  
  const BlockableScaffold({
    super.key,
    required this.blocked,
    this.title,
    required this.body,
    this.actions,
  });
  
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !blocked,
      child: Scaffold(
        appBar: AppBar(
          title: title != null ? Text(title!) : null,
          actions: actions,
          automaticallyImplyLeading: !blocked,
        ),
        body: IgnorePointer(
          ignoring: blocked,
          child: body,
        ),
      ),
    );
  }
}