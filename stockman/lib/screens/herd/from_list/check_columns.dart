import 'package:flutter/material.dart';

import '../../../farm/list/list_check.dart';
import '../../../farm/list/list_table.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/list_words.dart';
import 'before_loading.dart';
import 'list_draft.dart';
import 'name_column.dart';
import 'pick_sheets.dart';
import 'sheet_table.dart';
import 'weight_questions.dart';

/// The farmer's own sheet with the app's names on top. It asks one thing at a time: first what a column is, and
/// then what is not clear about the old weights, each where it stands on the sheet.
Future<void> openCheckColumns(BuildContext context, ListDraft draft) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckColumnsPage(draft)));

class CheckColumnsPage extends StatelessWidget {
  const CheckColumnsPage(this.draft, {super.key});

  final ListDraft draft;

  void _goOn(BuildContext context) {
    if (draft.hasTags) {
      openBeforeLoading(context, draft);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(tr('Which column has the tag number? Tap the name above it.'))));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final scope = FarmScope.of(context), check = draft.checkIn(scope.farm, scope.book.today);
      final open = draft.table.columns.where(draft.isOpen).length;
      // A question about weights can wait until after loading. What a column is can't.
      final canWait = draft.weightQuestions(check).where((one) => !draft.answers.containsKey(one.key)).length;
      return Scaffold(
        appBar: FarmHeader(tr('Check the columns')),
        body: LayoutBuilder(
          builder: (context, space) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // On a small phone with large letters the question scrolls, so that the sheet stays in view.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: space.maxHeight * 0.62),
                child: _Strip(
                  // The next question starts at its top again.
                  key: ValueKey(draft.question?.key ?? draft.weightQuestion(check)?.key),
                  child: _Question(draft, check),
                ),
              ),
              Expanded(
                child: SheetTable(draft, check, onColumn: (column) => openNameColumn(context, draft, column)),
              ),
              if (draft.sheetNames.length > 1) _Sheets(draft, check),
            ],
          ),
        ),
        bottomNavigationBar: BottomButton(
          FilledButton(
            onPressed: open == 0 ? () => _goOn(context) : null,
            child: Text(switch ((open, canWait)) {
              (0, 0) => tr('The columns are right'),
              (0, final n) => tr('Go on, {n} can wait', {'n': n}),
              (1, _) => tr('1 column to answer'),
              (final n, _) => tr('{n} columns to answer', {'n': n}),
            }),
          ),
        ),
      );
    },
  );
}

/// Scrolls when the question doesn't fit. The bar at the side then says that there is more.
class _Strip extends StatefulWidget {
  const _Strip({super.key, required this.child});

  final Widget child;

  @override
  State<_Strip> createState() => _StripState();
}

class _StripState extends State<_Strip> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _scroll,
    thumbVisibility: true,
    child: SingleChildScrollView(controller: _scroll, child: widget.child),
  );
}

/// The question that stands above the sheet, with its answers. When there is none left, it says so.
class _Question extends StatelessWidget {
  const _Question(this.draft, this.check);

  final ListDraft draft;
  final ListCheck check;

  @override
  Widget build(BuildContext context) {
    final column = draft.question, asked = draft.asked;
    final weights = draft.weightQuestions(check), now = draft.weightQuestion(check);
    // The weights are only clear once every column has a name.
    final all = asked.length + (column == null ? weights.length : 0);
    String place(int at) =>
        all == 1 ? tr('One question') : tr('Question {at} of {all}', {'at': at + 1, 'all': all});
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: column == null && now == null ? Look.tint : Look.warningTint,
        border: const Border(bottom: BorderSide(color: Look.line)),
      ),
      child: switch ((column, now)) {
        (final column?, _) => _ask(context, column, place(asked.indexOf(column))),
        (_, final now?) => WeightQuestion(draft, now, place: place(asked.length + weights.indexOf(now))),
        _ => _done(weights.isNotEmpty),
      },
    );
  }

  Widget _done(bool hadWeights) => Row(
    children: [
      const Icon(Icons.check_circle, color: Look.done, size: 32),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              hadWeights ? tr('Everything has an answer') : tr('Every column has a name'),
              style: Look.heading,
            ),
            Text(tr('The green line shows how StockMan reads your sheet. Tap a name to change it.')),
          ],
        ),
      ),
    ],
  );

  Widget _ask(BuildContext context, ListColumn column, String place) {
    final some = draft.table.valuesIn(column).toSet().take(4).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(place, style: Look.small),
        Text(
          column.heading.isEmpty
              ? tr('What is in the column without a name?')
              : tr('What is in the column {heading}?', {'heading': headingWords(column)}),
          style: Look.sheetTitle.copyWith(fontSize: 21),
        ),
        const SizedBox(height: 2),
        Text(
          some,
          style: Look.plain.copyWith(color: Look.quiet),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        BoxGrid(
          inRow: 2,
          gap: 5,
          children: [
            for (final use in draft.likelyFor(column))
              AnswerButton(useWords(use), onTap: () => draft.setUse(column, use)),
            AnswerButton(tr('Give it my own name'), onTap: () => openOwnName(context, draft, column)),
            AnswerButton(tr('Something else'), onTap: () => openNameColumn(context, draft, column)),
          ],
        ),
      ],
    );
  }
}

/// The sheets of the file at the bottom, as in Excel.
class _Sheets extends StatelessWidget {
  const _Sheets(this.draft, this.check);

  final ListDraft draft;
  final ListCheck check;

  @override
  Widget build(BuildContext context) {
    final shown = draft.shownSheet(check);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Look.tint,
        border: Border(top: BorderSide(color: Look.line)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            for (final name in draft.sheetNames)
              Semantics(
                selected: name == shown,
                child: name == shown
                    ? Container(
                        constraints: const BoxConstraints(minHeight: 48),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        color: Look.background,
                        child: Text(name, style: Look.heading.copyWith(color: Look.main)),
                      )
                    : WordButton(name, onPressed: () => draft.openSheet(name)),
              ),
          ],
        ),
      ),
    );
  }
}
