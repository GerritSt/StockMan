import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../farm/list/list_table.dart';
import '../../../farm/list/reading_plan.dart';
import '../../../farm/list/weight_check.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/word_button.dart';
import '../../words/list_words.dart';
import 'list_draft.dart';
import 'sheet_table.dart';
import 'weight_questions.dart';

/// Everything that a column can be, to pick from.
Future<void> openNameColumn(BuildContext context, ListDraft draft, ListColumn column) => showSheet(
  context,
  title: column.heading.isEmpty
      ? tr('What is this column?')
      : tr('What is {heading}?', {'heading': headingWords(column)}),
  builder: (sheet) {
    void pick(ColumnUse use) {
      draft.setUse(column, use);
      Navigator.of(sheet).pop();
    }

    final now = draft.isOpen(column) ? null : draft.useOf(column);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          draft.table.valuesIn(column).toSet().take(3).join(', '),
          style: Look.small,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        if (now?.field == ListField.weight) _WeighedOn(draft, column),
        const SizedBox(height: 12),
        Choices<ColumnUse>(
          {
            for (final field in ListField.values) ColumnUse(field): useWords(ColumnUse(field)),
            ColumnUse.leftOut: useWords(ColumnUse.leftOut),
          },
          small: {
            for (final field in ListField.values)
              if (draft.holds(field, except: column) case final other?)
                ColumnUse(field): other.heading.isEmpty
                    ? tr('Now another one')
                    : tr('Now {heading}', {'heading': other.heading}),
          },
          inRow: 2,
          picked: now,
          onPicked: pick,
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () {
            Navigator.of(sheet).pop();
            openOwnName(context, draft, column);
          },
          child: Text(
            now?.ownName == null
                ? tr('My own name')
                : tr('My own name: {ownName}', {'ownName': now!.ownName}),
          ),
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Cancel'))),
      ],
    );
  },
);

/// The day of a column with weights. The farmer can give it another one, also when the heading says one.
class _WeighedOn extends StatelessWidget {
  const _WeighedOn(this.draft, this.column);

  final ListDraft draft;
  final ListColumn column;

  @override
  Widget build(BuildContext context) {
    final day = draft.dayOfColumn(column, FarmScope.of(context).book.today);
    return Row(
      children: [
        Expanded(
          child: Text(
            day == null ? tr('No day for the whole column') : tr('Weighed on {day}', {'day': bornWords(day)}),
          ),
        ),
        WordButton(
          day == null ? tr('Pick a day') : tr('Another day'),
          onPressed: () async {
            final sheet = Navigator.of(context);
            final picked = await pickWeighDay(
              context,
              column.heading,
              monthFirst: draft.monthFirst,
              now: day,
            );
            if (picked == null) return;
            draft.answer(dayQuestion(column.key), picked.text);
            sheet.pop();
          },
        ),
      ],
    );
  }
}

/// Lets the farmer name a column that StockMan has no place for. It then stands on the animal under that name.
Future<void> openOwnName(BuildContext context, ListDraft draft, ListColumn column) =>
    showSheet(context, title: tr('Your own name'), builder: (_) => _OwnName(draft, column));

class _OwnName extends StatefulWidget {
  const _OwnName(this.draft, this.column);

  final ListDraft draft;
  final ListColumn column;

  @override
  State<_OwnName> createState() => _OwnNameState();
}

class _OwnNameState extends State<_OwnName> {
  late final _typed = TextEditingController(
    text: widget.draft.useOf(widget.column).ownName ?? widget.column.heading.characters.take(24).string,
  );

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  void _use() {
    widget.draft.setUse(widget.column, ColumnUse.own(_typed.text.trim()));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _typed,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.draft.table.valuesIn(widget.column).toSet().take(3).join(', '),
          style: Look.small,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        Semantics(
          label: tr('Name of this column'),
          child: TextField(
            controller: _typed,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(24)],
            style: Look.plain.copyWith(fontSize: 18),
            decoration: InputDecoration(hintText: tr('Such as Dipped')),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(onPressed: _typed.text.trim().isEmpty ? null : _use, child: Text(tr('Use this name'))),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    ),
  );
}
