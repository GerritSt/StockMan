import 'dart:async';

import 'farm.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';
import 'record_store.dart';

typedef Clock = DateTime Function();
typedef NewId = String Function();

/// Who is writing, in which farm, and on which phone.
class Me {
  const Me({required this.farm, required this.person, required this.device});

  final String farm, person;

  /// A new ID for each farm on each phone, so that two people who share one phone stay apart.
  final String device;
}

/// The only one that writes in the farm's diary.
///
/// What a person can do stands in a file for each subject, beside what the farm knows about it. Each of
/// those actions ends in [save].
class FarmBook {
  FarmBook._(this._store, this.me, this.clock, this.newId);

  static Future<FarmBook> open(
    RecordStore store, {
    required Me me,
    required Clock clock,
    required NewId newId,
  }) async {
    final book = FarmBook._(store, me, clock, newId);
    await book._read();
    return book;
  }

  final RecordStore _store;
  final Me me;
  final Clock clock;
  final NewId newId;

  Farm get farm => _farm;
  Farm _farm = Farm();

  /// Gives the farm each time something changed.
  Stream<Farm> get changes => _changes.stream;
  final _changes = StreamController<Farm>.broadcast();

  var _saved = const SavedRecords();
  final _own = <Record>[];
  final _seen = <String, int>{};
  Future<void> _last = Future.value();

  Day get today => Day.of(clock());

  /// Whoever starts a farm is its farmer.
  Profile get profile => farm.records.isEmpty ? Profile.farmer : farm.profileOf(me.person);

  /// Records that the online service doesn't have yet.
  List<Record> get unsent {
    final known = {for (final one in _saved.received) one.record.id};
    return [
      for (final record in _own)
        if (!known.contains(record.id)) record,
    ];
  }

  /// The number of the last record that came from the service.
  int get receivedUpTo => _saved.received.lastOrNull?.number ?? 0;

  /// Saves one thing that this person did. It returns when it is on the phone.
  ///
  /// Saves wait for each other. [entry] is asked only when it is its turn, with the farm as it is then,
  /// so a rule such as "this tag is free" is checked at the right moment. A broken rule or a failed save
  /// gives a [FarmProblem] and changes nothing.
  Future<Record> save(Act act, Entry Function(Farm farm) entry) => _inTurn(() async {
    final wanted = entry(farm);
    if (!may(profile, act)) throw FarmProblem.notAllowed;
    final record = Record(
      id: newId(),
      farm: me.farm,
      person: me.person,
      device: me.device,
      n: (_seen[me.device] ?? 0) + 1,
      seen: {
        for (final MapEntry(key: device, value: n) in _seen.entries)
          if (device != me.device) device: n,
      },
      on: wanted.on ?? today,
      at: clock(),
      kind: wanted.kind,
      v: wanted.v,
      about: wanted.about,
      session: wanted.session,
      data: wanted.data,
      changes: wanted.changes,
      corrects: wanted.corrects,
      answers: wanted.answers,
      reason: wanted.reason,
    );
    try {
      await _store.add([record]);
    } catch (_) {
      await _lookAgain();
      if (farm.record(record.id) != null) return record;
      throw FarmProblem.notSaved;
    }
    _own.add(record);
    _saw(record);
    farm.take(record);
    _changes.add(farm);
    return record;
  });

  /// Takes in records from other phones, and the numbers of our own.
  Future<void> receive(List<Received> received) => _inTurn(() async {
    final fresh = [
      for (final one in received)
        if (one.number > receivedUpTo) one,
    ];
    if (fresh.isEmpty) return;
    await _store.addReceived(fresh);
    _saved = SavedRecords(own: _own, received: [..._saved.received, ...fresh]);
    _work();
  });

  void close() => _changes.close();

  /// Nobody can be sure what a failed save left behind, so read what is there.
  Future<void> _lookAgain() async {
    try {
      await _read();
    } catch (_) {
      // The phone's storage doesn't answer at all. The farm stays as it was before the save.
    }
  }

  Future<void> _read() async {
    _saved = await _store.read();
    _own
      ..clear()
      ..addAll(_saved.own);
    _work();
  }

  void _work() {
    final records = SavedRecords(own: _own, received: _saved.received).inOrder;
    records.forEach(_saw);
    _farm = Farm(records);
    _changes.add(farm);
  }

  void _saw(Record record) {
    if (record.n > (_seen[record.device] ?? 0)) _seen[record.device] = record.n;
  }

  Future<T> _inTurn<T>(Future<T> Function() work) {
    final done = _last.then((_) => work());
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }
}

/// What a person did, before it is saved. The farm book adds who, when and where.
class Entry {
  const Entry(
    this.kind, {
    this.v = 1,
    this.on,
    this.about = const [],
    this.session,
    this.data = const {},
    this.changes = const [],
    this.corrects,
    this.answers,
    this.reason,
  });

  final String kind;
  final int v;

  /// The day it happened, when that is not today.
  final Day? on;
  final List<String> about;
  final String? session;
  final Data data;
  final List<Change> changes;
  final String? corrects, answers, reason;
}
