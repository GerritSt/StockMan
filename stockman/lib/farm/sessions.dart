import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'jobs/all_jobs.dart';
import 'jobs/job.dart';
import 'jobs/weigh.dart';
import 'medicine.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// Work on some groups on one day: which animals, which jobs, and what was done so far.
class Session {
  Session(Farm farm, this.id)
    : started = farm.changes(id, What.type).first.record,
      open = farm.now(id, What.open) == true,
      discarded = farm.now(id, What.left) != null,
      recorder = farm.now(id, What.recorder) as String? ?? '',
      groups = _list(farm, id, What.groups),
      animals = _list(farm, id, What.animals)..sort((a, b) => compareTags(_tag(farm, a), _tag(farm, b))),
      jobs = [for (final job in _list(farm, id, What.jobs)) ?jobOf(job)] {
    for (final record in farm.history(id)) {
      _bottles.addAll(bottlesIn(record));
      for (final MapEntry(key: job, value: animals) in _skippedIn(record).entries) {
        for (final animal in animals) {
          _skips[(animal, job)] = record;
        }
      }
      if (jobOf(record.kind) == null || record.corrects != null) continue;
      final key = (record.about.single, record.kind);
      _results[key] = Result(farm, record, before: _results[key]);
      _skips.remove(key);
    }
  }

  final String id;
  final Record started;
  final bool open;

  /// It was a mistake. Its results stay in the history and don't count.
  final bool discarded;

  /// The only person who records in this session now.
  final String recorder;

  /// The IDs of its groups, and of its animals in the order of their tags.
  final List<String> groups, animals;
  final List<Job> jobs;
  final _bottles = <String, Bottle>{};
  final _results = <(String animal, String job), Result>{};
  final _skips = <(String animal, String job), Record>{};

  Day get day => started.on;

  /// The bottle that is used now for a job.
  Bottle? bottle(Job job) => _bottles[job.id];

  /// Null while this job is still to do for this animal, or when it was skipped.
  Result? result(String animal, Job job) => switch (_results[(animal, job.id)]) {
    final result? when !result.takenBack => result,
    _ => null,
  };

  /// What was recorded last, also when it was taken back afterwards.
  Result? lastResult(String animal, Job job) => _results[(animal, job.id)];

  /// The record that skipped this job for this animal, with the reason. Null when it was done after all.
  Record? skip(String animal, Job job) => _skips[(animal, job.id)];

  bool toDo(String animal, Job job) => result(animal, job) == null && skip(animal, job) == null;

  /// How many animals still have this job to do.
  int left(Job job) => animals.where((animal) => toDo(animal, job)).length;

  /// Lists only grow: an animal can be added to an open session, never dropped.
  static List<String> _list(Farm farm, String id, String what) => [
    ...{for (final standing in farm.changes(id, what)) ...(standing.to as List).cast<String>()},
  ];

  static String _tag(Farm farm, String animal) => farm.now(animal, What.tag) as String? ?? '';
}

/// What was recorded for one animal and one job, with its corrections.
class Result {
  /// A dose that was taken back and then given has a result [before] this one.
  Result(Farm farm, Record record, {Result? before})
    : latest = farm.latest(record),
      earlier = [
        ...?before?.earlier,
        ?before?.latest,
        ...[record, ...farm.corrections(record)]..removeLast(),
      ];

  /// The record that counts now.
  final Record latest;

  /// What it said before, the first one first.
  final List<Record> earlier;

  bool get takenBack => latest.corrects != null && latest.data.isEmpty;

  Job get job => jobOf(latest.kind)!;
  Data get data => job.read(latest.v, latest.data);
}

/// Which animals were skipped for which job, in one record.
Map<String, List<String>> _skippedIn(Record record) => {
  for (final MapEntry(key: job, value: animals) in (record.data['skipped'] as Data? ?? const {}).entries)
    job: (animals as List).cast(),
};

