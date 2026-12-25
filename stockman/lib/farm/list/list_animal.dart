import '../breed.dart';
import '../record.dart';
import 'list_table.dart';
import 'farmer_words.dart';
import 'list_weight.dart';
import 'reading_plan.dart';

/// One row of a list, read by the plan. Nothing in it was guessed: what the app can't read keeps the
/// farmer's own words in [details].
class ListAnimal {
  const ListAnimal({
    required this.sheet,
    required this.row,
    this.tag = '',
    this.colour = '',
    this.kind = '',
    this.breed,
    this.born,
    this.mother = '',
    this.group = '',
    this.details = const {},
    this.struck = false,
    this.gone = false,
    this.isAnimal = true,
    this.isWeighing = false,
    this.weights = const [],
    this.mark = '',
  });

  final String sheet;
  final int row;

  /// Exactly as it stands in the list. 0017 is not 17.
  final String tag, colour, kind, mother, group;
  final Breed? breed;
  final Day? born;

  /// What StockMan has no place for, by its name: the farmer's own columns, an old tag number, or a birth
  /// year without a day.
  final Map<String, String> details;

  final bool struck;

  /// The list says that it was sold or that it died.
  final bool gone;

  /// False for a total or a loose remark below the list.
  final bool isAnimal;

  /// It is a weighing of an animal that stands somewhere else, on a sheet with a row for each weighing.
  final bool isWeighing;

  /// The old weights in the row, also what is no weight or has no day.
  final List<ListWeight> weights;

  /// Everything in the row. It tells the same row again in a later list, also when it has no tag.
  final String mark;

  /// The same for the same row of the same list.
  String get id => '$sheet:$row';

  Iterable<ListWeight> get _canLoad =>
      weights.where((weight) => weight.grams != null && weight.misses == null);

  Data toData() => {
    'sheet': sheet,
    'row': row,
    if (tag.isNotEmpty) 'tag': tag,
    if (colour.isNotEmpty) 'colour': colour,
    if (kind.isNotEmpty) 'kind': kind,
    if (breed != null) 'breed': breed!.toData(),
    if (born != null) 'born': born!.text,
    if (mother.isNotEmpty) 'mother': mother,
    if (group.isNotEmpty) 'group': group,
    if (details.isNotEmpty) 'details': details,
    if (struck) 'struck': true,
    if (_canLoad case final weights when weights.isNotEmpty)
      'weights': [for (final weight in weights) weight.toData()],
    'mark': mark,
  };

  static ListAnimal fromData(Data data) => ListAnimal(
    sheet: data['sheet'] as String,
    row: data['row'] as int,
    tag: data['tag'] as String? ?? '',
    colour: data['colour'] as String? ?? '',
    kind: data['kind'] as String? ?? '',
    breed: Breed.fromData(data['breed']),
    born: switch (data['born']) {
      final String day => Day(day),
      _ => null,
    },
    mother: data['mother'] as String? ?? '',
    group: data['group'] as String? ?? '',
    details: (data['details'] as Map? ?? const {}).cast(),
    struck: data['struck'] == true,
    weights: [for (final weight in data['weights'] as List? ?? const []) ListWeight.fromData(weight as Data)],
    mark: data['mark'] as String? ?? '',
  );
}

/// Where a row stood and what was in it, and the ID of the animal that it became. Two calves without a tag can
/// look the same, so the place counts too.
typedef RowMark = ({String id, String mark, String? animal});

/// The names under which the app keeps what it could not put in its own place.
abstract final class Kept {
  static const born = 'Born', breed = 'Breed', kind = 'Kind', colour = 'Tag colour', mother = 'Mother';
  static const official = 'Official number', oldTag = 'Old tag number', note = 'Note';

  /// The tag in the list, of an animal that is loaded without one.
  static const tag = 'Tag in the list';
}

/// Tags that a farmer would call the same: C-01 and c-01, but not 0017 and 17.
String sameTag(String tag) => tag.toUpperCase().replaceAll(' ', '');

/// Reads every row by the [plan]. [today] keeps a birth date in the future out.
List<ListAnimal> readAnimals(ListTable table, ReadingPlan plan, {required Day today}) {
  final weighings = {
    for (final sheet in {for (final row in table.rows) row.sheet})
      if (isWeighingSheet(table, plan, sheet)) sheet,
  };
  final weights = _WeightColumns(table, plan, today);
  return [
    for (final row in table.rows)
      _read(table, row, plan, today, weights.of(row), isWeighing: weighings.contains(row.sheet)),
  ];
}

/// Whether a sheet has a row for each weighing: a tag, a day and a weight, and nothing that says what animal
/// it is. The same tag then stands there many times.
bool isWeighingSheet(ListTable table, ReadingPlan plan, String sheet) {
  final fields = {
    for (final column in table.columns)
      if (column.sheets.contains(sheet)) plan.columns[column.key]?.field,
  };
  const animal = {ListField.kind, ListField.breed, ListField.born, ListField.mother, ListField.colour};
  return fields.containsAll(const [ListField.tag, ListField.weight, ListField.weighedOn]) &&
      fields.intersection(animal).isEmpty;
}

/// Reads the weights of each row, with the day from the heading or from the column with days beside it.
class _WeightColumns {
  _WeightColumns(this.table, this.plan, this.today);

