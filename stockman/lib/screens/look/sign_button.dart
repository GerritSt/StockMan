import 'package:flutter/material.dart';

import 'choices.dart';
import 'look.dart';

/// A button with a sign above its name, such as Dip or Count.
class SignButton extends StatelessWidget {
  const SignButton(this.name, this.sign, this.onTap, {super.key});

  final String name;
  final IconData sign;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    style: OutlinedButton.styleFrom(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
      minimumSize: const Size(48, 66),
      foregroundColor: Look.text,
    ),
    onPressed: onTap,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(sign, color: Look.main),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(name, style: Look.strong.copyWith(fontSize: 14.5)),
        ),
      ],
    ),
  );
}

/// These buttons in rows of three.
class SignButtons extends StatelessWidget {
  const SignButtons(this.buttons, {super.key});

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(12),
    child: BoxGrid(inRow: 3, gap: 7, children: buttons),
  );
}
