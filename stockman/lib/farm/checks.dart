import 'cattle.dart';
import 'farm.dart';
import 'jobs/job.dart';
import 'jobs/all_jobs.dart';
import 'jobs/dose.dart';
import 'jobs/weigh.dart';
import 'medicine.dart';
import 'record.dart';
import 'sessions.dart';

/// Something the farmer should look at before saving. It never stops the work.
class Check {
  const Check(this.about, {this.facts = const {}, this.typeAgain = false});

  final Looks about;

  /// What the sentence needs. Each check below says which facts it gives.
  final Data facts;

  /// The value must be typed a second time.
  final bool typeAgain;
}

/// What can look wrong.
enum Looks { unusualWeight, doseForAnimal, unusualDose, tooYoung, givenBefore, bottleExpired, similarTag }

/// How far a weight may be from what is expected, by the days since the last weighing.
///
/// Gerrit agreed to the first number of each row on 24 December 2026. The second is for the first animals
/// of a session. See docs/research/weight-estimates.md, A simple rule for the first version.
const _weightLimits = [
  (days: 30, withTen: 0.12, withFewer: 0.17),
  (days: 60, withTen: 0.17, withFewer: 0.27),
  (days: 120, withTen: 0.26, withFewer: 0.49),
  (days: null, withTen: 0.49, withFewer: 0.49),
];

/// A first weight above this must be typed twice, in grams. There is nothing to compare it with yet, and an
/// extra digit would spoil the check on the next weight too. This number is a suggestion that was not
/// checked on real herds.
const _heaviestFirst = 1500000;

/// How many animals before this one show how the group did since last time.
const _animalsBefore = 10;

/// A dose that differs more than this part from the label must be typed twice.
const _doseLimit = 0.25;

/// The same product within this many days is worth a look.
const _givenBeforeDays = 14;

/// Looks at a result before it is saved.
List<Check> checkResult(
  Farm farm, {
  required String session,
  required String animal,
  required Job job,
  required Data data,
}) {
  final now = farm.session(session), cow = farm.animal(animal);
  if (now == null || cow == null) return const [];
  return switch (job) {
    Weigh() => [?_unusualWeight(farm, now, animal, data[Weigh.grams] as int)],
    Dose() => _dose(farm, now, cow, Dose.bottleOf(data)),
    _ => const [],
  };
}

/// Looks at a treatment before it is saved. [given] is in thousandths of a ml, and null while nothing is
/// typed yet.
List<Check> checkTreatment(
  Farm farm, {
  required String animal,
  required Product product,
  int? given,
  required Day today,
}) {
  final cow = farm.animal(animal);
  if (cow == null) return const [];
  final forAnimal = _doseForAnimal(farm, today, cow, product.label);
  final expected = product.label.perKg == null ? product.label.dose : forAnimal?.facts['dose'] as int?;
  return [
    ?_tooYoung(today, cow, product.label),
    ?_givenBefore(farm, cow, product.id, product.name, today),
    ?forAnimal,
    if (given != null && expected != null && (given - expected).abs() > expected * _doseLimit)
      Check(Looks.unusualDose, facts: {'more': given > expected}, typeAgain: true),
  ];
}

/// Looks at a tag before the animal is added, or at the tag of an animal in the herd. Tags look alike when
/// only zeros in front or small letters differ, such as 17 and 0017.
///
/// Gives `tags`, the other ones.
List<Check> checkTag(Farm farm, String tag) {
  final typed = tag.trim();
  final alike = [
    for (final animal in farm.cattle)
      if (animal.tag != typed && _plain(animal.tag) == _plain(typed)) animal.tag,
  ];
  return [
    if (_plain(typed).isNotEmpty && alike.isNotEmpty) Check(Looks.similarTag, facts: {'tags': alike}),
  ];
}

String _plain(String tag) => tag.toUpperCase().replaceFirst(RegExp('^0+'), '');

/// Gives `last`, the last weight in grams, `on`, its day, and `today`. For a first weight it gives no facts.
///
/// What is expected is the last weight, moved by what the ten animals before this one gained or lost. The
/// middle one of those ten counts, so that one wrong weight can't pull it.
Check? _unusualWeight(Farm farm, Session session, String animal, int grams) {
  final last = _weightBefore(farm, session, animal);
  if (last == null) return _firstWeight(grams);
  final row = _row(last, session.day);
  final changes = <double>[];
  for (final other in _weighedBefore(farm, session, animal)) {
    final before = _weightBefore(farm, session, other);
    if (before == null || _row(before, session.day) != row) continue;
    changes.add(_grams(session.result(other, const Weigh())!) / _grams(before));
    if (changes.length == _animalsBefore) break;
  }
  return _farFrom(last, grams, changes, session.day);
}

/// The same for a weight outside a session, when a calf is weaned. [others] are the other calves that were
/// weighed so far, with their grams, the last one first.
Check? checkWeight(
  Farm farm, {
  required String animal,
  required int grams,
  required Map<String, int> others,
  required Day day,
}) {
  final last = farm.lastWeight(animal);
  if (last == null) return _firstWeight(grams);
  final row = _row(last, day), changes = <double>[];
  for (final MapEntry(key: other, value: weighed) in others.entries) {
    final before = farm.lastWeight(other);
    if (other == animal || before == null || _row(before, day) != row) continue;
    changes.add(weighed / _grams(before));
    if (changes.length == _animalsBefore) break;
  }
  return _farFrom(last, grams, changes, day);
}

