import '../farm/list/farm_list.dart';
import 'csv_reader.dart';
import 'excel_reader.dart';

/// Turns a farmer's Excel or CSV file into plain rows, or gives a [ListProblem].
///
/// It looks at what is in the file, because its name can be wrong.
FarmList readList(String name, List<int> bytes) {
  if (bytes.isEmpty) throw ListProblem.empty;
  if (bytes.length > 20 * 1000 * 1000) throw ListProblem.tooBig;
  bool starts(List<int> signs) =>
      bytes.length >= signs.length && signs.indexed.every((sign) => bytes[sign.$1] == sign.$2);

  final List<ListSheet> sheets;
  if (starts(const [0x25, 0x50, 0x44, 0x46])) throw ListProblem.pdf;
  // Both an old Excel file and one with a password are kept in the same kind of box.
  if (starts(const [0xD0, 0xCF, 0x11, 0xE0])) {
    throw name.toLowerCase().endsWith('.xls') ? ListProblem.oldExcel : ListProblem.locked;
  }
  if (starts(const [0x50, 0x4B])) {
    try {
      sheets = excelSheets(bytes);
    } catch (_) {
      // An Excel file that is cut off looks like any other file.
      throw name.toLowerCase().endsWith('.xlsx') ? ListProblem.damaged : ListProblem.otherKind;
    }
  } else {
    // A photo or another file that is not text has signs that no text has.
    final utf16 = starts(const [0xFF, 0xFE]) || starts(const [0xFE, 0xFF]);
    if (!utf16 && bytes.take(4000).contains(0)) throw ListProblem.otherKind;
    final dot = name.lastIndexOf('.');
    sheets = [ListSheet(dot > 0 ? name.substring(0, dot) : name, csvRows(bytes))];
  }
  final filled = [
    for (final sheet in sheets)
      if (sheet.rows.isNotEmpty) sheet,
  ];
  if (filled.isEmpty) throw ListProblem.empty;
  return FarmList(name, filled);
}
