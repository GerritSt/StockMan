import 'package:flutter/material.dart';

import '../../words/words.dart';

/// The colours an ear tag can have: the tag itself, its edge and its number.
const tagColours = <String, TagColour>{
  'blue': TagColour(Color(0xFFBFD6E4), Color(0xFF7FA6BC), Color(0xFF17303F)),
  'yellow': TagColour(Color(0xFFF6DA7C), Color(0xFFCFA93A), Color(0xFF40300A)),
  'green': TagColour(Color(0xFFC2D9A4), Color(0xFF8DAF66), Color(0xFF23360F)),
  'white': TagColour(Color(0xFFFFFFFF), Color(0xFF8C9A78), Color(0xFF1D2414)),
  'orange': TagColour(Color(0xFFF3A65A), Color(0xFFC47320), Color(0xFF3A1E05)),
  'red': TagColour(Color(0xFFD9695C), Color(0xFFA53F33), Color(0xFFFFFFFF)),
  'pink': TagColour(Color(0xFFF2B3C6), Color(0xFFCC7F98), Color(0xFF451526)),
  'purple': TagColour(Color(0xFFB9A3D6), Color(0xFF8A6FB0), Color(0xFF291647)),
  'brown': TagColour(Color(0xFFA97E5B), Color(0xFF7C5636), Color(0xFFFFFFFF)),
  'black': TagColour(Color(0xFF3A3D38), Color(0xFF1B1D1A), Color(0xFFFFFFFF)),
  'grey': TagColour(Color(0xFFCBCDC6), Color(0xFF92968B), Color(0xFF262825)),
};

class TagColour {
  const TagColour(this.fill, this.edge, this.number);

  final Color fill, edge, number;
}

/// The ear tag of an animal, wherever one is named. Always with its colour, because 0017 and 17 can both
/// be in the herd. An animal without a tag shows "No tag".
///
/// It grows with the text size of the phone, up to 1.3 times.
class EarTag extends StatelessWidget {
  const EarTag({super.key, required this.tag, required this.colour, this.width = 50});

  final String tag, colour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(width);
    final paint = tagColours[colour] ?? tagColours['white']!;
    final none = tag.isEmpty;
    return SizedBox(
      width: size,
      height: size * 55 / 60,
      child: CustomPaint(
        painter: _TagShape(paint.fill, paint.edge, dashed: none),
        child: Padding(
          // Below the hole, and a little free at the sides.
          padding: EdgeInsets.fromLTRB(size / 15, size / 4, size / 15, size / 20),
          child: Center(
            // A long number is made smaller rather than cut off.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                none ? tr('No tag') : tag,
                semanticsLabel: none
                    ? tr('No tag')
                    : tr('{tag}, {colour} tag', {'tag': tag, 'colour': tr(colour)}),
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * _letters / 60,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  color: paint.number,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  double get _letters => switch (tag.length) {
    0 => 15,
    <= 3 => 22,
    4 => 19,
    5 => 15,
    _ => 13,
  };
}

/// A tag without a number, to pick a colour with.
class BlankTag extends StatelessWidget {
  const BlankTag({super.key, required this.colour, this.width = 32});

  final String colour;
  final double width;

  @override
  Widget build(BuildContext context) {
    final paint = tagColours[colour] ?? tagColours['white']!;
    return CustomPaint(size: Size(width, width * 55 / 60), painter: _TagShape(paint.fill, paint.edge));
  }
}

/// Only the outline: the sign for the herd, and with a plus for one more colour.
class TagOutline extends StatelessWidget {
  const TagOutline({super.key, required this.colour, this.width = 32, this.plus = false, this.line = 4});

  final Color colour;
  final double width;
  final bool plus;

  /// How thick the line is on a tag 60 wide.
  final double line;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(width, width * 55 / 60),
    painter: _TagShape(null, colour, dashed: plus, line: plus ? 2.5 : line, hole: !plus),
    child: plus
        ? SizedBox(
            width: width,
            height: width * 55 / 60,
            child: Icon(Icons.add, size: width * 0.55, color: colour),
          )
        : null,
  );
}

/// Draws a tag. The numbers are those of the drawing in the design, which is 60 wide and 55 high.
class _TagShape extends CustomPainter {
  const _TagShape(this.fill, this.edge, {this.dashed = false, this.line = 1.5, this.hole = true});

  final Color? fill;
  final Color edge;
  final bool dashed, hole;
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 60);
    final shape = Path()
      ..moveTo(17, 2)
      ..lineTo(43, 2)
      ..lineTo(58, 15)
      ..lineTo(58, 49)
      ..arcToPoint(const Offset(54, 53), radius: const Radius.circular(4))
      ..lineTo(6, 53)
      ..arcToPoint(const Offset(2, 49), radius: const Radius.circular(4))
      ..lineTo(2, 15)
      ..close();
    final pen = Paint()
      ..color = edge
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = line;
    if (fill != null) canvas.drawPath(shape, Paint()..color = fill!);
    canvas.drawPath(dashed ? dashes(shape) : shape, pen);
    if (!hole || dashed) return;
    if (fill != null) canvas.drawCircle(const Offset(30, 10), 3.2, Paint()..color = Colors.white);
    canvas.drawCircle(const Offset(30, 10), 3.2, pen..strokeWidth = line * 2 / 3);
  }

  @override
  bool shouldRepaint(_TagShape old) => fill != old.fill || edge != old.edge || dashed != old.dashed;
}

/// Cuts a line into dashes. An edge of dashes means that something can still be filled in.
Path dashes(Path path, {double dash = 5, double gap = 4}) {
  final cut = Path();
  for (final line in path.computeMetrics()) {
    for (var at = 0.0; at < line.length; at += dash + gap) {
      cut.addPath(line.extractPath(at, at + dash), Offset.zero);
    }
  }
  return cut;
}
