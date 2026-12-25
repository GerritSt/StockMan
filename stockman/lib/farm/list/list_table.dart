import 'dart:math';

import 'farm_list.dart';
import 'farmer_words.dart';

/// The chosen sheets of a list as one table. Columns with the same heading are one column, also when they
/// stand in another place on another sheet.
class ListTable {
  const ListTable._(this.columns, this.rows);

  final List<ListColumn> columns;
  final List<TableRow> rows;

  /// Everything that stands in a column, without the empty cells.
  Iterable<String> valuesIn(ListColumn column) {
    final at = columns.indexOf(column);
    return rows.map((row) => row.cells[at]).where((cell) => cell.isNotEmpty);
  }

  factory ListTable(List<ListSheet> sheets) {
    final columns = <String, ListColumn>{}, places = <ListSheet, Map<int, String>>{};
    final firstRow = <ListSheet, int>{};
    for (final sheet in sheets) {
      final heading = headingRow(sheet);
      firstRow[sheet] = heading == null ? 0 : heading + 1;
      final headings = heading == null ? const <String>[] : sheet.rows[heading].cells;
      final rows = sheet.rows.skip(firstRow[sheet]!);
      final wide = rows.fold(headings.length, (most, row) => max(most, row.cells.length));
      for (var at = 0; at < wide; at++) {
        final name = at < headings.length ? headings[at] : '';
        if (name.isEmpty && rows.every((row) => at >= row.cells.length || row.cells[at].isEmpty)) continue;
        var key = name.isEmpty ? 'column ${at + 1}' : plainWords(name);
        // The same heading twice on one sheet stays two columns.
        for (var n = 2; places[sheet]?.containsValue(key) ?? false; n++) {
          key = '${plainWords(name)} ($n)';
        }
        (places[sheet] ??= {})[at] = key;
        (columns[key] ??= ListColumn(key, name)).sheets.add(sheet.name);
      }
    }

    final keys = columns.keys.toList();
    final rows = <TableRow>[];
    for (final sheet in sheets) {
      final place = places[sheet] ?? const {}, start = firstRow[sheet]!;
      final headings = start == 0 ? null : sheet.rows[start - 1].cells.join('|');
      for (final row in sheet.rows.skip(start)) {
        // A printed list has its headings again on each page.
        if (row.isEmpty || row.cells.join('|') == headings) continue;
        final cells = List.filled(keys.length, '');
        for (final MapEntry(key: at, value: key) in place.entries) {
          if (at < row.cells.length) cells[keys.indexOf(key)] = row.cells[at];
        }
        rows.add(TableRow(sheet.name, row.number, cells, struck: row.struck));
      }
    }
    return ListTable._(columns.values.toList(), rows);
  }
}

class ListColumn {
  ListColumn(this.key, this.heading);

  /// The same for every list with this heading.
  final String key;

  /// As the farmer wrote it. Empty when the column has none.
  final String heading;

  /// The sheets that have this column.
  final sheets = <String>{};

  /// Two columns that never stand on the same sheet can hold the same, such as Oormerk nr for the cows and
  /// Nr for the calves.
  bool isBeside(ListColumn other) => sheets.any(other.sheets.contains);
}

class TableRow {
  const TableRow(this.sheet, this.number, this.cells, {this.struck = false});

  final String sheet;
  final int number;
  final List<String> cells;
  final bool struck;
}

/// Which row has the headings, counted in [ListSheet.rows]. A title or an address can stand above it. Null
/// when the cattle start at the first row.
int? headingRow(ListSheet sheet) {
  final top = sheet.rows.take(25).toList();
  int filled(ListRow row) => row.cells.where((cell) => cell.isNotEmpty).length;

  // The row with the most headings that the app knows.
  var best = -1, most = 0;
  for (final (at, row) in top.indexed) {
    final known = row.cells.where((cell) => cell.isNotEmpty && fieldOfHeading(cell) != null).length;
    if (known > most) (best, most) = (at, known);
  }
  if (most > 1 || most == 1 && filled(top[best]) <= 2) return best;

  // Otherwise the first row that is about as wide as the list, when it has no number in it.
  final wide = sheet.rows.fold(0, (wide, row) => max(wide, filled(row)));
  final first = top.indexWhere((row) => filled(row) * 5 >= wide * 3);
  if (first < 0) return null;
  final hasNumber = top[first].cells.any((cell) => cell.contains(RegExp(r'\d')));
  return hasNumber || first + 1 >= sheet.rows.length ? (most == 1 ? best : null) : first;
}
