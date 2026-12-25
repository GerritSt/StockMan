import 'dart:convert';

import '../farm/list/farm_list.dart';

/// Reads a CSV file. It finds out by itself whether a comma, a semicolon or a tab stands between the
/// cells. Excel in South Africa writes a semicolon.
List<ListRow> csvRows(List<int> bytes) {
  var text = _decoded(bytes);
  // Some programs say on the first line which sign they use.
  final said = RegExp(r'^sep=(.)\r?\n').firstMatch(text);
  if (said != null) text = text.substring(said.end);
  final sign = said?[1] ?? _signOf(text);

  final rows = <ListRow>[];
  var cells = <String>[], cell = StringBuffer(), quoted = false, number = said == null ? 1 : 2;
  void endRow() {
    cells.add(oneLine('$cell'));
    cell = StringBuffer();
    final row = ListRow(number++, cells);
    if (!row.isEmpty) rows.add(row);
    cells = [];
  }

  for (var at = 0; at < text.length; at++) {
    final letter = text[at];
    if (quoted) {
      if (letter != '"') {
        cell.write(letter);
      } else if (at + 1 < text.length && text[at + 1] == '"') {
        cell.write('"');
        at++;
      } else {
        quoted = false;
      }
    } else if (letter == '"' && '$cell'.trim().isEmpty) {
      cell = StringBuffer();
      quoted = true;
    } else if (letter == sign) {
      cells.add(oneLine('$cell'));
      cell = StringBuffer();
    } else if (letter == '\n' || letter == '\r') {
      if (letter == '\r' && at + 1 < text.length && text[at + 1] == '\n') at++;
      endRow();
    } else {
      cell.write(letter);
    }
  }
  if (cell.isNotEmpty || cells.isNotEmpty) endRow();
  // A number that Excel should keep as text is sometimes written as ="0017".
  return [
    for (final row in rows)
      ListRow(row.number, [for (final cell in row.cells) _formula.firstMatch(cell)?[1] ?? cell]),
  ];
}

final _formula = RegExp(r'^="?([^"]*)"?$');

/// The sign that stands in the most lines, and the same number of times in each of them.
String _signOf(String text) {
  final lines = text.replaceAll(RegExp('"[^"]*"'), '').split(RegExp(r'\r\n?|\n'));
  final some = lines.where((line) => line.trim().isNotEmpty).take(30).toList();
  int score(String sign) {
    final times = <int, int>{};
    for (final line in some) {
      final n = sign.allMatches(line).length;
      if (n > 0) times[n] = (times[n] ?? 0) + 1;
    }
    return times.values.fold(0, (most, lines) => lines > most ? lines : most);
  }

  // With as many lines, the semicolon wins, because the comma can be the one in 348,5.
  return [';', '\t', ',', '|'].reduce((best, sign) => score(sign) > score(best) ? sign : best);
}

String _decoded(List<int> bytes) {
  if (bytes.length > 1 && (bytes[0] == 0xFF && bytes[1] == 0xFE || bytes[0] == 0xFE && bytes[1] == 0xFF)) {
    final small = bytes[0] == 0xFF;
    return String.fromCharCodes([
      for (var at = 2; at + 1 < bytes.length; at += 2)
        small ? bytes[at] | bytes[at + 1] << 8 : bytes[at] << 8 | bytes[at + 1],
    ]);
  }
  try {
    final text = utf8.decode(bytes);
    return text.startsWith('\uFEFF') ? text.substring(1) : text;
  } on FormatException {
    // Older programs on Windows write letters such as ê and ë like this.
    return latin1.decode(bytes);
  }
}
