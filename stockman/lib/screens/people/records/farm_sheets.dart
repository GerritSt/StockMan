import '../../../farm/cattle.dart';
import '../../../farm/details.dart';
import '../../../farm/farm.dart';
import '../../../farm/groups.dart';
import '../../../farm/jobs/brand.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/old_weights.dart';
import '../../../farm/list/loads.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/records_out.dart';
import '../../../farm/sessions.dart';
import '../../../output/farm_file.dart';
import '../../words/count_words.dart';
import '../../words/detail_words.dart';
import '../../words/group_words.dart';
import '../../words/job_words.dart';
import 'everything_else.dart';

/// Everything on the farm as four sheets: the cattle, the weights, the medicine and everything else.
///
/// The headings of the cattle are words that StockMan reads in a list, so that this sheet can be loaded into
/// an empty farm again.
List<FileSheet> farmSheets(Farm farm) => [
  _cattle(farm),
  _weights(farm),
  _medicine(farm),
  everythingElse(farm),
];

FileSheet _cattle(Farm farm) {
  final all = farm.everyAnimal, own = <String>{};
  for (final animal in all) {
    own.addAll(farm.detailsOf(animal.id).keys);
  }
  own.removeAll(const {Kept.born, Kept.breed, Kept.kind, Kept.colour, Kept.mother, Kept.oldTag});
  // Two columns with one name can't be told apart.
  final fixed = {for (final column in _ofAnimal) column.heading.toLowerCase()};
  final names = {for (final name in own) name: fixed.contains(name.toLowerCase()) ? '$name (own)' : name};
  final gone = all.where((animal) => animal.left != null).length;
  return FileSheet(
    name: 'Cattle',
    says: '${cattleWords(all.length)}${gone == 0 ? '' : ', $gone of them sold or died'}',
    columns: [..._ofAnimal, for (final name in own) FileColumn('own $name', names[name])],
    rows: [
      for (final animal in all)
        [..._animal(farm, animal), for (final name in own) farm.detailsOf(animal.id)[name] ?? ''],
    ],
  );
}

const _ofAnimal = [
  FileColumn('Tag'),
  FileColumn('Tag colour'),
  FileColumn('Kind'),
  FileColumn('Breed'),
  FileColumn('Born'),
  FileColumn('Mother'),
  FileColumn('Father'),
  FileColumn('Group'),
  FileColumn('Camp'),
  FileColumn('Status'),
  FileColumn('Status since'),
  FileColumn('Weight, kg'),
  FileColumn('Weighed on'),
  FileColumn('No slaughter up to and including'),
  FileColumn('Brand'),
  FileColumn('Old tag number'),
];

List<Object> _animal(Farm farm, Animal animal) {
  final id = animal.id, listed = farm.detailsOf(id);
  // What the app could not read in a list stays in the words of that list.
  String detail(Detail one, String kept) =>
      detailWords(farm, one, farm.detail(id, one)) ?? listed[kept] ?? '';
  String parent(Detail one) =>
      farm.animal(farm.detail(id, one) as String? ?? '')?.tag ??
      (one == Detail.mother ? listed[Kept.mother] ?? '' : '');
  final group = animal.group == null ? null : farm.now(animal.group!, What.name);
  final camp = animal.group == null ? null : farm.now(animal.group!, What.camp) as String?;
  final weight = farm.weightsOut(id).firstOrNull;
  final brand = farm.results(id, const Brand()).lastOrNull;
  final (status, since) = _status(farm, animal);
  return [
    animal.tag,
    detail(Detail.colour, Kept.colour),
    detail(Detail.kind, Kept.kind),
    detail(Detail.breed, Kept.breed),
    farm.detail(id, Detail.born) ?? '',
    parent(Detail.mother),
    parent(Detail.father),
    group == null ? '' : groupTitle(group as String),
    farm.campName(camp),
    status,
    since?.text ?? '',
    weight == null ? '' : weight.grams / 1000,
    weight?.record.on.text ?? '',
    animal.noSlaughterUntil?.text ?? '',
    brand == null ? '' : Mark.fromData(brand.data).text,
    {?listed[Kept.oldTag], ...farm.oldTags(id)}.join(', '),
  ];
}

(String, Day?) _status(Farm farm, Animal animal) => switch (animal.left) {
  null => animal.isMissing ? ('Missing', animal.missingSince) : ('In the herd', null),
  final left => (left == 'sold' ? 'Sold' : 'Died', farm.changes(animal.id, What.left).last.record.on),
};

FileSheet _weights(Farm farm) {
  final rows = [
    for (final animal in farm.everyAnimal)
      for (final weight in farm.weightsOut(animal.id))
        <Object>[
          animal.tag,
          weight.record.on.text,
          weight.grams / 1000,
          weight.gained == null ? '' : weight.gained! / 1000,
          // Nobody knows who weighed it then.
          weight.record.kind == oldWeights ? 'From your list' : farm.personName(weight.record.person),
        ],
  ];
  return FileSheet(
    name: 'Weights',
    says: rows.length == 1 ? '1 weight' : '${rows.length} weights',
    columns: const [
      FileColumn('Tag'),
      FileColumn('Day'),
      FileColumn('kg'),
      FileColumn('Since last', 'Since last, kg'),
      FileColumn('By'),
    ],
    rows: rows,
  );
}

FileSheet _medicine(Farm farm) {
  final rows = [
    for (final animal in farm.everyAnimal)
      for (final dose in farm.dosesOut(animal.id))
        <Object>[
          animal.tag,
          dose.record.on.text,
          switch (dose.record.data['problem']) {
            final String problem => problem,
            _ => dose.record.kind == 'vet-visited' ? 'Vet\'s visit' : jobTitle(dose.use),
          },
          dose.name,
          dose.bottle?.batch ?? '',
          dose.bottle?.expires ?? '',
          dose.given == null ? '' : dose.given! / 1000,
          dose.bottle == null ? '' : doseWords(dose.bottle!.label),
          dose.until?.text ?? '',
          farm.personName(dose.record.person),
        ],
  ];
  return FileSheet(
    name: 'Medicine',
    says: rows.length == 1 ? '1 dose or treatment' : '${rows.length} doses and treatments',
    columns: const [
      FileColumn('Tag'),
      FileColumn('Day'),
      FileColumn('For'),
      FileColumn('Medicine'),
      FileColumn('Batch'),
      FileColumn('Expires'),
      FileColumn('Dose', 'Dose, ml'),
      FileColumn('Label', 'Dose on the label'),
      FileColumn('No slaughter up to and including'),
      FileColumn('By'),
    ],
    rows: rows,
  );
}
