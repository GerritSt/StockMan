import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/output/farm_file.dart';
import 'package:stockman/output/file_choice.dart';

void main() {
  const tag = FileColumn('Tag'), colour = FileColumn('Tag colour'), kind = FileColumn('Kind');
  const breed = FileColumn('Breed'), group = FileColumn('Group');
  FileSheet cattle([List<FileColumn> columns = const [tag, colour, kind, breed, group]]) => FileSheet(
    name: 'Cattle',
    says: '1 animal',
    columns: columns,
    rows: [
      [for (final column in columns) 'the ${column.id}'],
    ],
  );
  const weights = FileSheet(name: 'Weights', says: 'No weights', columns: [tag], rows: []);
  final sheet = cattle();

  List<String> headings(FileChoice choice, [FileSheet? of]) => [
    for (final column in choice.shown(of ?? sheet).columns) column.heading,
  ];

  test('without a choice the file is whole', () {
    expect(FileChoice.whole.isWhole([sheet, weights]), isTrue);
    expect(FileChoice.whole.apply([sheet, weights]).map((one) => one.name), ['Cattle', 'Weights']);
    expect(headings(FileChoice.whole), ['Tag', 'Tag colour', 'Kind', 'Breed', 'Group']);
  });

  test('what stands below a heading goes along with it', () {
    final choice = FileChoice.whole
        .withColumn(sheet, colour, isIn: false)
        .moved(sheet, group, -1)
        .withHeading(sheet, kind, 'Type');
    expect(headings(choice), ['Tag', 'Type', 'Group', 'Breed']);
    expect(choice.shown(sheet).rows.single, ['the Tag', 'the Kind', 'the Group', 'the Breed']);
    expect(choice.isWhole([sheet]), isFalse);
  });

  test('a column that is left out is no step', () {
    final choice = FileChoice.whole.withColumn(sheet, colour, isIn: false).moved(sheet, kind, -1);
    expect(headings(choice), ['Kind', 'Tag', 'Breed', 'Group']);
    expect(headings(choice.moved(sheet, kind, -1)), headings(choice));
    expect(headings(choice.moved(sheet, group, 1)), headings(choice));
  });

  test('everything goes back the way it was, one by one', () {
    var choice = FileChoice.whole
        .withColumn(sheet, colour, isIn: false)
        .moved(sheet, breed, 1)
        .withHeading(sheet, kind, 'Type')
        .withSheet(weights, isIn: false);
    expect(choice.apply([sheet, weights]).map((one) => one.name), ['Cattle']);
    choice = choice
        .withColumn(sheet, colour, isIn: true)
        .moved(sheet, breed, -1)
        .withHeading(sheet, kind, 'Kind')
        .withSheet(weights, isIn: true);
    expect(choice.isWhole([sheet, weights]), isTrue);
  });

  test('the phone keeps it', () {
    final choice = FileChoice.whole
        .withColumn(sheet, colour, isIn: false)
        .moved(sheet, group, -1)
        .withHeading(sheet, kind, 'Type')
        .withSheet(weights, isIn: false);
    final kept = FileChoice.fromData(jsonDecode(jsonEncode(choice.toData())) as Map<String, Object?>);
    expect(headings(kept), headings(choice));
    expect(kept.hasSheet(weights), isFalse);
    expect(kept.toData(), choice.toData());
  });

  test('a column that is new since then is in the file, and one that is gone is no problem', () {
    final choice = FileChoice.whole
        .withColumn(sheet, colour, isIn: false)
        .moved(sheet, group, -1)
        .withHeading(sheet, breed, 'Race');
    const horns = FileColumn('own Horns', 'Horns');
    expect(headings(choice, cattle(const [tag, colour, kind, horns, group])), [
      'Tag',
      'Kind',
      'Horns',
      'Group',
    ]);
  });
}
