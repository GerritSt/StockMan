import 'package:flutter/material.dart';

import '../../look/choices.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import 'check_columns.dart';
import 'list_draft.dart';

/// Which sheets of an Excel file have the cattle.
Future<void> openPickSheets(BuildContext context, ListDraft draft) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PickSheetsPage(draft)));

class PickSheetsPage extends StatelessWidget {
  const PickSheetsPage(this.draft, {super.key});

  final ListDraft draft;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final rows = draft.sheets.isEmpty ? 0 : draft.table.rows.length;
      return Scaffold(
        appBar: const FarmHeader('Which sheets?'),
        body: ListView(
          children: [
            for (final sheet in draft.list.sheets)
              Semantics(
                checked: draft.sheets.contains(sheet),
                child: ListTile(
                  leading: TickBox(draft.sheets.contains(sheet)),
                  title: Text(sheet.name),
                  subtitle: Text(sheet.rows.length == 1 ? '1 row' : '${sheet.rows.length} rows'),
                  onTap: () => draft.turnSheet(sheet),
                ),
              ),
          ],
        ),
        bottomNavigationBar: BottomButton(
          FilledButton(
            onPressed: rows == 0 ? null : () => openCheckColumns(context, draft),
            child: Text(rows == 0 ? 'Choose a sheet' : 'Read $rows ${rows == 1 ? 'row' : 'rows'}'),
          ),
        ),
      );
    },
  );
}

/// The main button of a page, below a double line. A small line can stand above it.
class BottomButton extends StatelessWidget {
  const BottomButton(this.button, {super.key, this.line});

  final Widget button;
  final String? line;

  @override
  Widget build(BuildContext context) => Material(
    color: Look.background,
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const DoubleLine(),
          if (line case final line?)
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.side, 8, Look.side, 0),
              child: Text(line, style: Look.small, textAlign: TextAlign.center),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
            child: button,
          ),
        ],
      ),
    ),
  );
}
