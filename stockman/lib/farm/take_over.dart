import 'dart:async';

import 'farm.dart';
import 'farm_book.dart';
import 'jobs/job.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'sessions.dart';

/// Who records in a session now, and who asked to take it over.
///
/// A session goes to someone else in two ways. The one who records gives it up. Or that person was taken
/// off the farm, and then the first one who takes it has it. Anything else changes nothing, in whatever
/// order the records arrive.
class WhoRecords {
  WhoRecords._(this.person, this.since);

  final String person;

  /// The record that made it this person.
  final Record since;
  final _asked = <Record>[];
}

extension TakeOver on Farm {
  WhoRecords? whoRecords(String session) => _whoRecords[session];

  /// Everyone who waits for this session, the first one first.
  List<String> waitingFor(String session) => [
    for (final ask in _whoRecords[session]?._asked ?? const <Record>[])
      if (has(ask.person)) ask.person,
  ];

  /// By session. All records are needed, in their order, because it matters whether someone was already off
  /// the farm.
  Map<String, WhoRecords> get _whoRecords => worked('who records', () {
    final sessions = <String, WhoRecords>{}, gone = <String>{};
    for (final record in records) {
      for (final Change(:of, :what, :to) in record.changes) {
        final now = sessions[of];
        switch (what) {
          case What.left:
            to == null ? gone.remove(of) : gone.add(of);
          case What.recorder:
            final own = record.person == now?.person;
            if (now == null || own != gone.contains(now.person)) {
              sessions[of] = WhoRecords._(to! as String, record);
            }
          case What.asked:
            now?._asked.removeWhere((ask) => ask.person == record.person);
            // Someone else may have it by now. Then the question was not for them.
            if (to != null && record.data['from'] == now?.person) now?._asked.add(record);
        }
      }
    }
    return sessions;
  });

  /// Open sessions of others in which these animals get one of these jobs too, with how many animals.
  /// Without signal nobody knows, so this promises nothing.
  List<(Session, int)> alsoBusyWith(Iterable<String> animals, List<Job> jobs, {required String me}) => [
    for (final session in sessions)
      if (session.open && session.recorder != me && session.jobs.any(jobs.contains))
        if (animals.where(session.animals.contains).length case final both when both > 0) (session, both),
  ];
}

extension TakeOverActions on FarmBook {
  /// Whether this person may record in this session now.
  bool mayRecordIn(String id) {
    final session = farm.session(id), who = farm.whoRecords(id);
    if (session == null || !session.open || who == null || who.person != me.person) return false;
    return farm.has(me.person) && may(profile, Act.recordWork) && !_waitsForService(who);
  }

  /// The session, when this person may record in it now.
  Session sessionToRecordIn(String id) {
    final session = farm.session(id);
    if (session == null || session.discarded) throw FarmProblem.gone;
    if (!mayRecordIn(id)) throw FarmProblem.notYours;
    return session;
  }

  /// Two people without signal can both take the session of someone who is off the farm. The online service
  /// decides who was first, so until it has the record nobody records.
  bool _waitsForService(WhoRecords who) =>
      who.since.kind == _taken && unsent.any((record) => record.id == who.since.id);

  static const _taken = 'session-taken-over';

  /// Asks the phone of the one who records to give up this session. When that person is off the farm,
  /// this takes it over.
  Future<void> takeOver(String session) => save(Act.recordWork, (farm) {
    final now = _open(session), waiting = farm.waitingFor(session);
    if (now.recorder == me.person || waiting.contains(me.person)) throw FarmProblem.alreadyDone;
    if (!farm.has(now.recorder)) {
      return Entry(_taken, session: session, changes: [Change(session, What.recorder, me.person)]);
    }
    return Entry(
      'session-asked',
      session: session,
      data: {'from': now.recorder},
      changes: [Change(session, What.asked, me.person)],
    );
  });

  Future<void> stopWaiting(String session) => save(Act.recordWork, (farm) {
    if (!farm.waitingFor(session).contains(me.person)) throw FarmProblem.gone;
    return Entry('session-ask-stopped', session: session, changes: [Change(session, What.asked, null)]);
  });

  /// Gives the session to whoever asked first. From this moment this phone records nothing more in it,
  /// also when the others don't know yet.
  Future<void> giveUp(String session) => save(Act.recordWork, (farm) {
    sessionToRecordIn(session);
    final first = farm.waitingFor(session).firstOrNull;
    if (first == null) throw FarmProblem.gone;
    return Entry('session-given-up', session: session, changes: [Change(session, What.recorder, first)]);
  });

  Session _open(String id) {
    final session = farm.session(id);
    if (session == null || !session.open) throw FarmProblem.gone;
    return session;
  }
}

/// Gives up a session by itself when someone asks for it, as soon as this person is not in the middle of
/// something.
class GivesUp {
  /// The same book always gets the same one.
  factory GivesUp(FarmBook book) => _all[book] ??= GivesUp._(book);

  GivesUp._(this.book) {
    book.changes.listen((_) => _look(), onDone: _stop);
    _look();
  }

  static final _all = Expando<GivesUp>();

  /// How long an animal that is only open keeps the session. So the dose of an animal in the crush can
  /// still be recorded, and a phone that was put down doesn't let the others wait for ever.
  static const patience = Duration(minutes: 2);

  final FarmBook book;

  /// What keeps the session here. The timer ends it, and is null for something half typed.
  final _busy = <Object, Timer?>{};
  bool _giving = false, _stopped = false;

  /// Runs after a save that failed, so that a full phone is not asked again and again.
  Timer? _later;

  /// Someone is in the middle of [what], such as the popup of an animal. With [typing] it keeps the session
  /// until [done], else for two minutes from now.
  void busy(Object what, {required bool typing}) {
    if (_stopped) return;
    _busy.remove(what)?.cancel();
    _busy[what] = typing ? null : Timer(patience, () => done(what));
  }

  void done(Object what) {
    _busy.remove(what)?.cancel();
    _look();
  }

  Future<void> _look() async {
    if (_giving || _stopped || (_later?.isActive ?? false)) return;
    _giving = true;
    try {
      for (final session in book.farm.sessions) {
        if (_busy.isNotEmpty) break;
        if (book.farm.waitingFor(session.id).isEmpty || !book.mayRecordIn(session.id)) continue;
        await book.giveUp(session.id);
      }
    } on FarmProblem {
      if (!_stopped) _later = Timer(const Duration(seconds: 15), _look);
    } finally {
      _giving = false;
    }
  }

  void _stop() {
    _stopped = true;
    _later?.cancel();
    for (final timer in _busy.values) {
      timer?.cancel();
    }
    _busy.clear();
  }
}
