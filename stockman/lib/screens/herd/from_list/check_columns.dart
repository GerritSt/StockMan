import 'package:flutter/material.dart';

import '../../../farm/list/list_table.dart';
import '../../look/choices.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../words/list_words.dart';
import 'before_loading.dart';
import 'list_draft.dart';
import 'name_column.dart';
import 'pick_sheets.dart';
import 'sheet_table.dart';

/// The farmer's own sheet with the app's names on top. It asks about one column at a time.
Future<void> openCheckColumns(BuildContext context, ListDraft draft) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CheckColumnsPage(draft)));

class CheckColumnsPage extends StatelessWidget {
  const CheckColumnsPage(this.draft, {super.key});

  final ListDraft draft;

  void _goOn(BuildContext context) {
    if (draft.hasTags) {
      openBeforeLoading(context, draft);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Which column has the tag number? Tap the name above it.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final open = draft.table.columns.where(draft.isOpen).length;
      return Scaffold(
        appBar: const FarmHeader('Check the columns'),
        body: LayoutBuilder(
          builder: (context, space) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // On a small phone with large letters the question scrolls, so that the sheet stays in view.
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: space.maxHeight * 0.62),
                child: SingleChildScrollView(child: _Question(draft)),
              ),
              Expanded(
                child: SheetTable(draft, onColumn: (column) => openNameColumn(context, draft, column)),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomButton(
          FilledButton(
            onPressed: open == 0 ? () => _goOn(context) : null,
            child: Text(
              open == 0 ? 'The columns are right' : '$open ${open == 1 ? 'column' : 'columns'} to answer',
            ),
          ),
        ),
      );
    },
  );
}

/// The question about one column, with the likely answers. When there is none left, it says so.
class _Question extends StatelessWidget {
  const _Question(this.draft);

  final ListDraft draft;

  @override
  Widget build(BuildContext context) {
    final column = draft.question;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      decoration: BoxDecoration(
        color: column == null ? Look.tint : Look.warningTint,
        border: const Border(bottom: BorderSide(color: Look.line)),
      ),
      child: column == null ? _done : _ask(context, column),
    );
  }

  Widget get _done => Row(
    children: [
      const Icon(Icons.check_circle, color: Look.done, size: 32),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Every column has a name', style: Look.heading),
            const Text('The green line shows how StockMan reads your sheet. Tap a name to change it.'),
          ],
        ),
      ),
    ],
  );

  Widget _ask(BuildContext context, ListColumn column) {
    final asked = draft.asked, some = draft.table.valuesIn(column).toSet().take(4).join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          asked.length == 1 ? 'One question' : 'Question ${asked.indexOf(column) + 1} of ${asked.length}',
          style: Look.small,
        ),
        Text(
          column.heading.isEmpty
              ? 'What is in the column without a name?'
              : 'What is in the column ${column.heading}?',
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
              _Answer(useWords(use), onTap: () => draft.setUse(column, use)),
            _Answer('Give it my own name', onTap: () => openOwnName(context, draft, column)),
            _Answer('Something else', onTap: () => openNameColumn(context, draft, column)),
          ],
        ),
      ],
    );
  }
}

class _Answer extends StatelessWidget {
  const _Answer(this.words, {required this.onTap});

  final String words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      backgroundColor: Look.background,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
    ),
    child: Text(words),
  );
}