extension Sessions on Farm {
  /// The newest session first. Discarded sessions are left out.
  List<Session> get sessions =>
      worked('sessions', () => [for (final id in all(Type.session)) session(id)!].reversed.toList());

  /// Also a session that was discarded, because the history of an animal still shows it.
  Session? session(String id) =>
      now(id, What.type) == Type.session ? worked(('session', id), () => Session(this, id)) : null;

  bool wasDiscarded(Record record) => record.session != null && now(record.session!, What.left) != null;

  /// The results of one animal for one job that count, the first one first.
  List<Result> results(String animal, Job job) => [
    for (final record in history(animal))
      if (record.kind == job.id && record.corrects == null && !wasDiscarded(record))
        if (Result(this, record) case final result when !result.takenBack) result,
  ];

  Result? lastWeight(String animal) => results(animal, const Weigh()).lastOrNull;

  /// The session, when this person may record in it now.
  Session openSession(String id, String person) {
    final session = this.session(id);
    if (session == null || session.discarded) throw FarmProblem.gone;
    if (!session.open || session.recorder != person) throw FarmProblem.notYours;
    return session;
  }
}

extension SessionActions on FarmBook {
  /// Gives the ID of the new session. Its cattle are those in the groups at this moment. With
  /// [withoutGroup] the cattle that are in no group come too, so a farm needs no groups to start.
  ///
  /// [bottles] has the bottle for each job that needs one, by the ID of the job.
  Future<String> startSession({
    required List<String> groups,
    bool withoutGroup = false,
    required List<Job> jobs,
    Map<String, Bottle> bottles = const {},
  }) async {
    final record = await save(Act.recordWork, (farm) {
      final id = newId();
      final animals = [
        for (final animal in farm.cattle)
          if (animal.group == null ? withoutGroup : groups.contains(animal.group)) animal.id,
      ];
      final noBottle = jobs.any((job) => _needsBottle(job) && bottles[job.id] == null);
      if (animals.isEmpty || jobs.isEmpty || noBottle) throw FarmProblem.empty;
      return Entry(
        'session-started',
        about: [...groups, for (final bottle in bottles.values) bottle.product],
        session: id,
        data: _bottlesData(bottles),
        changes: [
          Change(id, What.type, Type.session),
          Change(id, What.groups, groups),
          Change(id, What.animals, animals),
          Change(id, What.jobs, [for (final job in jobs) job.id]),
          Change(id, What.open, true),
          Change(id, What.recorder, me.person),
        ],
      );
    });
    return record.session!;
  }

  static bool _needsBottle(Job job) => job.parts.any((part) => part.asks == Asks.bottle);

  static Data _bottlesData(Map<String, Bottle> bottles) => bottles.isEmpty
      ? const {}
      : {
          'bottles': {for (final MapEntry(key: job, value: bottle) in bottles.entries) job: bottle.toData()},
        };

  /// Goes on with another bottle. Doses that were given keep the bottle they came from.
  Future<void> changeBottle(String session, Job job, Bottle bottle) => save(Act.recordWork, (farm) {
    farm.openSession(session, me.person);
    return Entry(
      'bottle-changed',
      about: [bottle.product],
      session: session,
      data: _bottlesData({job.id: bottle}),
    );
  });

  /// Adds an animal of the herd that was not in the groups of this session.
  Future<void> addToSession(String session, String animal) => save(Act.recordWork, (farm) {
    final now = farm.openSession(session, me.person);
    if (!farm.has(animal)) throw FarmProblem.gone;
    if (now.animals.contains(animal)) throw FarmProblem.alreadyDone;
    return Entry(
      'session-animal-added',
      about: [animal],
      session: session,
      changes: [
        Change(session, What.animals, [animal]),
      ],
    );
  });

  /// Records one job for one animal, also after it was skipped. A second time needs a correction instead.
  Future<void> record(String session, String animal, Job job, Data data) => save(Act.recordWork, (farm) {
    final now = farm.openSession(session, me.person);
    if (!now.animals.contains(animal)) throw FarmProblem.gone;
    if (now.result(animal, job) != null) throw FarmProblem.alreadyDone;
    return _result(session, animal, job, data, today);
  });

