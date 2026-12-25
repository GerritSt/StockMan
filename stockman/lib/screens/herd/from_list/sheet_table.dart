import 'dart:math';

import 'package:flutter/material.dart' hide TableRow;

import '../../../farm/list/farmer_words.dart';
import '../../../farm/list/list_check.dart';
import '../../../farm/list/list_table.dart';
import '../../../farm/list/reading_plan.dart';
import '../../../farm/list/weight_check.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/look.dart';
import '../../words/list_words.dart';
import 'list_draft.dart';

/// The farmer's own sheet, with above each column what StockMan reads in it. What the app asks about is lit up
/// and comes into view by itself. A tap on a name changes it.
///
/// The sheet is wider than the phone. The row numbers and the tags stay in view when it moves sideways, so that
/// a weight is always read beside its own animal.
class SheetTable extends StatefulWidget {
  const SheetTable(this.draft, this.check, {super.key, required this.onColumn});

  final ListDraft draft;
  final ListCheck check;
  final ValueChanged<ListColumn> onColumn;

  @override
  State<SheetTable> createState() => _SheetTableState();
}

class _SheetTableState extends State<SheetTable> {
  static const _numbers = 46.0;

  final _sideways = ScrollController(), _down = ScrollController();

  /// Tells the cells that stay when the sheet got another width. A scroll view doesn't call that scrolling.
  final _width = ValueNotifier<double>(0);
  String? _shown;

  @override
  void dispose() {
    _sideways.dispose();
    _down.dispose();
    _width.dispose();
    super.dispose();
  }

