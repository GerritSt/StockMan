import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/dose.dart';
import '../../farm/list/loads.dart';
import '../../farm/list/old_weights.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../farm/undo.dart';
import '../../words/words.dart';
import '../words/animal_words.dart';
import '../words/event_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import '../words/question_words.dart';
import '../words/who_words.dart';

/// One thing that happened to the animal: the day, what, and small lines below it, and the record that says so.
/// [undone] says how it was taken back. Of a visit of the vet it also has the ID, to open the report.
typedef AnimalEvent = ({
  Day on,
  String title,
  List<String> lines,
  Record record,
  String? undone,
  String? visit,
});

/// Everything that happened to this animal, the oldest first. Work that was written down later stands on
/// the day it was done.
List<AnimalEvent> historyOf(Farm farm, String animal, Day today) {
  final events = <AnimalEvent>[];
  for (final record in farm.records) {
    final told = toldOf(farm, record, animal, today);
    if (told == null) continue;
    final (title, lines) = told;
    final undone = undoneWords(farm, record, animal: animal);
    final event = (
      on: record.on,
      title: title,
      lines: [
        ...lines,
        if (record.kind != oldWeights) ?whoWords(farm, whoWrote(farm, record), today: today),
      ],
      record: record,
      undone: undone,
      visit: record.kind == 'vet-visited' && undone == null ? record.id : null,
    );
    final later = events.indexWhere((other) => other.on.isAfter(record.on));
    events.insert(later < 0 ? events.length : later, event);
  }
  return events;
}

/// What a record says about this animal, as a title and small lines. Null when it says nothing about it, and
/// for a correction, because that is told together with what it corrects.
(String, List<String>)? toldOf(Farm farm, Record record, String animal, Day today) {
  if (record.corrects != null) return null;
  final told = _told(farm, record, animal, today);
  return told.$1.isEmpty ? null : told;
}

/// Whoever saw to the animal wrote it down first, also when someone else moved it here.
Record whoWrote(Farm farm, Record record) => farm.movedFrom(record)?.first ?? record;

/// Undone, Taken back by Anna, wrong animal, or Moved to 17, wrong animal. Null when it counts, and for a job
/// at the crush, which says so itself.
///
/// Old weights stand in one record for many cattle, so one of them can be wrong for this [animal] alone.
String? undoneWords(Farm farm, Record record, {String? animal}) {
  if (jobOf(record.kind) != null) return null;
  final wrong = animal == null ? null : farm.oldWeightFoundWrong(record, animal);
  if (!farm.wasTakenBack(record) && wrong == null) return null;
  final back = wrong ?? farm.latest(record),
      reason = back.reason == null ? null : said(back.reason!).toLowerCase();
  if (reason == null) return tr('Undone');
  final moved = farm.movedTo(record),
      by = farm.people.length > 1 ? tr(' by {person}', {'person': farm.personName(back.person)}) : '';
  final tag = moved == null ? null : farm.animal(moved.about.first)?.tag;
  return '${tag == null ? tr('Taken back') : tr('Moved to {tag}', {'tag': tag})}$by, $reason';
}

const _nothing = ('', <String>[]);

