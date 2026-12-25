import '../record.dart';

/// One old weight in a farmer's list: where it stands, what is written there, and the day of the weighing.
/// Nothing in it is filled in by the app.
class ListWeight {
  const ListWeight({
    required this.sheet,
    required this.row,
    required this.column,
    required this.heading,
    required this.text,
    this.tag = '',
    this.animal,
    this.grams,
    this.on,
    this.misses,
  });

  final String sheet;
  final int row;

  /// The key of its column, and the heading as the farmer wrote it.
  final String column, heading;

  /// Exactly as it stands in the list, and the tag of its row.
  final String text, tag;

  /// The ID of the animal, once that is known. Before that it is found by its row or its tag.
  final String? animal;

  /// Null when it is no weight, such as "siek".
  final int? grams;

  /// Null when the list doesn't say it.
  final Day? on;

  /// Why there is no day, when the row has a cell for it. Without a cell the farmer is asked about the column.
  final CellMisses? misses;

  /// The same for the same cell of the same list.
  String get id => '$sheet:$row:$column';

  ListWeight of(String animal, {String? tag}) => ListWeight(
    sheet: sheet,
    row: row,
    column: column,
    heading: heading,
    text: text,
    tag: tag ?? this.tag,
    animal: animal,
    grams: grams,
    on: on,
  );

  /// Only for one that waits for an answer, so it has a weight and no day that can't be right.
  Data toData() => {
    'sheet': sheet,
    'row': row,
    'column': column,
    if (heading != column) 'heading': heading,
    'text': text,
    if (animal != null) 'animal': animal else 'tag': tag,
    'grams': grams,
    if (on != null) 'on': on!.text,
  };

  static ListWeight fromData(Data data) => ListWeight(
    sheet: data['sheet']! as String,
    row: data['row']! as int,
    column: data['column']! as String,
    heading: data['heading'] as String? ?? data['column']! as String,
    text: data['text']! as String,
    tag: data['tag'] as String? ?? '',
    animal: data['animal'] as String?,
    grams: data['grams'] as int?,
    on: switch (data['on']) {
      final String day => Day(day),
      _ => null,
    },
  );
}

/// Why the cell with the day says no day that can be right.
enum CellMisses { day, passed }
