import 'package:flutter/material.dart';

import '../look/look.dart';

/// The signs that the pages of a session share: done, skipped, still to do, and look at this.

/// The round tick of a job that is done.
class DoneSign extends StatelessWidget {
  const DoneSign({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: Look.done, width: 2),
    ),
    child: const Icon(Icons.check, size: 18, color: Look.done, semanticLabel: 'Done'),
  );
}

/// The dash of a job that was left out.
class SkippedSign extends StatelessWidget {
  const SkippedSign({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 28,
    height: 28,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: Look.warningTint),
    child: const Icon(Icons.remove, size: 18, color: Look.warning, semanticLabel: 'Skipped'),
  );
}

/// A job that is still to do: a plus where something is typed, and an empty box where it is given.
class ToDoSign extends StatelessWidget {
  const ToDoSign({super.key, required this.typed});

  final bool typed;

  static const _edge = Color(0xFF7D8A6C);

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'To do',
    child: typed
        ? const CustomPaint(
            painter: _Dashes(),
            child: SizedBox(width: 52, height: 38, child: Icon(Icons.add, size: 20, color: Look.main)),
          )
        : Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              border: Border.all(color: _edge),
              borderRadius: BorderRadius.circular(7),
            ),
          ),
  );
}

/// The dashed edge of an empty place to fill.
class _Dashes extends CustomPainter {
  const _Dashes();

  @override
  void paint(Canvas canvas, Size size) {
    final edge = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)));
    final pen = Paint()
      ..color = ToDoSign._edge
      ..style = PaintingStyle.stroke;
    for (final line in edge.computeMetrics()) {
      for (var at = 0.0; at < line.length; at += 7) {
        canvas.drawPath(line.extractPath(at, at + 4), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => false;
}

/// One short line about something to look at.
class WarningLine extends StatelessWidget {
  const WarningLine(this.words, {super.key});

  final String words;

  @override
  Widget build(BuildContext context) => Text(
    words,
    style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w500),
  );
}

/// What was recorded or skipped, with a sign before it and a small line below it.
class Outcome extends StatelessWidget {
  const Outcome({super.key, required this.sign, required this.title, this.line = ''});

  final Widget sign;
  final String title, line;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      sign,
      const SizedBox(width: 9),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Look.heading.copyWith(fontSize: 17)),
            if (line.isNotEmpty) Text(line, style: Look.small.copyWith(fontSize: 14)),
          ],
        ),
      ),
    ],
  );
}