/// What a record says about this animal. An empty title when it says nothing about it.
(String, List<String>) _told(Farm farm, Record record, String animal, Day today) {
  // Two phones may have added the same animal. Then it has the history of both.
  final own = {animal, ...farm.twins(animal)}, about = record.about.any(own.contains);

  final job = jobOf(record.kind);
  if (job != null) return about ? _workTold(farm, Result(farm, record), job) : _nothing;

  final told = about ? eventWords(farm, record, animal: animal, today: today) : null;
  if (told != null) return told;

  final skipped = [
    for (final MapEntry(key: job, value: animals) in (record.data['skipped'] as Data? ?? const {}).entries)
      if ((animals as List).any(own.contains)) jobTitle(job),
  ];
  if (skipped.isNotEmpty) {
    return (
      tr('{skipped} skipped', {'skipped': listWords(skipped)}),
      [?_reason(record), ?_ignored(farm, record)],
    );
  }

  if (record.answers case final question? when about || _moveOf(farm, record, animal) != null) {
    final (title, line) = answerHistory(farm, record);
    if (farm.answer(question) != record) return (title, [line]);
    // What became of a tag, or of an animal that was added twice, is told below.
    if (record.changes.first.what case What.camp || What.group) return (title, [line]);
  }

  String group(Object? id) => groupTitle(farm.now(id! as String, What.name) as String? ?? '');
  for (final Change(:of, :what, :to) in record.changes.where((change) => own.contains(change.of))) {
    final before = farm.before(record, of, what);
    final first = before == null || before == '';
    switch (what) {
      case What.type:
        final row = farm.rowOf(record, animal);
        return (
          tr('Joined the herd'),
          [
            if (row != null)
              tr('From {file}, {sheet}, row {row}', {'file': row.file, 'sheet': row.sheet, 'row': row.row}),
          ],
        );
      case What.breed:
        return (tr('Breed added'), [breedWords(Breed.fromData(to)!)]);
      case What.tag when to == '':
        return (tr('Tag {before} went to another animal', {'before': before}), const []);
      case What.tag:
        return (
          first ? tr('First tag {to}', {'to': to}) : tr('New tag {to}', {'to': to}),
          [
            if (!first) tr('Was {before}', {'before': before}),
            ?_reason(record),
          ],
        );
      case What.group when to == null:
        return (tr('Taken out of {group}', {'group': group(before)}), const []);
      case What.group:
        return (
          tr('Put in {group}', {'group': group(to)}),
          [
            if (!first) tr('From {group}', {'group': group(before)}),
          ],
        );
      case What.sameAs:
        return (tr('Was added twice'), [tr('It is one animal, and its history is now one.')]);
    }
  }
  if (_moveOf(farm, record, animal) case Change(:final of, :final to)) {
    return (
      tr('Moved to {camp}', {'camp': farm.campName(to as String?)}),
      [
        tr('With {group}', {'group': group(of)}),
      ],
    );
  }
  const quiet = {'session-animal-added', 'question-answered'};
  return about && !quiet.contains(record.kind) ? (tr('Update the app to see this'), const []) : _nothing;
}

/// The move of the whole group, when this animal was in it.
Change? _moveOf(Farm farm, Record record, String animal) => record.changes
    .where((one) => one.what == What.camp && one.of == farm.then(record, animal, What.group))
    .firstOrNull;

/// A result with every older value and the reason why it changed, so nothing is hidden.
(String, List<String>) _workTold(Farm farm, Result result, Job job) {
  final all = [...result.earlier, result.latest];
  String value(Record record) => [
    if (job is Brand) Mark.fromData(record.data).text else ?resultWords(job, job.read(record.v, record.data)),
    if (job is Dose) _bottleWords(job.read(record.v, record.data)),
  ].join(', ');
  final title = switch (job.id) {
    'weigh' => result.takenBack ? tr('Weight taken back') : tr('Weighed'),
    'vaccinate' => result.takenBack ? tr('Not vaccinated after all') : tr('Vaccinated'),
    'brand' ||
    'castrate' ||
    'dehorn' when result.takenBack => tr('Not {job} after all', {'job': onceWords(job, null)}),
    'brand' when result.data[Brand.tattoo] == true => tr('Tattooed'),
    'brand' => tr('Branded'),
    'castrate' || 'dehorn' => jobDone(job.id),
    'deworm' => result.takenBack ? tr('Not dewormed after all') : tr('Dewormed'),
    final id => result.takenBack ? tr('{job} taken back', {'job': jobResult(id)}) : jobResult(id),
  };
  return (
    title,
    [
      if (!result.takenBack && value(result.latest).isNotEmpty) value(result.latest),
      for (var i = all.length - 1; i > 0; i--)
        '${all[i - 1].data.isEmpty ? tr('Was taken back') : tr('Was {before}', {'before': value(all[i - 1]).isEmpty ? tr('done') : value(all[i - 1])})}: ${said(all[i].reason ?? '')}',
      ?_ignored(farm, result.latest),
    ],
  );
}

String _bottleWords(Data data) {
  final bottle = Dose.bottleOf(data), given = data[Dose.given] as int?;
  final ml = given == null ? '' : '${given % 1000 == 0 ? given ~/ 1000 : given / 1000} ml ';
  return tr('{ml}{name}, batch {batch}', {'ml': ml, 'name': bottle.name, 'batch': bottle.batch});
}

String? _ignored(Farm farm, Record record) =>
    farm.wasDiscarded(record) ? tr('Does not count, the session was discarded') : null;

String? _reason(Record record) => record.reason == null ? null : said(record.reason!);