  /// Brings what is asked into view, just beside the tags and with a few rows above it. After the last question
  /// the sheet starts at the first column again.
  void _follow(
    String sheet, {
    required String? asked,
    required double left,
    required int row,
    required double high,
  }) {
    final now = '$sheet $asked';
    if (now == _shown) return;
    _shown = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sideways.hasClients || !_down.hasClients) return;
      // On a very small phone only one row fits.
      final above = _down.position.viewportDimension < high * 3 ? 0 : 1;
      for (final (scroll, to) in [(_sideways, left), (_down, (row - above) * high)]) {
        final place = min(max(to, 0.0), scroll.position.maxScrollExtent);
        MediaQuery.disableAnimationsOf(context)
            ? scroll.jumpTo(place)
            : scroll.animateTo(place, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft, check = widget.check, today = FarmScope.of(context).book.today;
    final sheet = draft.shownSheet(check), monthFirst = draft.monthFirst;
    final rows = [
      for (final row in draft.table.rows)
        if (row.sheet == sheet) row,
    ];
    final columns = [
      for (final (at, column) in draft.table.columns.indexed)
        if (column.sheets.contains(sheet)) _Column(column, at, draft, check, today),
    ];
    final widths = [for (final column in columns) _widthOf(context, column, rows, monthFirst)];
    final tag = columns.indexWhere((one) => one.use.field == ListField.tag && !one.isOpen);
    double leftOf(int at) => widths.take(at).fold(_numbers, (sum, width) => sum + width);

    final about = _About(draft, check);
    final now = draft.weightQuestion(check);
    final asked = draft.question == null
        ? columns.indexWhere((one) => about.isAsked(one.column))
        : columns.indexWhere((one) => one.column == draft.question);
    final high = MediaQuery.textScalerOf(context).scale(38);
    final firstRow = now == null || now.about == Asks.day
        ? 0
        : rows.indexWhere((row) => about.isAskedIn(row, columns));
    _follow(
      sheet,
      asked: draft.question?.key ?? now?.key,
      left: asked < 0 ? 0 : leftOf(asked) - _numbers - (tag >= 0 && tag < asked ? widths[tag] : 0) - 8,
      row: firstRow,
      high: high,
    );

    // A cell that stays where it is while the others move behind it.
    Widget stays(double left, Widget child) => AnimatedBuilder(
      animation: Listenable.merge([_sideways, _width]),
      builder: (context, child) {
        final moved = _sideways.hasClients ? _sideways.offset : 0.0;
        return Transform.translate(offset: Offset(max(moved, left), 0), child: child);
      },
      child: child,
    );

    /// Every cell in its place, and above them those that stay.
    Widget line(Widget number, List<Widget> cells) => Stack(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(width: _numbers),
            for (final (at, cell) in cells.indexed) at == tag ? SizedBox(width: widths[at]) : cell,
          ],
        ),
        if (tag >= 0)
          Positioned(left: _numbers, top: 0, bottom: 0, child: stays(leftOf(tag) - _numbers, cells[tag])),
        Positioned(left: 0, top: 0, bottom: 0, child: stays(0, number)),
      ],
    );

    return Scrollbar(
      controller: _sideways,
      thumbVisibility: true,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (now) {
          if (now.metrics.axis == Axis.horizontal) _width.value = now.metrics.maxScrollExtent;
          return false;
        },
        child: SingleChildScrollView(
          controller: _sideways,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: leftOf(columns.length),
            child: Column(
              children: [
                IntrinsicHeight(
                  child: line(const _Cell('', width: _numbers, number: true), [
                    for (final (at, column) in columns.indexed)
                      _Heading(
                        column,
                        width: widths[at],
                        isAsked: at == asked,
                        onTap: () => widget.onColumn(column.column),
                      ),
                  ]),
                ),
                Expanded(
                  child: ListView.builder(
                    controller: _down,
                    itemExtent: high,
                    itemCount: rows.length,
                    itemBuilder: (context, index) {
                      final row = rows[index];
                      final gone =
                          row.struck ||
                          columns.any((one) => one.use.field == ListField.gone && isGone(row.cells[one.at]));
                      return line(_Cell('${row.number}', width: _numbers, number: true), [
                        for (final (at, column) in columns.indexed)
                          _cell(row, column, about, width: widths[at], gone: gone, monthFirst: monthFirst),
                      ]);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cell(
    TableRow row,
    _Column column,
    _About about, {
    required double width,
    required bool gone,
    required bool monthFirst,
  }) {
    final id = '${row.sheet}:${row.number}:${column.column.key}', question = about.questions[id];
    final isTag = column.use.field == ListField.tag;
    return _Cell(
      cellWords(row.cells[column.at], column.use, monthFirst: monthFirst),
      width: width,
      asked: about.asked.contains(id) || isTag && about.askedTags.contains('${row.sheet}:${row.number}'),
      inColumn: column.column == widget.draft.question || about.isAskedDay(column.column),
      open: question != null && !widget.draft.answers.containsKey(question.key),
      faint: column.isOut,
      struck: gone || about.out.contains(id),
      onTap: question == null ? null : () => widget.draft.askAgain(question),
      label: question == null ? null : questionTitle(question),
    );
  }

  /// Wide enough for its headings and for what stands in the first rows.
  double _widthOf(BuildContext context, _Column column, List<TableRow> rows, bool monthFirst) {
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
      for (final row in rows.take(40)) cellWords(row.cells[column.at], column.use, monthFirst: monthFirst),
    ]..sort((a, b) => b.length.compareTo(a.length));
    final widest = [
      wide(column.name, _headingStyle),
      if (column.day case final day?) wide(bornWords(day), _headingStyle),
      wide(headingWords(column.column), Look.small),
      for (final cell in cells.take(3)) wide(cell, _cellStyle),
    ].reduce(max);
    return (widest + 22).clamp(56, 230);
  }
}

/// One column of the sheet that is shown, with what StockMan reads in it.
class _Column {
  _Column(this.column, this.at, ListDraft draft, ListCheck check, Day today)
    : use = draft.useOf(column),
      isOpen = draft.isOpen(column) || draft.asksDayOf(column, check),
      day = draft.useOf(column).field == ListField.weight ? draft.dayOfColumn(column, today) : null,
      _answer = draft.answers[dayQuestion(column.key)];

  final ListColumn column;

  /// Its place in the table of all sheets.
  final int at;
  final ColumnUse use;

  /// The app still asks what it is, or on which day it was weighed.
  final bool isOpen;

  /// The day of the weights in it.
  final Day? day;
  final String? _answer;

  bool get isOut => use.isLeftOut || _answer == Says.leaveOut;

  String get name => switch (_answer) {
    _ when isOpen => '?',
    Says.note => useWords(const ColumnUse(ListField.note)),
    Says.leaveOut => tr('Left out'),
    _ => useWords(use),
  };
}

/// Which cells the questions about old weights are about, by the ID of each weight.
class _About {
  _About(this._draft, ListCheck check) {
    final now = _draft.weightQuestion(check);
    for (final question in _draft.weightQuestions(check)) {
      if (question.about == Asks.day) {
        if (question.key == now?.key) _askedDay = question.weights.first.column;
        continue;
      }
      for (final weight in question.weights) {
        questions[weight.id] = question;
      }
    }
    if (now != null && now.about != Asks.day) {
      asked.addAll([for (final weight in now.weights) weight.id]);
      if (now.about == Asks.notInHerd) {
        askedTags.addAll([for (final weight in now.weights) '${weight.sheet}:${weight.row}']);
      }
    }
    for (final weights in check.weights.out.values) {
      out.addAll([for (final weight in weights) weight.id]);
    }
  }

  final ListDraft _draft;
  final questions = <String, ListQuestion>{};
  final asked = <String>{}, askedTags = <String>{}, out = <String>{};
  String? _askedDay;

  bool isAskedDay(ListColumn column) => _draft.question == null && column.key == _askedDay;
  bool isAsked(ListColumn column) => isAskedDay(column) || asked.any((id) => id.endsWith(':${column.key}'));
  bool isAskedIn(TableRow row, List<_Column> columns) =>
      columns.any((one) => asked.contains('${row.sheet}:${row.number}:${one.column.key}'));
}

final _headingStyle = Look.heading.copyWith(fontSize: 15.5, height: 1.2, color: Look.main);
final _cellStyle = Look.plain.copyWith(fontSize: 15);

/// The heading as the farmer wrote it. A real date of Excel gets the name of its month.
String headingWords(ListColumn column) =>
    column.heading.isEmpty ? tr('No heading') : cellWords(column.heading, ColumnUse.leftOut);

class _Heading extends StatelessWidget {
  const _Heading(this.column, {required this.width, required this.isAsked, required this.onTap});

  final _Column column;
  final double width;
  final bool isAsked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isOpen = column.isOpen, heading = headingWords(column.column), day = column.day;
    final colour = isOpen ? Look.warning : (column.isOut ? Look.quiet : Look.main);
    final name = [column.name, if (day != null) bornWords(day)];
    return Semantics(
      button: true,
      label: isOpen
          ? tr('What is in {heading}?', {'heading': heading})
          : tr('{heading} is {name}', {'heading': heading, 'name': name.join(', ')}),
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
                      bottom: BorderSide(color: column.isOut && !isOpen ? Look.line : colour, width: 4),
                    ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in name)
                  Text(
                    line,
                    style: _headingStyle.copyWith(color: colour),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  heading,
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
    this.inColumn = false,
    this.open = false,
    this.faint = false,
    this.struck = false,
    this.onTap,
    this.label,
  });

  final String text;
  final double width;

  /// The number that Excel shows beside the row.
  final bool number;

  /// The question is about this cell itself, or about its whole column.
  final bool asked, inColumn;

  /// It has a question that waits for an answer.
  final bool open;
  final bool faint, struck;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final lit = asked || inColumn;
    final cell = Container(
      width: width,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: 10, right: 4),
      decoration: BoxDecoration(
        color: lit ? Look.warningTint : (number ? Look.tint : Look.background),
        border: asked
            ? Border.all(color: Look.warning, width: 2)
            : const Border(
                right: BorderSide(color: Look.line),
                bottom: BorderSide(color: Look.line),
              ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: _cellStyle.copyWith(
          color: open || asked ? Look.warning : (struck || number || faint && !lit ? Look.quiet : Look.text),
          fontWeight: open || asked ? FontWeight.w700 : (lit ? FontWeight.w500 : null),
          decoration: struck
              ? TextDecoration.lineThrough
              : (open && !asked ? TextDecoration.underline : null),
        ),
      ),
    );
    return onTap == null
        ? cell
        : Semantics(
            button: true,
            label: '$text. $label',
            excludeSemantics: true,
            child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: cell),
          );
  }
}
