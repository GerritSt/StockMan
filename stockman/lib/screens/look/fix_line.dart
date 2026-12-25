import 'package:flutter/material.dart';

import 'look.dart';

/// One line that can open, for putting right what stands in it. Pressing and holding it can open it at once.
/// That is only quicker, because the button in words does the same.
class FixLine extends StatelessWidget {
  const FixLine({super.key, required this.child, this.open, this.onHold, this.onTap, this.side = 14});

  final Widget child;

  /// What stands below the line while it is open.
  final Widget? open;
  final VoidCallback? onHold, onTap;

  /// How far the words stand from the edge, so that they line up with the rest of the page.
  final double side;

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
            padding: EdgeInsets.only(left: side, right: side - 8),
            child: child,
          ),
        ),
        if (open case final open?) _InSight(side: side, child: open),
      ],
    ),
  );
}

/// Scrolls what just opened into view, and again when it grows.
class _InSight extends StatefulWidget {
  const _InSight({required this.side, required this.child});

  final double side;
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
    return Padding(padding: EdgeInsets.fromLTRB(widget.side, 0, widget.side, 14), child: widget.child);
  }
}
