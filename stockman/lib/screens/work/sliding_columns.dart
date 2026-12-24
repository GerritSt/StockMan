import 'package:flutter/material.dart';

import '../look/look.dart';

/// Holds a table whose columns fit beside each other, or slide sideways when there are too many. Then half
/// a column shows at the edge, so that anyone sees there is more. The tags stay in view.
class SlidingColumns extends StatefulWidget {
  const SlidingColumns({super.key, required this.columns, required this.child});

  /// How many there are beside the tags.
  final int columns;

  /// Made of [ColumnsRow] and [StaysInView].
  final Widget child;

  @override
  State<SlidingColumns> createState() => _SlidingColumnsState();
}

class _SlidingColumnsState extends State<SlidingColumns> {
  final _slide = ScrollController();

  /// Narrower than this, a word such as Damaged can't be read.
  static const _least = 56.0;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, space) {
      final room = space.maxWidth - Look.tagColumn;
      final least = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3).scale(_least);
      if (room / widget.columns >= least) return widget.child;
      final wide = room / ((room / least - 0.5).floor() + 0.5);
      return _Slide(
        controller: _slide,
        columnWidth: wide,
        pageWidth: space.maxWidth,
        child: SingleChildScrollView(
          controller: _slide,
          scrollDirection: Axis.horizontal,
          physics: const ClampingScrollPhysics(),
          child: SizedBox(width: Look.tagColumn + widget.columns * wide, child: widget.child),
        ),
      );
    },
  );
}

/// What the rows need to know of the table that slides.
class _Slide extends InheritedWidget {
  const _Slide({
    required this.controller,
    required this.columnWidth,
    required this.pageWidth,
    required super.child,
  });

  final ScrollController controller;
  final double columnWidth, pageWidth;

  static _Slide? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_Slide>();

  @override
  bool updateShouldNotify(_Slide old) => columnWidth != old.columnWidth || pageWidth != old.pageWidth;
}

/// Something as wide as the page that doesn't slide away with the columns.
class StaysInView extends StatelessWidget {
  const StaysInView({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final slide = _Slide.of(context);
    if (slide == null) return child;
    return Align(
      alignment: Alignment.centerLeft,
      child: _Pinned(
        slide.controller,
        child: SizedBox(width: slide.pageWidth, child: child),
      ),
    );
  }
}

/// Moves along with the sliding, so that it stands still for the eye.
class _Pinned extends StatelessWidget {
  const _Pinned(this.controller, {required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: controller,
    child: child,
    builder: (context, child) =>
        Transform.translate(offset: Offset(controller.hasClients ? controller.offset : 0, 0), child: child),
  );
}

/// One line of the table: the tag, the red line, and the other columns.
class ColumnsRow extends StatelessWidget {
  const ColumnsRow({
    super.key,
    required this.height,
    this.colour = Look.background,
    required this.tag,
    required this.others,
  });

  final double height;

  /// Behind the tag, so that nothing shows through while the other columns slide under it.
  final Color colour;
  final Widget tag;
  final List<Widget> others;

  @override
  Widget build(BuildContext context) {
    final slide = _Slide.of(context);
    final first = Container(
      width: Look.tagColumn,
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: const BoxDecoration(
        border: Border(right: BorderSide(color: Look.tagLine)),
      ),
      child: tag,
    );
    return Container(
      constraints: BoxConstraints(minHeight: height),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: IntrinsicHeight(
        child: slide == null
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  first,
                  for (final column in others) Expanded(child: column),
                ],
              )
            // The tag is drawn last, over what slides below it.
            : Stack(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(width: Look.tagColumn),
                      for (final column in others) SizedBox(width: slide.columnWidth, child: column),
                    ],
                  ),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: 0,
                    child: _Pinned(
                      slide.controller,
                      child: Material(color: colour, child: first),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
