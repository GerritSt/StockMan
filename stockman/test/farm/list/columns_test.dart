import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/list/farmer_words.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/farm/list/reading_plan.dart';
import 'package:stockman/farm/list/suggest_columns.dart';

import 'lists.dart';

void main() {
  /// What the app makes of each column, with a ? when it asks.
  List<String> read(ListTable table, {ReadingPlan? earlier}) {
    final all = suggestColumns(table, earlier: earlier);
    return [
      for (final column in table.columns)
        '${all[column.key]!.use.field?.name ?? all[column.key]!.use.ownName ?? 'out'}'
            '${all[column.key]!.sure ? '' : '?'}',
    ];
  }

  test('Afrikaans and English headings are known, however they are typed', () {
    expect(
      read(
        tableOf('''
          OORMERK-NR. | Kleur | Ras | Geslag | Gebore | Moer | Gewig 12/11 | Groep | Opmerking
          0017 | Blou | Bonsmara | Koei | 2019 | 0011 | 412 | 2 | mak'''),
      ),
      ['tag', 'colour', 'breed', 'kind', 'born', 'mother', 'weight', 'group', 'note'],
    );
    expect(
      read(
        tableOf('''
          Animal ID | Tag colour | Breed | Sex | DOB | Dam | Weight (kg) | Status | Old tag
          0017 | Blue | Angus | Heifer | 2024-03-05 | 11 | 412 | Sold | 9'''),
      ),
      ['tag', 'colour', 'breed', 'kind', 'born', 'mother', 'weight', 'gone', 'oldTag'],
    );
  });

  test('a title and empty lines above the headings are skipped', () {
    final table = tableOf('Beeste 2026 | | \n | | \nOormerk | Ras | Kleur\n17 | Angus | Geel');
    expect([for (final column in table.columns) column.heading], ['Oormerk', 'Ras', 'Kleur']);
    expect(table.rows.single.number, 4);
  });

  test('a column with a heading that nobody knows is a question, and so is one without a heading', () {
    final table = tableOf('Oormerk | Xyz | \n17 | ja | D\n18 | nee | D');
    expect(read(table), ['tag', 'out?', 'out?']);
  });

  test('a column that holds something else than its heading says is a question', () {
    // Kleur is the colour of the cattle here, not of their tags.
    expect(read(tableOf('Oormerk | Kleur\n1 | rooi\n2 | swart\n3 | rooi\n4 | rooi'))[1], endsWith('?'));
    expect(read(tableOf('Oormerk | Gebore\n1 | mak\n2 | wild\n3 | mak'))[1], endsWith('?'));
  });

  test('of two columns that can be the tag only one is, and a column that counts the rows is left out', () {
    expect(read(tableOf('Nr | Oormerk | Ras\n1 | A-9 | Angus\n2 | A-4 | Angus\n3 | A-6 | Angus')), [
      'out',
      'tag',
      'breed',
    ]);
    expect(read(tableOf('Oormerk | Nr | Ras\nA-9 | 55 | Angus\nA-4 | 20 | Angus')), ['tag', 'out?', 'breed']);
  });

  test('without a heading for the tags the app asks about the column that looks like it', () {
    expect(read(tableOf('Dinges | Ras\n0017 | Angus\n17 | Angus\n18 | Angus')), ['tag?', 'breed']);
  });

  test('sheets with their columns in another order are read as one list', () {
    final table = ListTable([
      sheetOf('Oormerk nr | Ras\n17 | Angus'),
      sheetOf('Ras | Nr\nNguni | C-1', name: 'Kalwers'),
    ]);
    // Oormerk nr and Nr are on different sheets, so both can be the tag.
    expect(read(table), ['tag', 'breed', 'tag']);
  });

  test('the next list is read the way the farmer said the first time', () {
    final first = tableOf('Oormerk | Xyz | Merk\n17 | ja | D');
    final plan = ReadingPlan({
      for (final (at, column) in first.columns.indexed)
        column.key: [const ColumnUse(ListField.tag), const ColumnUse.own('Dipped'), ColumnUse.leftOut][at],
    });
    final kept = ReadingPlan.fromData(plan.toData());
    expect(read(tableOf('Oormerk | Merk | Xyz | Nuut\n18 | D | nee | 5'), earlier: kept), [
      'tag',
      'out',
      'Dipped',
      'out?',
    ]);
  });

  test('kinds, colours and breeds in both languages', () {
    expect(
      [
        for (final word in ['Koei', 'vers', 'BUL', 'Os', 'kalf', 'Heifer', 'ox', 'M', 'manlik']) kindOf(word),
      ],
      [
        'cow', 'heifer', 'bull', 'steer', 'calf', 'heifer', 'steer', null, null, //
      ],
    );
    expect(
      [
        for (final word in ['Blou', 'geel', 'Groen', 'red', 'spikkels']) colourOf(word),
      ],
      [
        'blue', 'yellow', 'green', 'red', null, //
      ],
    );
    expect(breedOf('nguni')!.name, 'Nguni');
    // How much of each is not said, so the farmer's own words stay.
    expect(breedOf('Bonsmara x Angus'), isNull);
    expect(breedOf('kruis')!.isNotSure, isTrue);
  });

  test('dates in every way that farmers write them, and never a wrong guess', () {
    expect(
      [
        for (final text in ['5/3/2024', '05-03-24', '5 Mrt 2024', '2024-03-05', '5 March 2024'])
          dayOf(text)?.text,
      ],
      [for (var i = 0; i < 5; i++) '2024-03-05'],
    );
    expect(
      [
        for (final text in ['31/02/2024', 'einde winter', '2024', '']) dayOf(text),
      ],
      [null, null, null, null],
    );
    // 13 can't be a month, so the whole column has the month first.
    expect(putsMonthFirst(['5/3/2024', '3/13/2024']), isTrue);
    expect(putsMonthFirst(['5/3/2024', '13/3/2024']), isFalse);
  });
}
