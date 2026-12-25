/// A farmer's own Excel or CSV file as plain rows. Nothing is left out or changed yet.
///
/// A cell holds the text that Excel shows, so 0017 keeps its zeros. Only a real date is written as
/// 2024-03-05, so that nobody can mix up the day and the month.
class FarmList {
  const FarmList(this.name, this.sheets);

  /// The name of the file, such as Beeste 2026.xlsx.
  final String name;
  final List<ListSheet> sheets;
}

class ListSheet {
  const ListSheet(this.name, this.rows, {this.hidden = false});

  final String name;
  final List<ListRow> rows;

  /// Hidden in Excel, so the farmer may not know of it.
  final bool hidden;
}

class ListRow {
  const ListRow(this.number, this.cells, {this.struck = false});

  /// The number that stands beside the row in Excel. The first is 1.
  final int number;
  final List<String> cells;

  /// Crossed out by the farmer.
  final bool struck;

  bool get isEmpty => cells.every((cell) => cell.isEmpty);
}

/// The text of a cell on one line, without the spaces around it. A farmer can press Enter inside a cell.
String oneLine(String text) => text.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Why a file can't be read. The sentence for the farmer is in `screens/words/`.
enum ListProblem implements Exception {
  pdf,

  /// The kind of Excel file from before 2007, which ends in .xls.
  oldExcel,

  /// It opens only with a password.
  locked,

  /// Something else, such as a photo or a Word file.
  otherKind,

  /// There is nothing in it.
  empty,
  tooBig,

  /// It looks like an Excel file, but a part of it is missing or damaged.
  damaged,
}
