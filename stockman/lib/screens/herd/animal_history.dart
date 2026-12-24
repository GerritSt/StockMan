import '../../farm/breed.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/vaccinate.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';

/// One thing that happened to the animal: the day, what, and small lines below it.
typedef AnimalEvent = ({Day on, String title, List<String> lines});

/// Everything that happened to this animal, the oldest first. Work that was written down later stands on
/// the day it was done.
List<AnimalEvent> historyOf(Farm farm, String animal, Day today) {
  final events = <AnimalEvent>[];
  for (final record in farm.records) {
    // A correction is told together with what it corrects.
    final (title, lines) = record.corrects != null ? _nothing : _told(farm, record, animal);
    if (title.isEmpty) continue;
    final event = (on: record.on, title: title, lines: [...lines, ?_by(farm, record, today)]);
    final later = events.indexWhere((other) => other.on.isAfter(record.on));
    events.insert(later < 0 ? events.length : later, event);
  }
  return events;
}

const _nothing = ('', <String>[]);

/// What a record says about this animal. An empty title when it says nothing about it.
(String, List<String>) _told(Farm farm, Record record, String animal) {
  // Two phones may have added the same animal. Then it has the history of both.
  final own = {animal, ...farm.twins(animal)}, about = record.about.any(own.contains);

  final job = jobOf(record.kind);
  if (job != null) return about ? _workTold(farm, Result(farm, record), job) : _nothing;

  final skipped = [
    for (final MapEntry(key: job, value: animals) in (record.data['skipped'] as Data? ?? const {}).entries)
      if ((animals as List).any(own.contains)) jobTitle(job),
  ];
  if (skipped.isNotEmpty) {
    return ('${skipped.join(' and ')} skipped', [?record.reason, ?_ignored(farm, record)]);
  }

  String group(Object? id) => groupTitle(farm.now(id! as String, What.name) as String? ?? '');
  for (final Change(:of, :what, :to) in record.changes.where((change) => own.contains(change.of))) {
    final before = _before(farm, record, of, what);
    final first = before == null || before == '';
    switch (what) {
      case What.type:
        return ('Joined the herd', const []);
      case What.breed:
        return ('Breed added', [breedWords(Breed.fromData(to)!)]);
      case What.tag when to == '':
        return ('Tag $before went to another animal', const []);
      case What.tag:
        return (first ? 'First tag $to' : 'New tag $to', [if (!first) 'Was $before', ?record.reason]);
      case What.group when to == null:
        return ('Taken out of ${group(before)}', const []);
      case What.group:
        return ('Put in ${group(to)}', [if (!first) 'From ${group(before)}']);
      case What.sameAs:
        return ('Was added twice', const ['It is one animal, and its history is now one.']);
    }
  }
  // The whole group moved, and this animal was in it.
  for (final Change(:of, :what, :to) in record.changes) {
    if (what == What.camp && farm.then(record, animal, What.group) == of) {
      return ('Moved to ${farm.campName(to as String?)}', ['With ${group(of)}']);
    }
  }
  const quiet = {'session-animal-added', 'question-answered'};
  return about && !quiet.contains(record.kind) ? ('Update the app to see this', const []) : _nothing;
}

/// A result with every older value and the reason why it changed, so nothing is hidden.
(String, List<String>) _workTold(Farm farm, Result result, Job job) {
  final all = [...result.earlier, result.latest];
  String value(Record record) => [
    ?resultWords(job, job.read(record.v, record.data)),
    if (job is Vaccinate) _bottleWords(job.read(record.v, record.data)),
  ].join(', ');
  final title = switch (job.id) {
    'weigh' => result.takenBack ? 'Weight taken back' : 'Weighed',
    'vaccinate' => result.takenBack ? 'Not vaccinated after all' : 'Vaccinated',
    _ => jobTitle(job.id),
  };
  return (
    title,
    [
      if (!result.takenBack) value(result.latest),
      for (var i = all.length - 1; i > 0; i--)
        '${all[i - 1].data.isEmpty ? 'Was taken back' : 'Was ${value(all[i - 1])}'}: ${all[i].reason}',
      ?_ignored(farm, result.latest),
    ],
  );
}

String _bottleWords(Data data) {
  final bottle = Vaccinate.bottleOf(data), given = data[Vaccinate.given] as int?;
  final ml = given == null ? '' : '${given % 1000 == 0 ? given ~/ 1000 : given / 1000} ml ';
  return '$ml${bottle.name}, batch ${bottle.batch}';
}

String? _ignored(Farm farm, Record record) =>
    farm.wasDiscarded(record) ? 'Does not count, the session was discarded' : null;

/// What this thing had just before the record.
Object? _before(Farm farm, Record record, String of, String what) {
  Object? before;
  for (final standing in farm.changes(of, what)) {
    if (standing.record == record) return before;
    before = standing.to;
  }
  return before;
}

/// Who did it. The work of today has the time too, because then it helps to find a mistake.
String? _by(Farm farm, Record record, Day today) {
  final name = farm.personName(record.person);
  if (record.on != today) return farm.people.length > 1 ? name : null;
  final at = record.at.toLocal();
  return '$name, ${'${at.hour}'.padLeft(2, '0')}:${'${at.minute}'.padLeft(2, '0')}';
}
