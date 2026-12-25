import 'package:stockman/farm/list/farm_list.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/farm/list/reading_plan.dart';
import 'package:stockman/farm/list/suggest_columns.dart';
import 'package:stockman/farm/record.dart';

/// Small lists to try in a test. All cattle in them are invented.

/// A sheet from text: one line for each row, with | between the cells. A row that starts with ~ is crossed
/// out.
ListSheet sheetOf(String text, {String name = 'Koeie'}) => ListSheet(name, [
  for (final (at, line) in text.trim().split('\n').indexed)
    ListRow(at + 1, [
      for (final cell in line.trim().replaceFirst('~', '').split('|')) cell.trim(),
    ], struck: line.trim().startsWith('~')),
]);

ListTable tableOf(String text, {String name = 'Koeie'}) => ListTable([sheetOf(text, name: name)]);

final listDay = Day('2027-01-04');

/// How the app reads this list when the farmer agrees with everything.
ReadingPlan planOf(ListTable table, {ReadingPlan? earlier}) => ReadingPlan({
  for (final MapEntry(:key, :value) in suggestColumns(table, earlier: earlier).entries) key: value.use,
});

List<ListAnimal> rowsOf(String text, {String name = 'Koeie'}) {
  final table = tableOf(text, name: name);
  return readAnimals(table, planOf(table), today: listDay);
}
