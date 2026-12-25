import 'package:flutter/foundation.dart';

import '../../../farm/farm.dart';
import '../../../farm/list/farm_list.dart';
import '../../../farm/list/farmer_words.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/list_check.dart';
import '../../../farm/list/list_table.dart';
import '../../../farm/list/reading_plan.dart';
import '../../../farm/list/suggest_columns.dart';
import '../../../farm/list/weight_check.dart';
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

  /// The question that the farmer went back to, and the sheet that they opened, until the next answer.
  String? _again, _opened;

  ({Farm farm, int records, ListCheck check})? _checked;

  /// What the list brings, when it is read as it is now.
  ListCheck checkIn(Farm farm, Day today) {
    final last = _checked;
    if (last != null && last.farm == farm && last.records == farm.records.length) return last.check;
    final check = ListCheck(farm, rows(today), answers: answers);
    _checked = (farm: farm, records: farm.records.length, check: check);
    return check;
  }

  @override
  void notifyListeners() {
    _checked = null;
    _monthFirst = null;
    super.notifyListeners();
  }

  /// The questions about old weights, which are asked on the sheet itself. First the days, from the left to the
  /// right, because they say which weights are odd. Then what stands in one row, from the top down.
  List<ListQuestion> weightQuestions(ListCheck check) {
    final columns = {for (final (at, column) in table.columns.indexed) column.key: at};
    final rows = {for (final (at, row) in table.rows.indexed) (row.sheet, row.number): columns.length + at};
    int place(ListQuestion question) {
      final first = question.weights.first;
      return (question.about == Asks.day ? columns[first.column] : rows[(first.sheet, first.row)]) ?? 0;
    }

    return [
      for (final question in check.questions)
        if (question.isAboutWeights) question,
    ]..sort((a, b) => place(a).compareTo(place(b)));
  }

  /// Whether the app still has to ask on which day this column was weighed.
  bool asksDayOf(ListColumn column, ListCheck check) =>
      check.unanswered.any((one) => one.about == Asks.day && one.weights.first.column == column.key);

  /// The one that stands above the sheet now, once every column has a name.
  ListQuestion? weightQuestion(ListCheck check) {
    if (question != null) return null;
    final all = weightQuestions(check);
    return all.where((one) => one.key == _again).firstOrNull ??
        all.where((one) => !answers.containsKey(one.key)).firstOrNull;
  }

  /// Goes to a question that was answered before, or on to the next one with null.
  void askAgain(ListQuestion? question) {
    _again = question?.key;
    _opened = null;
    notifyListeners();
  }

  /// The sheet that is shown: the one that the farmer opened, or else the one with the question.
  String shownSheet(ListCheck check) {
    final names = sheetNames;
    bool isThere(String? name) => names.contains(name);
    if (isThere(_opened)) return _opened!;
    final asked = question?.sheets.firstOrNull ?? weightQuestion(check)?.weights.first.sheet;
    return isThere(asked) ? asked! : names.first;
  }

  List<String> get sheetNames => {for (final row in table.rows) row.sheet}.toList();

  void openSheet(String name) {
    _opened = name;
    notifyListeners();
  }

  /// The day of a weight column, from its heading or from the farmer. Null when there is none, and when each
  /// row has its own.
  Day? dayOfColumn(ListColumn column, Day today) => switch (answers[dayQuestion(column.key)]) {
    Says.note || Says.leaveOut => null,
    final day? => Day(day),
    null => dayInHeading(column.heading, today: today, monthFirst: monthFirst).day,
  };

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
    answers.remove(dayQuestion(column.key));
    _again = null;
    _opened = null;
    notifyListeners();
  }

  /// The sheets of which no column has the tags.
  bool get hasTags => {for (final row in table.rows) row.sheet}.every(
    (sheet) =>
        table.columns.any((column) => column.sheets.contains(sheet) && useOf(column).field == ListField.tag),
  );

  bool get monthFirst => _monthFirst ??= putsMonthFirst([
    for (final column in table.columns)
      if (useOf(column).field case ListField.born || ListField.weighedOn)
        ...table.valuesIn(column)
      else if (useOf(column).field == ListField.weight)
        ?writtenDay(column.heading),
  ]);
  bool? _monthFirst;

  ReadingPlan get plan =>
      ReadingPlan({for (final column in table.columns) column.key: useOf(column)}, monthFirst: monthFirst);

  List<ListAnimal> rows(Day today) => readAnimals(table, plan, today: today);

  void answer(String question, String answer) {
    answers[question] = answer;
    _again = null;
    _opened = null;
    notifyListeners();
  }
}