Check? _firstWeight(int grams) =>
    grams > _heaviestFirst ? const Check(Looks.unusualWeight, typeAgain: true) : null;

/// Whether this is far from the [last] weight, moved by the [changes] of the animals before it.
Check? _farFrom(Result last, int grams, List<double> changes, Day day) {
  final row = _row(last, day), enough = changes.length == _animalsBefore;
  final expected = _grams(last) * (enough ? _middle(changes) : 1);
  final limit = expected * (enough ? row.withTen : row.withFewer);
  if ((grams - expected).abs() <= limit) return null;
  return Check(
    Looks.unusualWeight,
    facts: {'last': _grams(last), 'on': last.latest.on.text, 'today': day.text},
    typeAgain: true,
  );
}

/// The weight of the latest day from another session. The weight that is being corrected says nothing about itself.
Result? _weightBefore(Farm farm, Session session, String animal) =>
    farm.results(animal, const Weigh()).where((result) => result.latest.session != session.id).lastOrNull;

/// The animals weighed in this session before this one, the nearest first.
Iterable<String> _weighedBefore(Farm farm, Session session, String animal) {
  final order = <String>[];
  for (final record in farm.history(session.id)) {
    if (record.kind != const Weigh().id || record.corrects != null) continue;
    final weighed = record.about.single;
    if (weighed == animal) break;
    if (session.result(weighed, const Weigh()) != null && !order.contains(weighed)) order.add(weighed);
  }
  return order.reversed;
}

({int? days, double withTen, double withFewer}) _row(Result last, Day day) {
  final days = last.latest.on.daysUntil(day);
  return _weightLimits.firstWhere((row) => row.days == null || days <= row.days!);
}

int _grams(Result result) => result.data[Weigh.grams] as int;

double _middle(List<double> values) {
  final sorted = [...values]..sort();
  return (sorted[sorted.length ~/ 2] + sorted[(sorted.length - 1) ~/ 2]) / 2;
}

List<Check> _dose(Farm farm, Session session, Animal animal, Bottle bottle) => [
  if (bottle.expired(session.day)) Check(Looks.bottleExpired, facts: {'expires': bottle.expires}),
  ?_tooYoung(session.day, animal, bottle.label),
  ?_givenBefore(farm, animal, bottle.product, bottle.name, session.day, except: session.id),
  ?_doseForAnimal(farm, session.day, animal, bottle.label),
];

/// Gives `youngest`, the months on the label, and `months`, its age, which is null when it is not known.
///
/// A grown animal without a birth date gives no check. Otherwise nearly every dose would have one, and
/// nobody would read them any more.
Check? _tooYoung(Day today, Animal animal, Label label) {
  final youngest = label.youngest, born = animal.born;
  if (youngest == null || born == null && animal.kind != 'calf') return null;
  final months = born == null ? null : wholeMonths(born, today);
  if (months != null && months >= youngest) return null;
  return Check(Looks.tooYoung, facts: {'youngest': youngest, 'months': months});
}

/// Whole months, as people count an age.
int wholeMonths(Day from, Day to) {
  final [y1, m1, d1] = [for (final part in from.text.split('-')) int.parse(part)];
  final [y2, m2, d2] = [for (final part in to.text.split('-')) int.parse(part)];
  return (y2 - y1) * 12 + m2 - m1 - (d2 < d1 ? 1 : 0);
}

/// Gives `product`, its name, `on`, the last day it was given, and `today`.
Check? _givenBefore(Farm farm, Animal animal, String product, String name, Day today, {String? except}) {
  Day? last;
  for (final record in farm.history(animal.id)) {
    if (record.corrects != null || farm.wasTakenBack(record) || farm.wasDiscarded(record)) continue;
    if (except != null && record.session == except) continue;
    if (_productIn(farm.latest(record)) == product) last = record.on;
  }
  if (last == null || last.daysUntil(today) > _givenBeforeDays) return null;
  return Check(Looks.givenBefore, facts: {'product': name, 'on': last.text, 'today': today.text});
}

/// The product of a dose, a treatment or a dip. Null for any other record.
String? _productIn(Record record) => switch (jobOf(record.kind)) {
  final Dose job => Dose.bottleOf(job.read(record.v, record.data)).product,
  _ => record.data[usedProduct] as String?,
};

/// For a label that says so many ml for every so many kg. Gives `dose` in thousandths of a ml, `grams`, the
/// weight it was worked out with, `on`, the day of that weight, and `today`. Without a weight it gives no
/// facts, and then nobody can work it out.
Check? _doseForAnimal(Farm farm, Day today, Animal animal, Label label) {
  final dose = label.dose, perKg = label.perKg;
  if (dose == null || perKg == null) return null;
  final last = farm.lastWeight(animal.id);
  if (last == null) return const Check(Looks.doseForAnimal);
  return Check(
    Looks.doseForAnimal,
    facts: {
      'dose': _measurable(_grams(last) * dose / (perKg * 1000)),
      'grams': _grams(last),
      'on': last.latest.on.text,
      'today': today.text,
    },
  );
}

/// To half a ml, or to a tenth below 5 ml, because that is what a syringe shows.
int _measurable(double dose) {
  final step = dose < 5000 ? 100 : 500;
  return (dose / step).round() * step;
}
