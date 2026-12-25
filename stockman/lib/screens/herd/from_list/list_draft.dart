import 'package:flutter/foundation.dart';

import '../../../farm/list/farm_list.dart';
import '../../../farm/list/farmer_words.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/list_table.dart';
import '../../../farm/list/reading_plan.dart';
import '../../../farm/list/suggest_columns.dart';
import '../../../farm/record.dart';

/// The list that is being checked, from choosing the sheets to loading the cattle. Nothing of it is saved
/// before the farmer loads it.
class ListDraft extends ChangeNotifier {
  ListDraft(this.list, {this.earlier}) {
    for (final sheet in list.sheets) {
      if (_looksLikeCattle(sheet)) sheets.add(sheet);
    }
    if (sheets.isEmpty) sheets.add(list.sheets.first);
    _readColumns();
  }

  final FarmList list;

  /// How an earlier list of this farm was read.
  final ReadingPlan? earlier;

  /// The sheets to read.
  final sheets = <ListSheet>{};

  late ListTable table;
  late Map<String, Suggestion> _suggested;
  final _uses = <String, ColumnUse>{};

  /// The columns that the farmer said something about.
  final _answered = <String>{};

  /// What the farmer said about some rows, by the key of the question.
  final answers = <String, String>{};

  /// Not the sheet with cattle that were sold, and not one without tags.
  static bool _looksLikeCattle(ListSheet sheet) =>
      !sheet.hidden &&
      !isGone(sheet.name) &&
      suggestColumns(ListTable([sheet])).values.any((one) => one.use.field == ListField.tag);

  void turnSheet(ListSheet sheet) {
    if (!sheets.remove(sheet)) sheets.add(sheet);
    _readColumns();
    notifyListeners();
  }

  void _readColumns() {
    // In the order of the file, not of the taps.
    table = ListTable(list.sheets.where(sheets.contains).toList());
    _suggested = suggestColumns(table, earlier: earlier);
  }

  ColumnUse useOf(ListColumn column) => _uses[column.key] ?? _suggested[column.key]!.use;
  List<ColumnUse> likelyFor(ListColumn column) => _suggested[column.key]!.likely;

  /// Whether the app still has to ask about this column.
  bool isOpen(ListColumn column) => !_suggested[column.key]!.sure && !_answered.contains(column.key);

  /// All columns that were or are a question.
  List<ListColumn> get asked => [
    for (final column in table.columns)
      if (!_suggested[column.key]!.sure) column,
  ];

  /// The question that stands above the sheet now. Null when every column has a name.
  ListColumn? get question => table.columns.where(isOpen).firstOrNull;

  /// Which other column on the same sheet holds this now.
  ListColumn? holds(ListField field, {required ListColumn except}) => field.canRepeat
      ? null
      : table.columns
            .where(
              (one) => one != except && one.isBeside(except) && !isOpen(one) && useOf(one).field == field,
            )
            .firstOrNull;

  /// The farmer says what is in a column. Another column that held the same is then left out.
  void setUse(ListColumn column, ColumnUse use) {
    if (use.field case final field?) {
      if (holds(field, except: column) case final other?) _uses[other.key] = ColumnUse.leftOut;
    }
    _uses[column.key] = use;
    _answered.add(column.key);
    notifyListeners();
  }

  /// The sheets of which no column has the tags.
  bool get hasTags => {for (final row in table.rows) row.sheet}.every(
    (sheet) =>
        table.columns.any((column) => column.sheets.contains(sheet) && useOf(column).field == ListField.tag),
  );

  bool get monthFirst => putsMonthFirst([
    for (final column in table.columns)
      if (useOf(column).field == ListField.born) ...table.valuesIn(column),
  ]);

  ReadingPlan get plan =>
      ReadingPlan({for (final column in table.columns) column.key: useOf(column)}, monthFirst: monthFirst);

  List<ListAnimal> rows(Day today) => readAnimals(table, plan, today: today);

  void answer(String question, String answer) {
    answers[question] = answer;
    notifyListeners();
  }
}
