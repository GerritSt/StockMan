import 'package:flutter/material.dart';

import '../look/look.dart';
import 'job_line.dart';
import 'signs.dart';

/// The job that the number pad types for: the weight in large numbers, with one line below it.
class WeightLine extends StatelessWidget {
  const WeightLine(
    this.name, {
    super.key,
    required this.typed,
    required this.unit,
    required this.warning,
    required this.below,
    required this.action,
    required this.onAction,
  });

  final String name, typed;
  final String? unit;

  /// What is wrong with it. It stands in the place of [below].
  final String? warning;

  /// Such as the last weight.
  final String below;

  /// What a tap on the name does, such as Skip.
  final String? action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final large = Look.heading.copyWith(fontSize: 30, height: 1.1);
    return JobLine(
      name,
      lit: true,
      action: action,
      onAction: onAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: typed.isEmpty ? '0.0' : typed,
              style: typed.isEmpty ? large.copyWith(color: const Color(0xFF8A927F)) : large,
              children: [
                TextSpan(
                  text: ' $unit',
                  style: Look.plain.copyWith(color: Look.quiet, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
          if (warning case final warning?)
            WarningLine(warning)
          else
            Text(below, style: Look.small.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}
