import 'package:flutter/material.dart';

/// The number of an animal, wherever one is named. Always with its colour.
class EarTag extends StatelessWidget {
  const EarTag({super.key, required this.tag, required this.colour});

  final String tag, colour;

  @override
  Widget build(BuildContext context) =>
      Text(tag, semanticsLabel: '$tag, $colour tag', style: Theme.of(context).textTheme.titleLarge);
}
