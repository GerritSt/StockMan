import 'list_table.dart';
import 'farmer_words.dart';
import 'reading_plan.dart';

/// What the app thinks a column holds. When it is not [sure], it asks, and offers the [likely] answers.
class Suggestion {
  const Suggestion(this.use, {this.sure = true, this.likely = const []});

  final ColumnUse use;
  final bool sure;
  final List<ColumnUse> likely;
}

/// Suggests what each column holds, from its heading and from what stands in it. By the key of the column.
///
/// An [earlier] plan of this farm goes first, because the farmer checked that one.
Map<String, Suggestion> suggestColumns(ListTable table, {ReadingPlan? earlier}) {
  final all = {
    for (final column in table.columns)
      column.key: _suggest(column, table.valuesIn(column).take(300).toList()),
  };
  if (earlier != null) {
    for (final column in table.columns) {
      if (earlier.columns[column.key] case final use? when column.heading.isNotEmpty) {
        all[column.key] = Suggestion(use);
      }
    }
  }
  _daysOfWeights(table, all);
  _oneOfEach(table, all, keep: earlier?.columns.keys.toSet() ?? const {});
  for (final sheet in {for (final row in table.rows) row.sheet}) {
    final columns = table.columns.where((column) => column.sheets.contains(sheet));
    if (!columns.any((column) => all[column.key]!.use.field == ListField.tag)) _findTag(table, columns, all);
  }
  return all;
}

Suggestion _suggest(ListColumn column, List<String> values) {
  if (isOwnHeading(column.heading)) return const Suggestion(ColumnUse.leftOut);
  if (isBirthWeight(column.heading)) return Suggestion(ColumnUse.own(column.heading));
  final field = fieldOfHeading(column.heading);
  if (values.isEmpty) return Suggestion(field == null ? ColumnUse.leftOut : ColumnUse(field));
  if (field != null) {
    final use = ColumnUse(field);
    if (_fits(field, values)) return Suggestion(use);
    final other = _fieldOfValues(values);
    return Suggestion(
      use,
      sure: false,
      likely: [use, if (other != null) ColumnUse(other), ColumnUse.leftOut],
    );
  }
  final other = _isDayWithNumbers(column.heading, values) ? ListField.weight : _fieldOfValues(values);
  if (other != null) {
    return Suggestion(ColumnUse(other), sure: false, likely: [ColumnUse(other), ColumnUse.leftOut]);
  }
  return const Suggestion(
    ColumnUse.leftOut,
    sure: false,
    likely: [ColumnUse.leftOut, ColumnUse(ListField.note)],
  );
}

/// Such as 12/11/2025 with 348 and 412 below it. That is how many farmers write down a weighing.
bool _isDayWithNumbers(String heading, List<String> values) =>
    (dayOf(heading) != null || dayOf(heading, monthFirst: true) != null) &&
    _part(values, (value) => gramsOf(value) != null) > 0.6;

/// A column called only Datum has the days of the weights, when it stands on a sheet with a weight that has no
/// day of its own.
void _daysOfWeights(ListTable table, Map<String, Suggestion> all) {
  for (final column in table.columns.where((one) => isAnyDay(one.heading))) {
    if (all[column.key]!.sure || !_fits(ListField.weighedOn, table.valuesIn(column).toList())) continue;
    final weighed = table.columns.any(
      (one) =>
          one.isBeside(column) &&
          all[one.key]!.use.field == ListField.weight &&
          !_saysDay.hasMatch(one.heading),
    );
    if (weighed) all[column.key] = const Suggestion(ColumnUse(ListField.weighedOn));
  }
}

final _saysDay = RegExp(r'\d');

/// Whether what stands in the column can be what its heading says.
bool _fits(ListField field, List<String> values) => switch (field) {
  ListField.tag || ListField.oldTag || ListField.mother => _part(values, _isTagLike) > 0.5,
  // Red, black and brown are also the colours of cattle.
  ListField.colour =>
    _part(values, (value) => colourOf(value) != null) > 0.6 &&
        _part(values, (value) => const {'red', 'black', 'brown'}.contains(colourOf(value))) < 0.5,
  ListField.kind => _part(values, (value) => kindOf(value) != null) > 0.6,
  ListField.born || ListField.weighedOn => _part(values, isDate) > 0.6,
  ListField.weight => _part(values, (value) => gramsOf(value) != null) > 0.6,
  _ => true,
};

/// What it is by its values alone. The words are clear enough to guess, but the farmer still says so.
ListField? _fieldOfValues(List<String> values) {
  bool most(bool Function(String value) test) => _part(values, test) > 0.8;
  if (most((value) => kindOf(value) != null)) return ListField.kind;
  if (most((value) => colourOf(value) != null)) return ListField.colour;
  if (most(isKnownBreed)) return ListField.breed;
  if (most((value) => dayOf(value) != null || dayOf(value, monthFirst: true) != null)) return ListField.born;
  if (most(isGone)) return ListField.gone;
  return null;
}

/// Two columns can't both be the tag. The clearest heading keeps it, and the app asks about the other.
void _oneOfEach(ListTable table, Map<String, Suggestion> all, {required Set<String> keep}) {
  for (final field in ListField.values.where((field) => !field.canRepeat)) {
    int rank(ListColumn column) =>
        (keep.contains(column.key) ? 0 : 4) +
        (isVagueHeading(column.heading) ? 2 : 0) +
        (all[column.key]!.sure ? 0 : 1);
    final same = [
      for (final column in table.columns)
        if (all[column.key]!.use.field == field) column,
    ];
    for (final column in same) {
      final better = same.any(
        (other) =>
            other != column &&
            other.isBeside(column) &&
            (rank(other) < rank(column) ||
                rank(other) == rank(column) && same.indexOf(other) < same.indexOf(column)),
      );
      if (!better) continue;
      final values = table.valuesIn(column).toList();
      all[column.key] = field == ListField.tag && _onlyCounts(values)
          // 1, 2, 3 beside the tags only counts the rows.
          ? const Suggestion(ColumnUse.leftOut)
          : Suggestion(
              ColumnUse.leftOut,
              sure: false,
              likely: [
                ColumnUse.leftOut,
                ColumnUse(field == ListField.tag ? ListField.oldTag : ListField.note),
                if (field == ListField.tag) const ColumnUse(ListField.official),
              ],
            );
    }
  }
}

/// No heading says where the tags are. Then the app asks about the column that looks most like it.
void _findTag(ListTable table, Iterable<ListColumn> columns, Map<String, Suggestion> all) {
  ListColumn? best;
  var most = 0.5;
  for (final column in columns) {
    final use = all[column.key]!;
    if (use.sure && !use.use.isLeftOut) continue;
    final values = table.valuesIn(column).toList();
    if (values.isEmpty || _part(values, isDate) > 0.5) continue;
    // Tags differ from each other. Weights often don't.
    final score = _part(values, _isTagLike) * values.toSet().length / values.length;
    if (score > most) (best, most) = (column, score);
  }
  if (best == null) return;
  const tag = ColumnUse(ListField.tag);
  all[best.key] = const Suggestion(tag, sure: false, likely: [tag, ColumnUse.leftOut]);
}

double _part(List<String> values, bool Function(String value) test) =>
    values.isEmpty ? 0 : values.where(test).length / values.length;

bool _isTagLike(String value) =>
    value.length <= 15 && value.contains(RegExp(r'\d')) && !value.contains('/') && dayOf(value) == null;

bool _onlyCounts(List<String> values) =>
    values.length > 1 &&
    values.indexed.every((one) => int.tryParse(one.$2) == (int.tryParse(values.first) ?? -1) + one.$1);
