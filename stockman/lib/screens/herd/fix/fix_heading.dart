import 'dart:math';

import 'package:flutter/material.dart';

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
    required this.onTap,
  });

  final String title, button;
  final bool fixing;

  /// How often someone tapped a line that has no button yet. Each time this button moves a little, so that
  /// the eye goes there.
  final int hints;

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
            child: WordButton(
              fixing ? 'Done' : button,
              sign: fixing ? null : Icons.edit_outlined,
              onPressed: onTap!,
            ),
          ),
      ],
    ),
  );
}

/// One line of the card that can be opened. Pressing and holding it opens it at once. That is only quicker,
/// because the button in words does the same.
class FixLine extends StatelessWidget {
  const FixLine({super.key, required this.child, this.open, this.onHold, this.onTap});

  final Widget child;

  /// What stands below the line while it is open.
  final Widget? open;
  final VoidCallback? onHold, onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: open == null ? Look.background : Look.picked,
    shape: const Border(top: BorderSide(color: Look.line)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onLongPress: onHold,
          onTap: onTap,
          // The button in the line says it already.
          excludeFromSemantics: true,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.only(left: 14, right: 6),
            child: child,
          ),
        ),
        if (open case final open?) _InSight(child: open),
      ],
    ),
  );
}

/// Scrolls what just opened into view, and again when it grows.
class _InSight extends StatefulWidget {
  const _InSight({required this.child});

  final Widget child;

  @override
  State<_InSight> createState() => _InSightState();
}

class _InSightState extends State<_InSight> {
  double _height = 0;

  void _look() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final height = context.size?.height ?? 0;
    if (height <= _height) return;
    _height = height;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 200),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  });

  @override
  Widget build(BuildContext context) {
    _look();
    return Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 14), child: widget.child);
  }
}
