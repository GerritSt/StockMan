import 'cattle.dart';
import 'farm.dart';
import 'groups.dart';
import 'jobs/all_jobs.dart';
import 'jobs/job.dart';
import 'jobs/dose.dart';
import 'medicine.dart';
import 'people.dart';
import 'record.dart';
import 'sessions.dart';

/// One session summed up for paper. Excel, Word and print read only this, so they can't disagree.
class SessionReport {
  const SessionReport({
    required this.farm,
    required this.day,
    required this.groups,
    this.camps = const [],
    required this.people,
    required this.jobs,
    required this.rows,
    this.bottles = const [],
  });

  factory SessionReport.of(Farm farm, String sessionId) {
    final session = farm.session(sessionId)!;
    final rows = [for (final id in session.animals) _row(farm, session, id)];
    final recorded = [
      for (final record in farm.history(session.id))
        if (jobOf(record.kind) != null) farm.personName(record.person),
    ];
    return SessionReport(
      farm: farm.farmName,
      day: session.day,
      groups: [for (final id in session.groups) farm.now(id, What.name) as String? ?? ''],
      camps: {
        for (final row in rows)
          if (row.camp.isNotEmpty) row.camp,
      }.toList(),
      people: {farm.personName(session.recorder), ...recorded}.toList(),
      jobs: [for (final job in session.jobs) ReportJob(job.id, unit: job.unit)],
      bottles: _bottles(session, rows),
      rows: rows,
    );
  }

  /// Every bottle that was used, once. In a session without a dose yet, the bottle that was picked.
  static List<ReportBottle> _bottles(Session session, List<ReportRow> rows) {
    final used = {
      for (final row in rows)
        for (final result in row.results) ?result.bottle,
    };
    if (used.isNotEmpty) return used.toList();
    return [
      for (final job in session.jobs)
        if (session.bottle(job) case final bottle?) ReportBottle.of(bottle),
    ];
  }

  static ReportRow _row(Farm farm, Session session, String id) {
    final animal = farm.animal(id);
    final first = session.jobs.map((job) => session.lastResult(id, job)).nonNulls.firstOrNull;
    // An animal that joined later was in no group when the session started.
    final moment = first?.latest ?? session.started;
    final place = farm.placeThen(moment, id);
    final group = place.group ?? animal?.group;
    return ReportRow(
      tag: animal?.tag ?? '',
      colour: animal?.colour ?? '',
      kind: animal?.kind ?? '',
      breed: animal?.breed?.name ?? '',
      group: group == null ? '' : farm.now(group, What.name) as String? ?? '',
      camp: farm.campName(place.camp),
      results: [for (final job in session.jobs) _result(session, id, job)],
    );
  }

  /// Nothing is left out: a value that was corrected or taken back stands in [ReportResult.earlier].
  static ReportResult _result(Session session, String animal, Job job) {
    if (!session.isFor(animal, job)) return const ReportResult(Outcome.notAsked);
    final last = session.lastResult(animal, job), skip = session.skip(animal, job);
    Object? shown(Record record) => job.result(job.read(record.v, record.data));
    final earlier = [
      for (final record in last?.earlier ?? const <Record>[])
        if (record.data.isNotEmpty) shown(record),
    ];
    final reasons = [
      for (final record in [...?last?.earlier, ?last?.latest, ?skip]) ?record.reason,
    ];
    final reason = reasons.isEmpty ? null : reasons.join(', ');
    if (last == null || last.takenBack) {
      return ReportResult(skip == null ? Outcome.left : Outcome.skipped, reason: reason, earlier: earlier);
    }
    final bottle = last.data[Dose.bottle] as Data?;
    return ReportResult(
      Outcome.done,
      value: shown(last.latest),
      bottle: bottle == null ? null : ReportBottle.of(Bottle.fromData(bottle)),
      given: last.data[Dose.given] as int?,
      reason: reason,
      earlier: earlier,
    );
  }

  final String farm;
  final Day day;

  /// The names of the groups, and the camps they stood in when the work was done.
  final List<String> groups, camps;

  /// Everyone who recorded, the one who has the session now first.
  final List<String> people;
  final List<ReportJob> jobs;
  final List<ReportBottle> bottles;

  /// One for each animal, in the order of the tags.
  final List<ReportRow> rows;
}

/// One column. Its title is in `screens/words/job_words.dart`.
class ReportJob {
  const ReportJob(this.job, {this.unit});

  final String job;
  final String? unit;
}

class ReportBottle {
  const ReportBottle({required this.product, required this.batch, required this.expires});

  ReportBottle.of(Bottle bottle) : product = bottle.name, batch = bottle.batch, expires = bottle.expires;

  final String product, batch;

  /// Year and month, as on the bottle: 2027-06.
  final String expires;

  @override
  bool operator ==(Object other) =>
      other is ReportBottle && other.product == product && other.batch == batch && other.expires == expires;

  @override
  int get hashCode => Object.hash(product, batch, expires);
}

class ReportRow {
  const ReportRow({
    required this.tag,
    required this.colour,
    required this.results,
    this.kind = '',
    this.breed = '',
    this.group = '',
    this.camp = '',
  });

  /// The [breed] is its short name, and empty when nobody filled it in.
  final String tag, colour, kind, breed, group, camp;

  /// One for each of [SessionReport.jobs], in the same order.
  final List<ReportResult> results;
}

class ReportResult {
  const ReportResult(
    this.outcome, {
    this.value,
    this.bottle,
    this.given,
    this.reason,
    this.earlier = const [],
  });

  final Outcome outcome;

  /// A number, or all that was picked, which `screens/words/job_words.dart` turns into words. Null when there
  /// is nothing more to say than that it was done.
  final Object? value;

  /// The bottle a dose came from.
  final ReportBottle? bottle;

  /// How much of it, in thousandths of a ml. Null when nobody typed it. What the label says is not the same.
  final int? given;

  /// Why it was skipped, corrected or taken back. More than one reason stand after each other.
  final String? reason;

  /// What stood here before it was corrected or taken back, the first one first. For a dose that is null.
  final List<Object?> earlier;
}

enum Outcome {
  done,
  skipped,
  left,

  /// This job is not for this kind of animal, such as a pregnancy check for a bull.
  notAsked,
}
