import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../look/ear_tag.dart';
import '../../look/look.dart';

/// The number and colour of each tag, for the last look before cattle join or leave the herd.
class TagsInSheet extends StatelessWidget {
  const TagsInSheet(this.tags, {super.key});

  final List<(String, String)> tags;

  static const _atMost = 12;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final (tag, colour) in tags.take(_atMost)) EarTag(tag: tag, colour: colour, width: 50),
      if (tags.length > _atMost) Text(tr('and {n} more', {'n': tags.length - _atMost}), style: Look.small),
    ],
  );
}
