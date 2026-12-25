import 'package:flutter/material.dart';

import 'look.dart';

/// A small action beside a line, as an underlined word without an edge. The place to tap is as large as that of
/// any button. What saves something is a full button instead.
class WordButton extends StatelessWidget {
  const WordButton(this.words, {super.key, required this.onPressed, this.sign, this.label, this.colour});

  final String words;

  /// Null while it can't be tapped. The word is then quiet, without a line under it.
  final VoidCallback? onPressed;
  final IconData? sign;

  /// What a screen reader says, when the word alone doesn't tell which line it belongs to.
  final String? label;

  /// For words on a photo.
  final Color? colour;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sign != null) ...[Icon(sign, size: 19), const SizedBox(width: 6)],
        Flexible(
          child: Text(
            words,
            semanticsLabel: label,
            style: Look.strong.copyWith(
              color: onPressed == null ? Look.quiet : colour ?? Look.main,
              decoration: onPressed == null ? null : TextDecoration.underline,
              decorationColor: colour ?? Look.main,
            ),
          ),
        ),
      ],
    ),
  );
}
