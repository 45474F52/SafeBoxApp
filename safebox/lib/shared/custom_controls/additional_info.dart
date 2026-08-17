import 'package:flutter/material.dart';
import 'package:safebox/shared/custom_controls/expandable_text.dart';

class AdditionalInfo extends StatefulWidget {
  final String title;
  final String description;
  final Color? color;

  const AdditionalInfo({
    super.key,
    required this.title,
    required this.description,
    this.color,
  });

  @override
  State<StatefulWidget> createState() => _AdditionalInfoState();
}

class _AdditionalInfoState extends State<AdditionalInfo> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsGeometry.only(top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.block, color: widget.color ?? Colors.grey[600]),
              const SizedBox(width: 8.0),
              Expanded(
                flex: 1,
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16.0,
                    color: widget.color ?? Colors.grey[800],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4.0),
          ExpandableText(
            text: widget.description,
            style: TextStyle(fontSize: 12.5),
            maxExpandableLines: 10,
          ),
        ],
      ),
    );
  }
}
