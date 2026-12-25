import 'package:flutter/material.dart';

import 'look.dart';

/// The heading of a list in two parts, such as Going and Staying, with how many are in this part.
class CountHeading extends StatelessWidget {
  const CountHeading(this.title, this.count, {super.key, this.end});

  final String title;
  final int count;

  /// What stands above a column at the end of the rows.
  final Widget? end;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Look.tint,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DoubleLine(),
        Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.only(left: Look.boxSide),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Look.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text('$title  $count', style: Look.heading.copyWith(fontSize: 18, color: Look.main)),
                ),
              ),
              ?end,
            ],
          ),
        ),
      ],
    ),
  );
}