  Entry _result(
    String session,
    String animal,
    Job job,
    Data data,
    Day on, {
    Record? corrects,
    String? reason,
  }) {
    if (job.parts.any((part) => data[part.name] == null)) throw FarmProblem.empty;
    return Entry(
      job.id,
      v: job.v,
      on: on,
      about: [animal],
      session: session,
      data: data,
      changes: job.changes(animal, data, on),
      corrects: corrects?.id,
      reason: reason,
    );
  }

  /// Leaves jobs out for an animal, and says why.
  Future<void> skip(String session, String animal, List<Job> jobs, {required String reason}) =>
      save(Act.recordWork, (farm) {
        final now = farm.openSession(session, me.person);
        if (!now.animals.contains(animal)) throw FarmProblem.gone;
        if (jobs.isEmpty || reason.trim().isEmpty) throw FarmProblem.empty;
        if (jobs.any((job) => now.result(animal, job) != null)) throw FarmProblem.alreadyDone;
        return Entry(
          'skipped',
          about: [animal],
          session: session,
          data: {
            'skipped': {
              for (final job in jobs) job.id: [animal],
            },
          },
          reason: reason.trim(),
        );
      });

  /// Puts another value in the place of what was recorded. Both stay in the history, on the day the work
  /// was done.
  Future<void> correct(String session, String animal, Job job, Data data, {required String reason}) =>
      save(Act.recordWork, (farm) {
        final wrong = _wrong(farm, session, animal, job, reason);
        return _result(session, animal, job, data, wrong.on, corrects: wrong, reason: reason.trim());
      });

  /// Says that something was not done after all, such as a dose for the wrong animal. While the session is
  /// open the job is to do again.
  Future<void> takeBack(String session, String animal, Job job, {required String reason}) =>
      save(Act.recordWork, (farm) {
        final wrong = _wrong(farm, session, animal, job, reason);
        if (farm.session(session)!.result(animal, job) == null) throw FarmProblem.alreadyDone;
        return Entry(
          job.id,
          v: job.v,
          on: wrong.on,
          about: [animal],
          session: session,
          corrects: wrong.id,
          reason: reason.trim(),
        );
      });

  /// In an open session only the one who records may correct. After that, everyone who records work.
  Record _wrong(Farm farm, String session, String animal, Job job, String reason) {
    if (reason.trim().isEmpty) throw FarmProblem.empty;
    final now = farm.session(session);
    if (now == null || now.discarded) throw FarmProblem.gone;
    if (now.open) farm.openSession(session, me.person);
    return now.lastResult(animal, job)?.latest ?? (throw FarmProblem.gone);
  }

  /// Closes a session. What is still to do is skipped with one [reason], so nothing is hidden.
  Future<void> finishSession(String session, {String? reason}) => save(Act.recordWork, (farm) {
    final now = farm.openSession(session, me.person);
    final left = {
      for (final job in now.jobs)
        if (now.left(job) > 0) job.id: now.animals.where((animal) => now.toDo(animal, job)).toList(),
    };
    final why = reason?.trim() ?? '';
    if (left.isNotEmpty && why.isEmpty) throw FarmProblem.empty;
    return Entry(
      'session-finished',
      session: session,
      data: left.isEmpty ? const {} : {'skipped': left},
      changes: [Change(session, What.open, false)],
      reason: left.isEmpty ? null : why,
    );
  });

  /// Throws an open session away because it was a mistake. Its results stay in the history and don't
  /// count: no weight, and no days without slaughter.
  Future<void> discardSession(String session, {required String reason}) => save(Act.recordWork, (farm) {
    farm.openSession(session, me.person);
    if (reason.trim().isEmpty) throw FarmProblem.empty;
    return Entry(
      'session-discarded',
      session: session,
      changes: [Change(session, What.open, false), Change(session, What.left, 'discarded')],
      reason: reason.trim(),
    );
  });
}
