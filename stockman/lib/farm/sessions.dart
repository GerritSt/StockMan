import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'jobs/all_jobs.dart';
import 'jobs/brand.dart';
import 'jobs/job.dart';
import 'jobs/once.dart';
import 'jobs/weigh.dart';
import 'list/old_weights.dart';
import 'medicine.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'take_over.dart';
import 'weaning.dart';

/// Work on some groups on one day: which animals, which jobs, and what was done so far.
class Session {
  Session(Farm farm, this.id)
    : started = farm.changes(id, What.type).first.record,
      open = farm.now(id, What.open) == true,
      discarded = farm.now(id, What.left) != null,
      recorder = farm.whoRecords(id)?.person ?? '',
      groups = _list(farm, id, What.groups),
      animals = _list(farm, id, What.animals)..sort((a, b) => compareTags(_tag(farm, a), _tag(farm, b))),
      jobs = _inOrder(_list(farm, id, What.jobs)) {
    for (final record in farm.history(id)) {
      _bottles.addAll(bottlesIn(record));
      if (record.data[_mark] case final Data typed) mark = Mark.fromData(typed);
      if (!farm.wasTakenBack(record)) {
        for (final (why, skipped) in _skippedIn(farm, record, id)) {
          for (final MapEntry(key: job, value: animals) in skipped.entries) {
            for (final animal in (animals! as List).cast<String>()) {
              _skips[(animal, job)] = why;
            }
          }
        }
      }
      if (jobOf(record.kind) == null || record.corrects != null) continue;
      final key = (record.about.single, record.kind);
      _results[key] = Result(farm, record, before: _results[key]);
      _skips.remove(key);
    }
    // A bull that was castrated here is no bull any more, and what was done or skipped stays in its place.
    _notFor.addAll([
      for (final animal in animals)
        for (final job in jobs)
          if ((animal, job.id) case final key
              when !_results.containsKey(key) && !_skips.containsKey(key) && !job.isFor(farm, animal))
            key,
    ]);
    // Another phone can take an animal away without knowing of this session. Once it is finished, the record
    // of that says why, so nothing changes any more.
    for (final animal in open ? animals : const <String>[]) {
      final gone = _whyGone(farm, animal);
      if (gone == null) continue;
      _skips.addAll({
        for (final job in jobs)
          if (toDo(animal, job)) (animal, job.id): gone,
      });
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
  final _notFor = <(String animal, String job)>{};

  /// The mark that animals get in this session. Null when nothing is branded.
  Mark? mark;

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

  /// The jobs that were skipped because an animal was sold, died or is missing.
  Data get _skippedAsGone {
    final gone = <String, Map<String, List<String>>>{};
    for (final MapEntry(key: (animal, job), value: why) in _skips.entries) {
      // What someone skipped here belongs to this session itself.
      if (why.session == id) continue;
      ((gone[why.id] ??= {})[job] ??= []).add(animal);
    }
    return gone;
  }

  /// Whether this job can be done to this animal. A bull has no pregnancy check.
  bool isFor(String animal, Job job) => !_notFor.contains((animal, job.id));

  bool toDo(String animal, Job job) =>
      isFor(animal, job) && result(animal, job) == null && skip(animal, job) == null;

  /// The jobs that can be done to this animal.
  Iterable<Job> jobsOf(String animal) => jobs.where((job) => isFor(animal, job));

  /// How many animals had this job.
  int done(Job job) => animals.where((animal) => result(animal, job) != null).length;

  /// How many animals still have this job to do.
  int left(Job job) => animals.where((animal) => toDo(animal, job)).length;

  /// Lists only grow: an animal can be added to an open session, never dropped.
  static List<String> _list(Farm farm, String id, String what) => [
    ...{for (final standing in farm.changes(id, what)) ...(standing.to as List).cast<String>()},
  ];

  /// Also a job that was added later stands in its place at the crush.
  static List<Job> _inOrder(List<String> ids) => [
    for (final job in allJobs)
      if (ids.contains(job.id)) job,
  ];

  /// The record that says that an animal was sold, died or is missing now.
  static Record? _whyGone(Farm farm, String animal) {
    final how = farm.now(animal, What.left);
    if (how == 'sold' || how == 'died') return farm.changes(animal, What.left).last.record;
    if (farm.now(animal, What.missing) == null) return null;
    // Later someone can have said to stop asking, and it is missing all the same.
    final said = [for (final one in farm.changes(animal, What.missing)) one.record];
    return said.lastWhere((record) => record.kind == 'missing', orElse: () => said.last);
  }

  static String _tag(Farm farm, String animal) => farm.now(animal, What.tag) as String? ?? '';
}

/// What was recorded for one animal and one job, with its corrections.
class Result {
  /// A dose that was taken back and then given has a result [before] this one.
  Result(Farm farm, Record record, {Result? before}) : this._(farm, record, null, before);

  /// The weight of one animal outside a session: when it was weaned, or from the farmer's old list.
  Result.outside(Farm farm, Record record, String animal) : this._(farm, record, animal, null);

  Result._(Farm farm, Record record, this._outside, Result? before)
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

  final String? _outside;

  bool get takenBack => latest.corrects != null && latest.data.isEmpty;

  Job get job => _outside == null ? jobOf(latest.kind)! : const Weigh();
  Data get data => switch (_outside) {
    final animal? => {Weigh.grams: weightWhenWeaned(latest, animal) ?? weightFromList(latest, animal)},
    null => job.read(latest.v, latest.data),
  };
}

/// Which animals were skipped for which job of this session in one record, each time with the record that
/// says why.
List<(Record why, Data skipped)> _skippedIn(Farm farm, Record record, String session) => [
  if (record.data['skipped'] case final Data skipped) (record, skipped),
  if (record.data[_elsewhere] case final Data sessions)
    if (sessions[session] case final Data skipped) (record, skipped),
  if (record.data[_gone] case final Data reasons)
    for (final MapEntry(key: why, value: skipped) in reasons.entries)
      (farm.record(why) ?? record, skipped as Data),
];

/// What was skipped in a session when it was finished, because an animal was sold, died or was missing. It
/// stands below the ID of the record of that, and stays when the animal comes back later.
const _gone = 'gone';

/// The mark of the farm that was typed for a session.
const _mark = 'mark';

/// The jobs that were skipped in each open session, because an animal was sold, died or went missing.
const _elsewhere = 'skippedIn';

extension Sessions on Farm {
  /// The newest session first. Discarded sessions are left out.
  List<Session> get sessions =>
      worked('sessions', () => [for (final id in all(Type.session)) session(id)!].reversed.toList());

  /// The mark that was typed last, so that it is typed only once.
  Mark? get lastMark => worked('mark', () => sessions.map((session) => session.mark).nonNulls.firstOrNull);

  /// Also a session that was discarded, because the history of an animal still shows it.
  Session? session(String id) =>
      now(id, What.type) == Type.session ? worked(('session', id), () => Session(this, id)) : null;

  bool wasDiscarded(Record record) => record.session != null && now(record.session!, What.left) != null;

  /// The results of one animal for one job that count, by the day of the work. So a weight from years ago
  /// that is loaded today is not the last one. Of the same day, the one that was saved first is first.
  List<Result> results(String animal, Job job) {
    final all = [
      for (final record in history(animal))
        if (record.corrects == null && !wasDiscarded(record))
          if (_resultIn(record, animal, job) case final result? when !result.takenBack) result,
    ];
    final byDay = all.indexed.toList()
      ..sort((a, b) {
        final day = a.$2.latest.on.text.compareTo(b.$2.latest.on.text);
        return day != 0 ? day : a.$1.compareTo(b.$1);
      });
    // Two phones can load the same list before they have signal. Then its weights count once.
    final listed = <(Day, int?)>{};
    return [
      for (final (_, result) in byDay)
        if (result.latest.kind != oldWeights ||
            listed.add((result.latest.on, result.data[Weigh.grams] as int?)))
          result,
    ];
  }

  Result? _resultIn(Record record, String animal, Job job) {
    if (record.kind == job.id) return Result(this, record);
    if (job is! Weigh) return null;
    // Two phones may have added the same animal.
    final weighed = [
      animal,
      ...twins(animal),
    ].where((one) => weightWhenWeaned(record, one) != null || oldWeightIn(record, one) != null);
    return weighed.isEmpty ? null : Result.outside(this, record, weighed.first);
  }

  /// What must be added to a record that takes these animals away: their jobs in open sessions are not to do
  /// any more. The sessions belong in its `about`.
  ({List<String> about, Data data}) skipsFor(List<String> animals) {
    final skips = <String, Data>{};
    for (final session in sessions.where((session) => session.open)) {
      final jobs = {
        for (final job in session.jobs)
          job.id: [
            for (final animal in animals)
              if (session.animals.contains(animal) && session.toDo(animal, job)) animal,
          ],
      }..removeWhere((_, left) => left.isEmpty);
      if (jobs.isNotEmpty) skips[session.id] = jobs;
    }
    return (about: skips.keys.toList(), data: skips.isEmpty ? const {} : {_elsewhere: skips});
  }

  /// The weight of the latest day on which it was weighed. A dose by weight uses it.
  Result? lastWeight(String animal) => results(animal, const Weigh()).lastOrNull;
}

extension SessionActions on FarmBook {
  /// Gives the ID of the new session. Its cattle are those in the groups at this moment. With
  /// [withoutGroup] the cattle that are in no group come too, so a farm needs no groups to start.
  ///
  /// [bottles] has the bottle for each job that needs one, by the ID of the job. [mark] is for branding.
  Future<String> startSession({
    required List<String> groups,
    bool withoutGroup = false,
    required List<Job> jobs,
    Map<String, Bottle> bottles = const {},
    Mark? mark,
  }) async {
    final record = await save(Act.recordWork, (farm) {
      final id = newId();
      final animals = [
        for (final animal in farm.cattle)
          if (!animal.isMissing && (animal.group == null ? withoutGroup : groups.contains(animal.group)))
            animal.id,
      ];
      if (animals.isEmpty || jobs.isEmpty || _misses(jobs, bottles, mark)) throw FarmProblem.empty;
      return Entry(
        'session-started',
        about: [...groups, for (final bottle in bottles.values) bottle.product],
        session: id,
        data: {..._bottlesData(bottles), _mark: ?mark?.toData()},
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

  /// Whether something that is picked once for the whole session is missing.
  static bool _misses(List<Job> jobs, Map<String, Bottle> bottles, Mark? mark) => jobs.any(
    (job) => job.parts.any(
      (part) => switch (part.asks) {
        Asks.bottle => bottles[job.id] == null,
        Asks.mark => mark == null,
        _ => false,
      },
    ),
  );

  static Data _bottlesData(Map<String, Bottle> bottles) => bottles.isEmpty
      ? const {}
      : {
          'bottles': {for (final MapEntry(key: job, value: bottle) in bottles.entries) job: bottle.toData()},
        };

  /// Goes on with another bottle. Doses that were given keep the bottle they came from.
  Future<void> changeBottle(String session, Job job, Bottle bottle) => save(Act.recordWork, (farm) {
    sessionToRecordIn(session);
    return Entry(
      'bottle-changed',
      about: [bottle.product],
      session: session,
      data: _bottlesData({job.id: bottle}),
    );
  });

  /// Goes on with another mark, because the first was typed wrong. Animals that were branded keep the mark
  /// that was recorded.
  Future<void> changeMark(String session, Mark mark) => save(Act.recordWork, (farm) {
    if (sessionToRecordIn(session).mark == mark) throw FarmProblem.alreadyDone;
    return Entry('mark-changed', session: session, data: {_mark: mark.toData()});
  });

  /// Adds jobs to an open session, with the bottle for each that needs one. A job is never taken away,
  /// because its results stay.
  Future<void> addJobs(
    String session,
    List<Job> jobs, {
    Map<String, Bottle> bottles = const {},
    Mark? mark,
  }) => save(Act.recordWork, (farm) {
    final now = sessionToRecordIn(session);
    if (jobs.isEmpty || _misses(jobs, bottles, mark)) throw FarmProblem.empty;
    if (jobs.any(now.jobs.contains)) throw FarmProblem.alreadyDone;
    return Entry(
      'session-jobs-added',
      about: [for (final bottle in bottles.values) bottle.product],
      session: session,
      data: {..._bottlesData(bottles), _mark: ?mark?.toData()},
      changes: [
        Change(session, What.jobs, [for (final job in jobs) job.id]),
      ],
    );
  });

  /// Adds an animal of the herd that was not in the groups of this session.
  Future<void> addToSession(String session, String animal) => save(Act.recordWork, (farm) {
    final now = sessionToRecordIn(session);
    if (!farm.has(animal)) throw FarmProblem.gone;
    if (now.animals.contains(animal)) throw FarmProblem.alreadyDone;
    return Entry(
      'session-animal-added',
      about: [animal],
      session: session,
      changes: [
        Change(session, What.animals, [animal]),
        // It stands in the crush, so it is found.
        if (farm.animal(animal)!.isMissing) Change(animal, What.missing, null),
      ],
    );
  });

  /// Records one job for one animal, also after it was skipped. A second time needs a correction instead.
  Future<void> record(String session, String animal, Job job, Data data) =>
      recordAll(session, animal, {job: data});

  /// Records several jobs for one animal in one go: all of them or none.
  Future<void> recordAll(String session, String animal, Map<Job, Data> results) =>
      saveAll(Act.recordWork, (farm) {
        final now = sessionToRecordIn(session);
        if (!now.animals.contains(animal)) throw FarmProblem.gone;
        if (results.keys.any((job) => now.result(animal, job) != null)) throw FarmProblem.alreadyDone;
        // Another session may have branded it since.
        if (results.keys.any((job) => job is OnceJob && !job.isFor(farm, animal))) {
          throw FarmProblem.alreadyDone;
        }
        return [
          for (final MapEntry(key: job, value: data) in results.entries)
            _result(session, animal, job, data, today),
        ];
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
    if (!job.isComplete(data)) throw FarmProblem.empty;
    return Entry(
      job.id,
      v: job.v,
      on: on,
      about: [animal],
      session: session,
      data: data,
      changes: job.changes(farm, animal, data, on),
      corrects: corrects?.id,
      reason: reason,
    );
  }

  /// Leaves jobs out for an animal, and says why.
  Future<void> skip(String session, String animal, List<Job> jobs, {required String reason}) =>
      save(Act.recordWork, (farm) {
        final now = sessionToRecordIn(session);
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
    if (now.open) sessionToRecordIn(session);
    return now.lastResult(animal, job)?.latest ?? (throw FarmProblem.gone);
  }

  /// Closes a session. What is still to do is skipped with one [reason], so nothing is hidden.
  Future<void> finishSession(String session, {String? reason}) => save(Act.recordWork, (farm) {
    final now = sessionToRecordIn(session);
    final left = {
      for (final job in now.jobs)
        if (now.left(job) > 0) job.id: now.animals.where((animal) => now.toDo(animal, job)).toList(),
    };
    final why = reason?.trim() ?? '', gone = now._skippedAsGone;
    if (left.isNotEmpty && why.isEmpty) throw FarmProblem.empty;
    return Entry(
      'session-finished',
      session: session,
      data: {if (left.isNotEmpty) 'skipped': left, if (gone.isNotEmpty) _gone: gone},
      changes: [Change(session, What.open, false)],
      reason: left.isEmpty ? null : why,
    );
  });

  /// Throws an open session away because it was a mistake. Its results stay in the history and don't
  /// count: no weight, and no days without slaughter.
  Future<void> discardSession(String session, {required String reason}) => save(Act.recordWork, (farm) {
    final now = sessionToRecordIn(session);
    if (reason.trim().isEmpty) throw FarmProblem.empty;
    return Entry(
      'session-discarded',
      session: session,
      changes: [
        Change(session, What.open, false),
        Change(session, What.left, 'discarded'),
        // A steer that was castrated by mistake here is a bull again.
        for (final animal in now.animals)
          for (final job in now.jobs.whereType<OnceJob>())
            if (now.result(animal, job)?.latest case final record?)
              for (final Change(:of, :what) in record.changes)
                if (farm.changes(of, what).last.record == record)
                  Change(of, what, farm.before(record, of, what)),
      ],
      reason: reason.trim(),
    );
  });
}
