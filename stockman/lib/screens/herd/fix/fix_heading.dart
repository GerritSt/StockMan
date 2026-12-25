import 'dart:math';

import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';

/// The heading of a part of the card, with the one button that shows what can be put right. The card stays
/// calm until someone taps it.
class FixHeading extends StatelessWidget {
  const FixHeading(
    this.title, {
    super.key,
    required this.button,
    required this.fixing,
    this.hints = 0,
    this.sign = Icons.edit_outlined,
    required this.onTap,
  });

  final String title, button;
  final bool fixing;

  /// How often someone tapped a line that has no button yet. Each time this button moves a little, so that
  /// the eye goes there.
  final int hints;

  /// The sign beside the words of the button.
  final IconData sign;

  /// Null for someone who may not put anything right here.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 56),
    padding: const EdgeInsets.fromLTRB(14, 6, 6, 0),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Expanded(child: Text(title, style: Look.heading)),
        if (onTap != null)
          TweenAnimationBuilder<double>(
            key: ValueKey(hints),
            tween: Tween(begin: hints == 0 ? 1 : 0, end: 1),
            duration: const Duration(milliseconds: 280),
            builder: (_, at, button) => Transform.scale(scale: 1 + 0.1 * sin(pi * at), child: button),
            child: WordButton(fixing ? tr('Done') : button, sign: fixing ? null : sign, onPressed: onTap!),
          ),
      ],
    ),
  );
}
