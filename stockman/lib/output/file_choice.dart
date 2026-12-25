import 'farm_file.dart';

/// A column with what the farmer decided about it.
typedef ChosenColumn = ({FileColumn column, String heading, bool isIn});

/// Which sheets and columns are in the file, in which order and under which name. It never changes a record.
///
/// It only holds what differs from the whole file. So a column that is new, such as one of the farmer's own
/// list, is always in it until someone leaves it out.
class FileChoice {
  const FileChoice._(this._sheets);

  /// Everything in it, as StockMan makes it.
  static const whole = FileChoice._({});

  /// By the ID of the sheet.
  final Map<String, _SheetChoice> _sheets;

  _SheetChoice _of(FileSheet sheet) => _sheets[sheet.id] ?? const _SheetChoice();

  bool hasSheet(FileSheet sheet) => !_of(sheet).out;

  /// Every column of a sheet in the order of the file, also those that are left out.
  List<ChosenColumn> columnsOf(FileSheet sheet) {
    final chosen = _of(sheet);
    return [
      for (final column in _ordered(sheet))
        (
          column: column,
          heading: chosen.names[column.id] ?? column.heading,
          isIn: !chosen.leftOut.contains(column.id),
        ),
    ];
  }

  /// A column that was not there yet when the farmer moved one stands after the one that it follows in the
  /// whole file.
  List<FileColumn> _ordered(FileSheet sheet) {
    final order = _of(sheet).order;
    if (order.isEmpty) return sheet.columns;
    final byId = {for (final column in sheet.columns) column.id: column};
    final columns = [for (final id in order) ?byId[id]];
    for (final (at, column) in sheet.columns.indexed) {
      if (columns.contains(column)) continue;
      columns.insert(at == 0 ? 0 : columns.indexOf(sheet.columns[at - 1]) + 1, column);
    }
    return columns;
  }

  /// Whether the file has everything in it, in its own order and with its own names.
  bool isWhole(List<FileSheet> sheets) => sheets.every(
    (sheet) =>
        hasSheet(sheet) &&
        columnsOf(sheet).indexed.every(
          (one) =>
              one.$2.isIn &&
              one.$2.column == sheet.columns[one.$1] &&
              one.$2.heading == one.$2.column.heading,
        ),
  );

  /// The sheets as they go into the file.
  List<FileSheet> apply(List<FileSheet> sheets) => [
    for (final sheet in sheets)
      if (hasSheet(sheet)) shown(sheet),
  ];

  /// One sheet with only the columns that are in the file.
  FileSheet shown(FileSheet sheet) {
    final columns = columnsOf(sheet).where((one) => one.isIn).toList();
    final places = [for (final one in columns) sheet.columns.indexOf(one.column)];
    return FileSheet(
      id: sheet.id,
      name: sheet.name,
      says: sheet.says,
      columns: [for (final one in columns) FileColumn(one.column.id, one.heading)],
      rows: [
        for (final row in sheet.rows) [for (final place in places) row[place]],
      ],
    );
  }

  FileChoice withSheet(FileSheet sheet, {required bool isIn}) => _with(sheet, _of(sheet).but(out: !isIn));

  FileChoice withColumn(FileSheet sheet, FileColumn column, {required bool isIn}) {
    final leftOut = {..._of(sheet).leftOut};
    isIn ? leftOut.remove(column.id) : leftOut.add(column.id);
    return _with(sheet, _of(sheet).but(leftOut: leftOut));
  }

  /// Another heading above a column. Its own again when [heading] is null.
  FileChoice withHeading(FileSheet sheet, FileColumn column, String? heading) {
    final names = {..._of(sheet).names}..remove(column.id);
    if (heading != null && heading != column.heading) names[column.id] = heading;
    return _with(sheet, _of(sheet).but(names: names));
  }

  /// Moves a column one place [by] -1 or 1. Those that are left out are no step, because nobody sees them.
  FileChoice moved(FileSheet sheet, FileColumn column, int by) {
    final columns = columnsOf(sheet), at = columns.indexWhere((one) => one.column.id == column.id);
    var to = at + by;
    while (to >= 0 && to < columns.length && !columns[to].isIn) {
      to += by;
    }
    if (to < 0 || to >= columns.length) return this;
    columns.insert(to, columns.removeAt(at));
    return _with(sheet, _of(sheet).but(order: [for (final one in columns) one.column.id]));
  }

  FileChoice _with(FileSheet sheet, _SheetChoice choice) => FileChoice._({..._sheets, sheet.id: choice});

  /// How the phone keeps it. The words in here stay as they are.
  Map<String, Object?> toData() => {
    for (final MapEntry(key: sheet, value: choice) in _sheets.entries)
      sheet: {
        if (choice.out) 'out': true,
        if (choice.order.isNotEmpty) 'order': choice.order,
        if (choice.leftOut.isNotEmpty) 'leftOut': choice.leftOut.toList(),
        if (choice.names.isNotEmpty) 'names': choice.names,
      },
  };

  static FileChoice fromData(Map<String, Object?> data) => FileChoice._({
    for (final MapEntry(key: sheet, value: choice) in data.entries)
      if (choice is Map)
        sheet: _SheetChoice(
          out: choice['out'] == true,
          order: (choice['order'] as List? ?? const []).cast(),
          leftOut: {...(choice['leftOut'] as List? ?? const []).cast()},
          names: (choice['names'] as Map? ?? const {}).cast(),
        ),
  });
}

class _SheetChoice {
  const _SheetChoice({
    this.out = false,
    this.order = const [],
    this.leftOut = const {},
    this.names = const {},
  });

  final bool out;

  /// The IDs of all columns, once one was moved. Empty before that.
  final List<String> order;
  final Set<String> leftOut;

  /// The headings that the farmer gave, by the ID of the column.
  final Map<String, String> names;

  _SheetChoice but({bool? out, List<String>? order, Set<String>? leftOut, Map<String, String>? names}) =>
      _SheetChoice(
        out: out ?? this.out,
        order: order ?? this.order,
        leftOut: leftOut ?? this.leftOut,
        names: names ?? this.names,
      );
}
