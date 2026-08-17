import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/additional_info.dart';

class DisabledWidget extends StatefulWidget {
  final Widget child;
  final String text;
  final String description;
  final bool isActive;
  final bool justDisable;
  final bool useBottomPadding;
  final Color? borderColor;
  final bool textOnTop;

  const DisabledWidget({
    super.key,
    required this.child,
    this.text = '',
    this.description = '',
    this.isActive = true,
    this.justDisable = false,
    this.useBottomPadding = true,
    this.borderColor,
    this.textOnTop = false,
  });

  @override
  State<StatefulWidget> createState() => _DisabledWidgetState();
}

class _DisabledWidgetState extends State<DisabledWidget> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: (widget.isActive || widget.justDisable) ? null : BoxDecoration(
        border: Border.all(color: widget.borderColor ?? Colors.orange[800]!),
        borderRadius: BorderRadius.circular(8.0),
      ),
      margin: (!widget.isActive && !widget.justDisable) ? EdgeInsets.symmetric(vertical: 8.0) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.textOnTop && (!widget.justDisable && !widget.isActive)) ...[
            Padding(
              padding: EdgeInsetsGeometry.only(left: 16.0, bottom: 8.0),
              child: AdditionalInfo(title: widget.text, description: widget.description),
            ),
          ],
          Opacity(
            opacity: widget.isActive ? 1.0 : 0.5,
            child: IgnorePointer(
              ignoring: !widget.isActive,
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                    primary: widget.isActive
                        ? Theme.of(context).colorScheme.primary
                        : Colors.grey.shade500,
                  ),
                ),
                child: widget.child,
              ),
            ),
          ),
          if (!widget.textOnTop && (!widget.justDisable && !widget.isActive)) ...[
            Padding(
              padding: EdgeInsetsGeometry.only(left: 16.0, bottom: 8.0),
              child: AdditionalInfo(title: widget.text, description: widget.description),
            ),
          ],
          if (!widget.justDisable && widget.useBottomPadding) const SizedBox(height: 24),
        ],
      ),
    );
  }
}
