import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/breed.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/details.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/deworm.dart';
import 'package:stockman/farm/jobs/dose.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/list/list_animal.dart';
import 'package:stockman/farm/list/list_check.dart';
import 'package:stockman/farm/list/list_table.dart';
import 'package:stockman/farm/list/load_list.dart';
import 'package:stockman/farm/list/loads.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/treatment.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/farm/weaning.dart';
import 'package:stockman/farm/whole_group.dart';
import 'package:stockman/input/read_list.dart';
import 'package:stockman/output/farm_file.dart';
import 'package:stockman/screens/people/records/farm_sheets.dart';
import 'package:stockman/storage/farm_files.dart';
import 'package:stockman/words/words.dart';

import '../../../farm/list/lists.dart';
import '../../../output/known_answers.dart' show keepExample;
import '../../../stand_ins.dart';

/// The rows of a sheet as maps, with the headings as keys.
List<Map<String, Object>> rowsOfSheet(FileSheet sheet) => [
  for (final row in sheet.rows) {for (final (at, column) in sheet.columns.indexed) column.heading: row[at]},
];

void main() {
  tearDown(() => language = Language.english);

  const weigh = Weigh(), vaccinate = Vaccinate();
  const label = Label(job: 'vaccinate', dose: 2000, youngest: 3, noSlaughter: 21);

  Map<String, List<Map<String, Object>>> sheetsOf(Farm farm) => {
    for (final sheet in farmSheets(farm)) sheet.name: rowsOfSheet(sheet),
  };

  /// A book with everything that can go wrong with a weight and a dose.
  Future<(FarmBook, String Function(String tag))> busyFarm() async {
    final book = await smallFarm(MemoryStore());
    String id(String tag) => book.farm.cattle.firstWhere((one) => one.tag == tag).id;
    final one = book.farm.animal(id('0017'))!.group!;
    final bottle = Bottle(
      product: await book.saveProduct(name: 'Sample Vaccine', label: label),
      name: 'Sample Vaccine',
      batch: '007',
      expires: '2027-06',
      label: label,
    );
    final session = await book.startSession(
      groups: [one],
      jobs: const [weigh, vaccinate],
      bottles: {vaccinate.id: bottle},
    );
    await book.record(session, id('0017'), weigh, {Weigh.grams: 315000});
    await book.correct(session, id('0017'), weigh, {Weigh.grams: 351000}, reason: 'Typed wrong');
    await book.record(session, id('17'), weigh, {Weigh.grams: 312500});
    await book.record(session, id('0017'), vaccinate, Dose.dataOf(bottle, given: 2500));
    await book.record(session, id('17'), vaccinate, Dose.dataOf(bottle));
    await book.takeBack(session, id('17'), vaccinate, reason: 'Wrong animal');
    await book.finishSession(session, reason: 'Animal absent');
    return (book, id);
  }

  test('a weight and a dose stand there as they count, and what was put right is told', () async {
    final (book, id) = await busyFarm();
    final again = await book
        .startSession(groups: const [], withoutGroup: false, jobs: const [weigh])
        .then((_) => '', onError: (_) => 'no cattle');
    expect(again, 'no cattle');
    final sheets = sheetsOf(book.farm);

    expect(sheets['Weights'], [
      {'Tag': '17', 'Day': '2027-01-04', 'kg': 312.5, 'Since last, kg': '', 'By': 'Anna'},
      {'Tag': '0017', 'Day': '2027-01-04', 'kg': 351, 'Since last, kg': '', 'By': 'Anna'},
    ]);
    expect(sheets['Medicine'], [
      {
        'Tag': '0017',
        'Day': '2027-01-04',
        'For': 'Vaccinate',
        'Medicine': 'Sample Vaccine',
        'Batch': '007',
        'Expires': '2027-06',
        'Dose, ml': 2.5,
        'Dose on the label': '2 ml each',
        'No slaughter up to and including': '2027-01-25',
        'By': 'Anna',
      },
    ]);
    final more = {
      for (final row in sheets['Everything else']!)
        if (row['Tag'] != '') '${row['Tag']} ${row['What']}': row['More'],
    };
    expect(more['0017 Weighed'], '351 kg. Was 315 kg: Typed wrong');
    expect(more['17 Not vaccinated after all'], contains('Wrong animal'));
    expect(more['18 Weigh and Vaccinate skipped'], 'Animal absent');
    expect(more.keys, isNot(contains('0017 Vaccinated')));
  });

  test('sold and dead cattle are in it and say so, with how much came on', () async {
    final (book, id) = await busyFarm();
    final cow = id('0017'), dead = id('18');
    final group = book.farm.animal(cow)!.group!;
    final session = await book.startSession(groups: [group], jobs: const [weigh]);
    await book.record(session, cow, weigh, {Weigh.grams: 360500});
    await book.finishSession(session, reason: 'Animal absent');
    await book.sellCattle([cow, id('17')], to: 'auction', buyer: 'Sample Buyer', cents: 4500000);
    await book.recordDeath(dead, cause: 'illness', on: Day('2027-01-03'));
    final sheets = sheetsOf(book.farm);

    final cattle = {for (final row in sheets['Cattle']!) row['Tag']: row};
    expect(cattle.keys, ['17', '0017', '18', '204']);
    expect((cattle['0017']!['Status'], cattle['0017']!['Status since']), ('Sold', '2027-01-04'));
    expect((cattle['18']!['Status'], cattle['18']!['Status since']), ('Died', '2027-01-03'));
    expect((cattle['204']!['Status'], cattle['204']!['Status since']), ('In the herd', ''));
    expect(
      (cattle['0017']!['Weight, kg'], cattle['0017']!['No slaughter up to and including']),
      (360.5, '2027-01-25'),
    );
    expect((cattle['0017']!['Group'], cattle['0017']!['Camp']), ('Group 1', 'Hill'));
    expect(
      [
        for (final row in sheets['Weights']!)
          if (row['Tag'] == '0017') (row['kg'], row['Since last, kg']),
      ],
      [(360.5, 9.5), (351, '')],
    );
    final sold = sheets['Everything else']!.where((row) => row['What'] == 'Sold');
    expect(
      {for (final row in sold) row['More']},
      {
        'To Sample Buyer, R 45 000 for 2 cattle. Before the slaughter date',
        'To Sample Buyer, R 45 000 for 2 cattle',
      },
    );
    expect(farmSheets(book.farm).first.says, '4 cattle, 3 of them sold or died');
  });

  test('a group is one line, a day is always written out, and what was undone says so', () async {
    final (book, id) = await busyFarm();
    final group = book.farm.animal(id('0017'))!.group!;
    await book.moveGroup(group, camp: await book.addCamp('House'), stay: [id('18')], stayInNew: 'Lame');
    await book.dip([group], medicine: 'Sample Dip', noSlaughter: 7, notDipped: [id('17')]);
    await book.countGroup(group, 1);
    await book.treat(id('204'), problem: 'Lame', medicine: 'Sample LA', given: 9000, checkAfter: 3);
    await book.undo(await book.treat(id('204'), problem: 'Eye'));
    final sheets = sheetsOf(book.farm);
    final told = [for (final row in sheets['Everything else']!) (row['Tag'], row['What'], row['More'])];
    expect(told.take(6), [
      ('204', 'Treated, eye', 'Undone. No medicine'),
      ('204', 'Treated, lame', '9 ml Sample LA. Check again 7 Jan 2027'),
      ('', 'Group 1 counted', '1 counted, 1 short'),
      (
        '',
        'Group 1 dipped',
        '1 animal, Sample Dip. No slaughter up to and including 11 Jan 2027. 1 animal not dipped',
      ),
      ('', 'Group 1 moved to House', 'From Hill'),
      ('18', 'Put in Lame', 'From Group 1'),
    ]);
    expect(
      [
        for (final row in sheets['Medicine']!)
          (row['Tag'], row['For'], row['Medicine'], row['No slaughter up to and including']),
      ],
      [
        ('0017', 'Dip', 'Sample Dip', '2027-01-11'),
        ('0017', 'Vaccinate', 'Sample Vaccine', '2027-01-25'),
        ('204', 'Lame', 'Sample LA', ''),
      ],
    );
  });

  test('a calf that was born and weaned, and its mother', () async {
    final (book, id) = await busyFarm();
    final mother = id('0017'), group = book.farm.animal(mother)!.group!;
    await book.recordBirth(mother, [const NewCalf(sex: NewCalf.female, tag: '031', grams: 35000)]);
    await book.wean([WeanedCalf(id('031'), grams: 214000)], from: group, to: group);
    final sheets = sheetsOf(book.farm);
    expect(sheets['Weights']!.where((row) => row['Tag'] == '031').single['kg'], 214);
    expect(
      [for (final row in sheets['Everything else']!.take(3)) (row['Tag'], row['What'], row['More'])],
      [
        ('031', 'Weaned', '214 kg. Now a heifer. In Group 1'),
        ('0017', 'Gave birth', 'Heifer calf, 031, 35 kg'),
        ('031', 'Born', 'Mother 0017. 35 kg'),
      ],
    );
    final calf = sheets['Cattle']!.firstWhere((row) => row['Tag'] == '031');
    expect((calf['Kind'], calf['Mother'], calf['Born']), ('Heifer', '0017', '2027-01-04'));
  });

  /// Farms of older versions, with every kind of record that they could write.
  for (final version in ['v1', 'v2', 'v3']) {
    test('the farm of $version: everything is told, and every number is that of the app', () async {
      final phone = Directory.systemTemp.createTempSync('stockman');
      addTearDown(() => phone.deleteSync(recursive: true));
      File('test/old_farms/$version.jsonl').copySync('${phone.path}/records.jsonl');
      final farm = Farm((await FarmFile(phone).read()).own);
      final sheets = sheetsOf(farm);
      for (final row in sheets['Everything else']!) {
        expect('${row['What']} ${row['More']}', isNot(contains('Update the app')));
        expect(
          '${row['What']} ${row['More']}',
          isNot(matches(RegExp('today|yesterday|tomorrow', caseSensitive: false))),
        );
        expect(row['By'], isNotEmpty);
      }
      final all = [...farm.cattle, ...farm.gone];
      expect(sheets['Cattle'], hasLength(all.length));
      final weights = sheets['Weights']!;
      expect(weights, hasLength(all.fold<int>(0, (sum, one) => sum + farm.results(one.id, weigh).length)));
      for (final animal in all.where((one) => one.tag.isNotEmpty)) {
        final row = sheets['Cattle']!.firstWhere((row) => row['Tag'] == animal.tag);
        final last = farm.lastWeight(animal.id);
        expect(row['Weight, kg'], last == null ? '' : (last.data[Weigh.grams]! as int) / 1000);
        final until = [
          for (final dose in sheets['Medicine']!)
            if (dose['Tag'] == animal.tag) dose['No slaughter up to and including']! as String,
        ]..sort();
        expect(until.lastOrNull ?? '', animal.noSlaughterUntil?.text ?? '', reason: animal.tag);
        for (final job in const [Vaccinate(), Deworm()]) {
          expect(
            sheets['Medicine']!.where((row) => row['Tag'] == animal.tag && row['Batch'] != '').length,
            greaterThanOrEqualTo(farm.results(animal.id, job).length),
          );
        }
      }
    });
  }

  for (final spoken in Language.values) {
    test(
      'the cattle sheet can be loaded into an empty farm, which then has the same herd, in ${spoken.title}',
      () async {
        language = spoken;
        final (book, id) = await busyFarm();
        final mother = id('0017');
        await book.addBreed(mother, Breed.eighths({'Bonsmara': 5, 'Angus': 3}));
        await book.addBreed(id('17'), Breed.notSure);
        await book.addBreed(id('18'), Breed.eighths({'Nguni': 4, null: 4}));
        await book.fixDetail(id('204'), Detail.born, '2021');
        await book.recordBirth(mother, [
          const NewCalf(sex: NewCalf.female, tag: '031'),
          const NewCalf(sex: NewCalf.male, tag: '032'),
        ], father: id('204'));
        await book.changeTag(id('18'), tag: '180', colour: 'white', reason: 'Lost');
        final file = farmExcel(farmSheets(book.farm));
        keepExample(spoken == Language.english ? 'all-records.xlsx' : 'all-records-afrikaans.xlsx', file);

        final empty = await openBook(MemoryStore(), device: 'phone-b');
        await empty.startFarm(name: 'Empty farm', personName: 'Ben');
        final list = readList('all-records.xlsx', file);
        final table = ListTable([list.sheets.first]), plan = planOf(table);
        final rows = readAnimals(table, plan, today: empty.today);
        expect(ListCheck(empty.farm, rows).questions, isEmpty);
        await empty.loadList(rows, file: list.name, plan: plan);

        List<Object?> herd(Farm farm) => [
          for (final animal in farm.cattle)
            [
              animal.tag,
              animal.colour,
              animal.kind,
              '${animal.breed?.toData()}',
              farm.detail(animal.id, Detail.born),
              farm.animal(animal.mother ?? '')?.tag,
              farm.group(animal.group ?? '')?.name,
            ],
        ];
        expect(herd(empty.farm), herd(book.farm));
        final again = empty.farm.cattle.firstWhere((one) => one.tag == '180');
        expect(empty.farm.detailsOf(again.id)[Kept.oldTag], '18');
        // And from there it comes out the same.
        final [tag, breed, oldTag] = [
          for (final one in ['Tag', 'Breed', 'Old tag number']) tr(one),
        ];
        final own = [
          for (final row in sheetsOf(empty.farm)[tr('Cattle')]!) (row[tag], row[breed], row[oldTag]),
        ];
        expect(own, [
          for (final row in sheetsOf(book.farm)[tr('Cattle')]!) (row[tag], row[breed], row[oldTag]),
        ]);
      },
    );
  }

  test('the columns of the farmer are in it', () async {
    final book = await openBook(MemoryStore());
    await book.startFarm(name: 'Sample farm', personName: 'Anna');
    final table = tableOf('Tag|Kind|Horns|Note\n0017|Cow|Yes|Kicks\n17|Bull||');
    final plan = planOf(table);
    final rows = [
      for (final row in readAnimals(table, plan, today: listDay))
        ListAnimal(
          sheet: row.sheet,
          row: row.row,
          tag: row.tag,
          kind: row.kind,
          details: {...row.details, if (row.tag == '0017') 'Horns': 'Yes'},
        ),
    ];
    await book.loadList(rows, file: 'koeie.xlsx', plan: plan);
    final cattle = sheetsOf(book.farm)['Cattle']!;
    expect(
      [for (final row in cattle) (row['Tag'], row['Horns'], row['Note'])],
      [('17', '', ''), ('0017', 'Yes', 'Kicks')],
    );
  });
}