  final ListTable table;
  final ReadingPlan plan;
  final Day today;
  late final _columns = [
    for (final (at, column) in table.columns.indexed)
      if (plan.columns[column.key]?.field == ListField.weight)
        (at, column, dayInHeading(column.heading, today: today, monthFirst: plan.monthFirst).day),
  ];
  late final _dayCells = {
    for (final sheet in {for (final row in table.rows) row.sheet}) sheet: _dayCellsOn(sheet),
  };
  late final _tag = [
    for (final (at, column) in table.columns.indexed)
      if (plan.columns[column.key]?.field == ListField.tag) at,
  ];

  List<ListWeight> of(TableRow row) {
    final weights = <ListWeight>[];
    for (final (at, column, day) in _columns) {
      final text = row.cells[at];
      if (text.isEmpty) continue;
      final cell = day != null ? null : _dayCells[row.sheet]![at];
      final written = cell == null ? day : dayOf(row.cells[cell], monthFirst: plan.monthFirst);
      final passed = written == null || !written.isAfter(today);
      weights.add(
        ListWeight(
          sheet: row.sheet,
          row: row.number,
          column: column.key,
          heading: column.heading,
          text: text,
          tag: _tag.map((at) => row.cells[at]).where((tag) => tag.isNotEmpty).join(', '),
          grams: gramsOf(text),
          on: passed ? written : null,
          misses: cell == null
              ? null
              : (written == null ? CellMisses.day : (passed ? null : CellMisses.passed)),
        ),
      );
    }
    return weights;
  }

  /// Which column has the days of each weight column on this sheet. They stand in pairs, and the first column
  /// says whether the day comes before its weight or after it. A weight with a day in its heading needs none.
  Map<int, int> _dayCellsOn(String sheet) {
    final undated = {
      for (final (at, _, day) in _columns)
        if (day == null) at,
    };
    final pairs = <int, int>{};
    bool? dayFirst;
    int? weight, day;
    for (final (at, column) in table.columns.indexed) {
      if (!column.sheets.contains(sheet)) continue;
      if (undated.contains(at)) {
        weight = at;
        dayFirst ??= false;
      } else if (plan.columns[column.key]?.field == ListField.weighedOn) {
        day = at;
        dayFirst ??= true;
      } else {
        continue;
      }
      if (weight == null || day == null || (day < weight) != dayFirst) continue;
      pairs[weight] = day;
      (weight, day) = (null, null);
    }
    return pairs;
  }
}

ListAnimal _read(
  ListTable table,
  TableRow row,
  ReadingPlan plan,
  Day today,
  List<ListWeight> weights, {
  required bool isWeighing,
}) {
  final found = <ListField, List<String>>{}, details = <String, String>{};
  for (final (at, column) in table.columns.indexed) {
    final value = row.cells[at], use = plan.columns[column.key] ?? ColumnUse.leftOut;
    if (value.isEmpty) continue;
    if (use.field case final field?) (found[field] ??= []).add(value);
    if (use.ownName case final name?) details[name] = value;
  }
  String value(ListField field) => found[field]?.join(', ') ?? '';

  /// Reads a value, or keeps the farmer's words when that can't be done.
  T? read<T>(ListField field, String name, T? Function(String text) work) {
    final text = value(field), result = text.isEmpty ? null : work(text);
    if (text.isNotEmpty && result == null) details[name] = text;
    return result;
  }

  final tag = value(ListField.tag);
  if (isWeighing) {
    return ListAnimal(
      sheet: row.sheet,
      row: row.number,
      tag: tag,
      struck: row.struck,
      // A total below the list, or a remark, has no weight of an animal.
      isAnimal: tag.isNotEmpty && !isTotal(tag) && weights.isNotEmpty,
      isWeighing: true,
      weights: weights,
      mark: row.cells.join('|'),
    );
  }
  final kind =
      read(ListField.kind, Kept.kind, kindOf) ??
      (found[ListField.kind] == null ? kindOf(_noYear(row.sheet)) : null);
  final breed = read(ListField.breed, Kept.breed, breedOf);
  final born = read(ListField.born, Kept.born, (text) => _born(text, plan, today));
  final colour = read(ListField.colour, Kept.colour, colourOf);
  for (final (field, name) in const [
    (ListField.official, Kept.official),
    (ListField.oldTag, Kept.oldTag),
    (ListField.note, Kept.note),
  ]) {
    if (value(field).isNotEmpty) details[name] = value(field);
  }

  // A row counts as an animal when it has a tag, or at least two things that say what it is.
  const says = {ListField.kind, ListField.breed, ListField.born, ListField.mother, ListField.colour};
  final total = isTotal(tag) || tag.isEmpty && row.cells.any((cell) => cell.isNotEmpty && isTotal(cell));
  final isAnimal = !total && (tag.isNotEmpty || found.keys.where(says.contains).length > 1);
  return ListAnimal(
    sheet: row.sheet,
    row: row.number,
    tag: tag,
    colour: colour ?? '',
    kind: kind ?? '',
    breed: breed,
    born: born,
    mother: value(ListField.mother),
    group: value(ListField.group),
    details: details,
    struck: row.struck,
    gone: isGone(value(ListField.gone)),
    isAnimal: isAnimal,
    weights: isAnimal ? weights : const [],
    mark: row.cells.join('|'),
  );
}

/// A sheet called Kalwers 2026 says what is on it, when no column does.
String _noYear(String sheet) => sheet.replaceAll(RegExp(r'\d'), '');

/// Only a day that can be true. Cattle don't get older than 30 years.
Day? _born(String text, ReadingPlan plan, Day today) {
  final day = dayOf(text, monthFirst: plan.monthFirst);
  if (day == null || day.isAfter(today) || day.daysUntil(today) > 30 * 365) return null;
  return day;
}
