import 'dart:math';

import 'package:flutter/material.dart';

import '../../../farm/list/farmer_words.dart';
import '../../../farm/list/list_table.dart';
import '../../../farm/list/reading_plan.dart';
import '../../look/look.dart';
import '../../words/list_words.dart';
import 'list_draft.dart';

/// The farmer's own sheet, with above each column what StockMan reads in it. The column that the app asks
/// about is lit up and comes into view by itself. A tap on a name changes it.
class SheetTable extends StatefulWidget {
  const SheetTable(this.draft, {super.key, required this.onColumn});

  final ListDraft draft;
  final ValueChanged<ListColumn> onColumn;

  @override
  State<SheetTable> createState() => _SheetTableState();
}

class _SheetTableState extends State<SheetTable> {
  static const _numbers = 46.0;

  final _sideways = ScrollController();
  ListColumn? _shown;

  @override
  void dispose() {
    _sideways.dispose();
    super.dispose();
  }

  /// Brings the column of the question into view, with a little of the one before it. After the last
  /// question the sheet starts at the tags again.
  void _follow(List<double> widths) {
    final draft = widget.draft, now = draft.question;
    if (now == _shown) return;
    _shown = now;
    final before = now == null
        ? 0.0
        : widths.take(draft.table.columns.indexOf(now)).fold(_numbers, (sum, width) => sum + width);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_sideways.hasClients) return;
      final to = min(max(before - 90, 0.0), _sideways.position.maxScrollExtent);
      MediaQuery.disableAnimationsOf(context)
          ? _sideways.jumpTo(to)
          : _sideways.animateTo(to, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft, table = draft.table;
    final monthFirst = draft.monthFirst, uses = [for (final column in table.columns) draft.useOf(column)];
    final widths = [
      for (final (at, column) in table.columns.indexed) _widthOf(context, column, at, uses[at], monthFirst),
    ];
    _follow(widths);
    final asked = draft.question == null ? -1 : table.columns.indexOf(draft.question!);
    final high = MediaQuery.textScalerOf(context).scale(38);
    return Scrollbar(
      controller: _sideways,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _sideways,
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: widths.fold<double>(_numbers, (sum, width) => sum + width),
          child: Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Cell('', width: _numbers, number: true),
                    for (final (at, column) in table.columns.indexed)
                      _Heading(
                        column,
                        uses[at],
                        width: widths[at],
                        isOpen: draft.isOpen(column),
                        isAsked: at == asked,
                        onTap: () => widget.onColumn(column),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemExtent: high,
                  itemCount: table.rows.length,
                  itemBuilder: (context, index) {
                    final row = table.rows[index];
                    final gone =
                        row.struck ||
                        uses.indexed.any(
                          (one) => one.$2.field == ListField.gone && isGone(row.cells[one.$1]),
                        );
                    return Row(
                      children: [
                        _Cell('${row.number}', width: _numbers, number: true),
                        for (final (at, cell) in row.cells.indexed)
                          _Cell(
                            cellWords(cell, uses[at], monthFirst: monthFirst),
                            width: widths[at],
                            asked: at == asked,
                            faint: uses[at].isLeftOut,
                            struck: gone,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Wide enough for its headings and for what stands in the first rows.
  double _widthOf(BuildContext context, ListColumn column, int at, ColumnUse use, bool monthFirst) {
    double wide(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    final cells = [
      for (final row in widget.draft.table.rows.take(40))
        cellWords(row.cells[at], use, monthFirst: monthFirst),
    ]..sort((a, b) => b.length.compareTo(a.length));
    final widest = [
      wide(useWords(use), _headingStyle),
      wide(headingWords(column), Look.small),
      for (final cell in cells.take(3)) wide(cell, _cellStyle),
    ].reduce(max);
    return (widest + 22).clamp(56, 230);
  }
}

final _headingStyle = Look.heading.copyWith(fontSize: 15.5, height: 1.2, color: Look.main);
final _cellStyle = Look.plain.copyWith(fontSize: 15);

/// The heading as the farmer wrote it.
String headingWords(ListColumn column) => column.heading.isEmpty ? 'No heading' : column.heading;

class _Heading extends StatelessWidget {
  const _Heading(
    this.column,
    this.use, {
    required this.width,
    required this.isOpen,
    required this.isAsked,
    required this.onTap,
  });

  final ListColumn column;
  final ColumnUse use;
  final double width;
  final bool isOpen, isAsked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = isOpen ? '?' : useWords(use);
    final colour = isOpen ? Look.warning : (use.isLeftOut ? Look.quiet : Look.main);
    return Semantics(
      button: true,
      label: isOpen ? 'What is in ${headingWords(column)}?' : '${headingWords(column)} is $name',
      excludeSemantics: true,
      child: Material(
        color: isOpen ? Look.warningTint : Look.background,
        child: InkWell(
          onTap: onTap,
          child: Container(
            width: width,
            constraints: const BoxConstraints(minHeight: 62),
            padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
            decoration: BoxDecoration(
              border: isAsked
                  ? const Border(
                      top: BorderSide(color: Look.warning, width: 2),
                      left: BorderSide(color: Look.warning, width: 2),
                      right: BorderSide(color: Look.warning, width: 2),
                      bottom: BorderSide(color: Look.warning, width: 4),
                    )
                  : Border(
                      right: const BorderSide(color: Look.line),
                      bottom: BorderSide(color: use.isLeftOut && !isOpen ? Look.line : colour, width: 4),
                    ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: _headingStyle.copyWith(color: colour),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  headingWords(column),
                  style: Look.small.copyWith(fontSize: 13.5),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell(
    this.text, {
    required this.width,
    this.number = false,
    this.asked = false,
    this.faint = false,
    this.struck = false,
  });

  final String text;
  final double width;

  /// The number that Excel shows beside the row.
  final bool number;
  final bool asked, faint, struck;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.only(left: 10, right: 4),
    decoration: BoxDecoration(
      color: asked ? Look.warningTint : (number ? Look.tint : null),
      border: const Border(
        right: BorderSide(color: Look.line),
        bottom: BorderSide(color: Look.line),
      ),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: _cellStyle.copyWith(
        color: struck || number || faint && !asked ? Look.quiet : Look.text,
        fontWeight: asked ? FontWeight.w500 : null,
        decoration: struck ? TextDecoration.lineThrough : null,
      ),
    ),
  );
}
