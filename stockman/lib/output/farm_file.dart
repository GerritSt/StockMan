import 'dart:typed_data';

import 'excel.dart';

/// One sheet of a file with all records. The first page shows it as it will be in Excel.
class FileSheet {
  const FileSheet({
    String? id,
    required this.name,
    required this.says,
    required this.columns,
    required this.rows,
  }) : id = id ?? name;

  /// Its name in the choice that a phone keeps, in every language the same.
  final String id;
  final String name;

  /// How much is in it, such as "412 weights".
  final String says;
  final List<FileColumn> columns;

  /// A cell is a number or text, and empty text when there is nothing.
  final List<List<Object>> rows;
}

class FileColumn {
  const FileColumn(this.id, [String? heading]) : heading = heading ?? id;

  /// Its name in the choice that a phone keeps. Never change it.
  final String id;

  /// What stands above it in the file.
  final String heading;
}

/// The whole file, with one sheet beside the other.
Uint8List farmExcel(List<FileSheet> sheets) => excelBook([
  for (final sheet in sheets)
    (
      name: sheet.name,
      widths: [
        for (final (at, column) in sheet.columns.indexed)
          _wide(column.heading, sheet.rows.map((row) => '${row[at]}')),
      ],
      rows: [
        [for (final column in sheet.columns) column.heading],
        ...sheet.rows,
      ],
    ),
]);

/// Wide enough for what stands in it, and not so wide that a long note pushes the rest away.
int _wide(String heading, Iterable<String> cells) {
  final longest = cells.fold(heading.length, (wide, cell) => cell.length > wide ? cell.length : wide);
  return longest.clamp(6, 48) + 2;
}
