import 'package:flutter/material.dart';

import 'look.dart';

/// One thing that was done: the day, what, and small lines below it.
class DayRow extends StatelessWidget {
  const DayRow({super.key, required this.day, required this.title, this.lines = const [], this.onTap});

  final String day, title;
  final List<String> lines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Text(day, style: Look.plain.copyWith(color: Look.quiet)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Look.strong),
                for (final line in lines) Text(line, style: Look.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
