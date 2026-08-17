import 'package:flutter/material.dart';

final class EmptyListInfo extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color? color;
  final double size;

  const EmptyListInfo({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.color,
    this.size = 80.0,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: size, color: color ?? Colors.grey.withAlpha(127)),
          const SizedBox(height: 16.0),
          Text(
            title,
            style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 40.0,
              vertical: 8.0,
            ),
            child: Text(description, textAlign: TextAlign.center),
          ),
        ],
      ),
    );
  }
}
