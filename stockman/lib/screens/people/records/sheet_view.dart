import 'dart:math';

import 'package:flutter/material.dart';

import '../../../output/farm_file.dart';
import '../../look/look.dart';
import '../../words/job_words.dart';

/// The first rows of a sheet, as Excel will show them. The columns slide sideways.
class SheetView extends StatefulWidget {
  const SheetView(this.sheet, {super.key});

  final FileSheet sheet;

  /// Enough to see what is in it. The file has them all.
  static const rows = 8;

  @override
  State<SheetView> createState() => _SheetViewState();
}

class _SheetViewState extends State<SheetView> {
  final _sideways = ScrollController();

  @override
  void dispose() {
    _sideways.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet, rows = sheet.rows.take(SheetView.rows);
    const line = BorderSide(color: Look.line);
    return Scrollbar(
      controller: _sideways,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _sideways,
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: const TableBorder(
                horizontalInside: line,
                verticalInside: line,
                right: line,
                bottom: line,
              ),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Look.tint),
                  children: [
                    for (final (at, column) in sheet.columns.indexed)
                      _cell(
                        column.heading,
                        Look.heading.copyWith(fontSize: 15.5, color: Look.main),
                        first: at == 0,
                      ),
                  ],
                ),
                for (final row in rows)
                  TableRow(
                    children: [
                      for (final (at, value) in row.indexed)
                        value is num
                            ? _cell(numberWords(value), _plain, end: true, first: at == 0)
                            : _cell('$value', sheet.columns[at].id == 'Tag' ? _tag : _plain, first: at == 0),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static final _plain = Look.plain.copyWith(fontSize: 15);
  static final _tag = _plain.copyWith(fontWeight: FontWeight.w700);

  /// A number stands at the end of its column, as in Excel.
  Widget _cell(String words, TextStyle style, {bool end = false, bool first = false}) => Container(
    height: max(38, MediaQuery.textScalerOf(context).scale(38)),
    constraints: const BoxConstraints(maxWidth: 260),
    // The first column lines up with the words above and below the table.
    padding: EdgeInsets.only(left: first ? Look.boxSide : 10, right: 10),
    alignment: end ? Alignment.centerRight : Alignment.centerLeft,
    child: Text(words, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
  );
}
