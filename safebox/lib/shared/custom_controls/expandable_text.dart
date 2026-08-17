import 'package:flutter/material.dart';

class ExpandableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Color? color;
  final double buttonSpace;
  final int maxExpandableLines;

  const ExpandableText({
    super.key,
    required this.text,
    this.style,
    this.color,
    this.buttonSpace = 30.0,
    this.maxExpandableLines = 5,
  });

  @override
  State<StatefulWidget> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;
  bool _isTruncated = false;
  double? _lastMaxWidth;

  void _checkTruncation(double maxWidth) {
    final textSpan = TextSpan(text: widget.text, style: widget.style);

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '...',
    )..layout(maxWidth: maxWidth - widget.buttonSpace);

    if (_isTruncated != textPainter.didExceedMaxLines) {
      setState(() {
        _isTruncated = textPainter.didExceedMaxLines;
      });
    }
  }

  void _toggleExpansion() => setState(() => _isExpanded = !_isExpanded);

  @override
  Widget build(BuildContext context) {
    final fontSize = widget.style?.fontSize ?? 14.0;
    final lineHeight = widget.style?.height ?? 1.2;
    final maxBoxHeight = fontSize * lineHeight * widget.maxExpandableLines;

    return LayoutBuilder(
      builder: (context, constraints) {
        if (_lastMaxWidth != constraints.maxWidth) {
          _lastMaxWidth = constraints.maxWidth;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _checkTruncation(constraints.maxWidth);
          });
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: _isExpanded ? maxBoxHeight : fontSize * lineHeight * 1.5,
                  ),
                  child: SingleChildScrollView(
                    physics: _isExpanded ? const BouncingScrollPhysics() : const NeverScrollableScrollPhysics(),
                    child: Text(
                      widget.text,
                      maxLines: _isExpanded ? null : 1,
                      overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                      style: widget.style?.color == null
                          ? widget.style?.copyWith(
                              color: (!_isExpanded && _isTruncated)
                                  ? Colors.grey[800]
                                  : Colors.grey[600],
                            )
                          : widget.style,
                    ),
                  ),
                ),
              ),
            ),

            if (_isTruncated)
              IconButton(
                onPressed: _toggleExpansion,
                icon: Icon(
                  _isExpanded ? Icons.expand_less : Icons.expand_more,
                  color: widget.color,
                ),
              ),
          ],
        );
      },
    );
  }
}
