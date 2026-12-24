import 'dart:convert';

import 'package:archive/archive.dart';

import '../farm/list/farm_list.dart';
import 'excel_numbers.dart';
import 'xml_tags.dart';

/// Reads the sheets of an Excel file (.xlsx), which is a zip with text files inside.
///
/// Every cell gives the text that Excel shows. A formula gives its last result.
List<ListSheet> excelSheets(List<int> bytes) {
  final zip = ZipDecoder().decodeBytes(bytes);
  String? text(String path) {
    final file = zip.findFile(path);
    return file == null ? null : utf8.decode(file.content as List<int>, allowMalformed: true);
  }

  final workbook = text('xl/workbook.xml');
  if (workbook == null) throw ListProblem.otherKind;
  final places = _places(text('xl/_rels/workbook.xml.rels') ?? '');
  final texts = _sharedTexts(text('xl/sharedStrings.xml') ?? '');
  final styles = _Styles(text('xl/styles.xml') ?? '');

  final sheets = <ListSheet>[];
  var from1904 = false;
  for (final part in xmlParts(workbook)) {
    if (part is! XmlStart) continue;
    if (part.name == 'workbookPr') from1904 = _isOn(part['date1904']);
    if (part.name != 'sheet') continue;
    // A sheet with only a chart is not in this list.
    final sheet = text(places[part['id']] ?? '');
    if (sheet == null) continue;
    final reader = _SheetReader(texts, styles, from1904: from1904);
    final hidden = (part['state'] ?? 'visible') != 'visible';
    sheets.add(ListSheet(part['name'] ?? '', reader.read(sheet), hidden: hidden));
  }
  return sheets;
}

/// Where each worksheet stands in the zip.
Map<String, String> _places(String links) => {
  for (final part in xmlParts(links))
    if (part is XmlStart && part.name == 'Relationship' && (part['Type'] ?? '').endsWith('/worksheet'))
      part['Id'] ?? '': Uri.parse('/xl/').resolve(part['Target'] ?? '').path.substring(1),
};

/// Excel writes each text once, and the cells give its number.
List<String> _sharedTexts(String xml) {
  final texts = <String>[];
  final text = _TextOf();
  for (final part in xmlParts(xml)) {
    if (part is XmlEnd && part.name == 'si') texts.add(text.take());
    text.see(part);
  }
  return texts;
}

/// Collects the text inside a cell. A text can have several parts with their own look. The signs that
/// say how to pronounce a word are left out.
class _TextOf {
  final _text = StringBuffer();
  bool _inText = false, _spoken = false;

  void see(XmlPart part) {
    switch (part) {
      case XmlStart(name: 't'):
        _inText = !_spoken;
      case XmlEnd(name: 't'):
        _inText = false;
      case XmlStart(name: 'rPh'):
        _spoken = true;
      case XmlEnd(name: 'rPh'):
        _spoken = false;
      case XmlText(:final text) when _inText:
        _text.write(text);
      default:
    }
  }

  String take() {
    final text = '$_text';
    _text.clear();
    return text;
  }
}

/// What the look of a cell says: the pattern of its number, and whether it is crossed out.
class _Styles {
  _Styles(String xml) {
    final fonts = <bool>[], patterns = <int, String>{};
    var inside = '';
    for (final part in xmlParts(xml)) {
      if (part is XmlEnd && part.name == inside) inside = '';
      if (part is! XmlStart) continue;
      if (part.name == 'fonts' || part.name == 'cellXfs') inside = part.name;
      if (part.name == 'numFmt') patterns[int.parse(part['numFmtId'] ?? '0')] = part['formatCode'] ?? '';
      if (inside == 'fonts' && part.name == 'font') fonts.add(false);
      if (inside == 'fonts' && part.name == 'strike') fonts.last = _isOn(part['val'] ?? '1');
      if (inside == 'cellXfs' && part.name == 'xf') {
        final font = int.parse(part['fontId'] ?? '0'), id = int.parse(part['numFmtId'] ?? '0');
        _looks.add((patterns[id] ?? builtInPattern(id), font < fonts.length && fonts[font]));
      }
    }
  }

  final _looks = <(String pattern, bool struck)>[];

  (String pattern, bool struck) of(String? style) {
    final number = int.tryParse(style ?? '') ?? 0;
    return number < _looks.length ? _looks[number] : ('General', false);
  }
}

class _SheetReader {
  _SheetReader(this._texts, this._styles, {required this.from1904});

  final List<String> _texts;
  final _Styles _styles;
  final bool from1904;

  List<ListRow> read(String xml) {
    final rows = <ListRow>[];
    var number = 0, column = 0, struck = 0, value = '', inValue = false;
    var cells = <String>[];
    XmlStart? cell;
    final text = _TextOf();
    for (final part in xmlParts(xml)) {
      text.see(part);
      switch (part) {
        case XmlStart(name: 'row'):
          number = int.tryParse(part['r'] ?? '') ?? number + 1;
          cells = [];
          column = struck = 0;
        case XmlStart(name: 'c'):
          cell = part;
          value = '';
          text.take();
          column = _columnOf(part['r']) ?? column;
        case XmlStart(name: 'v'):
          inValue = true;
        case XmlEnd(name: 'v'):
          inValue = false;
        case XmlText(text: final more) when inValue:
          value += more;
        case XmlEnd(name: 'c') when cell != null:
          final (pattern, crossed) = _styles.of(cell['s']);
          final shown = oneLine(_shown(cell['t'], value, text.take(), pattern));
          while (cells.length <= column) {
            cells.add('');
          }
          cells[column] = shown;
          if (crossed && shown.isNotEmpty) struck++;
          column++;
        case XmlEnd(name: 'row'):
          final filled = cells.where((cell) => cell.isNotEmpty).length;
          // One cell that is not crossed out, such as a note, doesn't bring the animal back.
          if (filled > 0) rows.add(ListRow(number, cells, struck: struck * 2 > filled));
        default:
      }
    }
    return rows;
  }

  String _shown(String? type, String value, String inline, String pattern) => switch (type) {
    's' => _texts.elementAtOrNull(int.tryParse(value) ?? -1) ?? '',
    'inlineStr' => inline,
    'str' => value,
    'b' => value == '1' ? 'TRUE' : 'FALSE',
    // A formula that went wrong, such as #REF!, says nothing about an animal.
    'e' => '',
    'd' => value.length > 10 ? value.substring(0, 10) : value,
    _ => value.isEmpty ? '' : shownNumber(value, pattern, from1904: from1904),
  };
}

/// The letters of a cell such as AB12, counted from 0. Null when the cell doesn't say where it stands.
int? _columnOf(String? place) {
  var column = 0;
  for (final letter in (place ?? '').toUpperCase().codeUnits.takeWhile((sign) => sign >= 65 && sign <= 90)) {
    column = column * 26 + letter - 64;
  }
  return column == 0 ? null : column - 1;
}

bool _isOn(String? value) => value == '1' || value == 'true';
