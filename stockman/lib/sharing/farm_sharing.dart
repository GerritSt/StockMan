import 'dart:async';
import 'dart:convert';

import '../farm/farm_book.dart';
import '../farm/people.dart';
import '../farm/photos.dart';
import '../farm/record.dart';
import '../farm/record_store.dart';
import 'farm_service.dart';

/// Sends this phone's records of one farm and fetches those of the others.
///
/// A farm that was never shared stays on the phone. Then this does nothing until [invite]. A shared farm
/// makes contact when it opens, after each save and every 15 seconds. It stops when the book closes.
class FarmSharing {
  /// The same book always gets the same sharing, however often a page is drawn.
  factory FarmSharing(FarmBook book, FarmService service) => _all[book] ??= FarmSharing._(book, service);

  FarmSharing._(this.book, this.service) {
    book.changes.listen((_) => _farmChanged(), onDone: _stop);
    if (_shared) unawaited(_try());
  }

  static final _all = Expando<FarmSharing>();

  static const _often = Duration(seconds: 15), _longest = Duration(minutes: 1);

  /// For what was saved while the last contact was busy.
  static const _soon = Duration(seconds: 1);

  final FarmBook book;
  final FarmService service;

  /// Where sharing stands now. Give the header and the pages this, not the service.
  SharingState get state => SharingState(
    shared: _shared,
    waiting: _shared ? book.unsent.length : 0,
    lastContact: _lastContact,
    removed: _removed,
    problem: _problem,
  );

  Stream<SharingState> get changes => _changes.stream;
  final _changes = StreamController<SharingState>.broadcast();

  DateTime? _lastContact;
  bool _removed = false;
  Object? _problem;

  /// Contacts that failed since the last good one.
  int _failed = 0;

  /// How many records to ask for at once. Fewer after an answer that did not come.
  int _most = FarmService.parcel;

  bool _paused = false;
  Timer? _next;
  Future<void>? _busy;

  /// Something only comes back from the service after the farm went online. So this is also right after
  /// the app was closed halfway.
  bool get _shared => book.receivedUpTo > 0;

  bool get _stopped => _changes.isClosed;

  /// Makes a code for one more person. The first time, this puts the farm online.
  ///
  /// The code comes only after the whole farm is there, so whoever uses it gets everything. Only the photos may
  /// still follow, because with weak signal they would keep the code waiting.
  Future<String> invite(Profile profile) async {
    if (!_shared) {
      await service.shareFarm(
        farm: book.me.farm,
        // Only a label until the records are there. The service keeps 80 characters.
        name: String.fromCharCodes(book.farm.farmName.runes.take(80)),
        sample: book.farm.isSample,
        person: book.me.person,
      );
      await _contact(photos: false);
    }
    return service.invite(book.me.farm, profile);
  }

  /// Gets the whole farm, right after someone joined it with a code. Their book is still empty.
  ///
  /// Do this before the farm goes on the list of this phone, so nobody opens half a farm.
  Future<void> fetchFarm() => _contact(send: false);

  /// Sends and fetches now, without waiting for the next time. Fails when that doesn't work.
  Future<void> contact() async {
    if (_shared) await _contact();
  }

  /// Call this when the app leaves the screen. Then nothing runs until [resume].
  void pause() {
    _paused = true;
    _next?.cancel();
  }

  void resume() {
    _paused = false;
    if (_shared && !_removed) unawaited(_try());
  }

  void _farmChanged() {
    _changes.add(state);
    // Without signal, a save doesn't make it try more often. That only costs battery.
    final idle = _busy == null && _failed == 0 && !_paused && !_removed;
    if (idle && _shared && book.unsent.isNotEmpty) unawaited(_try());
  }

  void _stop() {
    _next?.cancel();
    _changes.close();
  }

  Future<void> _try() async {
    try {
      await _contact();
    } catch (_) {
      // The state says what went wrong, and the next time is planned.
    }
  }

  /// One contact at a time. Whoever asks meanwhile waits for the same one.
  Future<void> _contact({bool send = true, bool photos = true}) =>
      _busy ??= _exchange(send, photos).whenComplete(() {
        _busy = null;
        _planNext();
      });

  Future<void> _exchange(bool send, bool photos) async {
    _next?.cancel();
    try {
      if (send) {
        await _sendAndFetch(photos);
      } else {
        await _fetch(goesOn: true);
      }
      _done(null);
    } catch (problem) {
      _done(problem);
      rethrow;
    }
  }

  void _done(Object? problem) {
    if (_stopped) return;
    _problem = problem;
    _failed = problem == null ? 0 : _failed + 1;
    final answered = problem != ServiceProblem.noSignal && problem != ServiceProblem.notSignedIn;
    if (answered) _lastContact = book.clock();
    // Someone who never got anything was never on the farm, so that is not a removal.
    _removed = _shared && problem == ServiceProblem.notOnFarm;
    _changes.add(state);
  }

  void _planNext() {
    if (_stopped || _paused || _removed || !_shared) return;
    final wait = switch (_failed) {
      0 => book.unsent.isEmpty ? _often : _soon,
      1 => _often,
      2 => _often * 2,
      _ => _longest,
    };
    _next = Timer(wait, () => unawaited(_try()));
  }

  /// Photos go last, and one in each contact. So a weight or a dose never waits for more than one photo, and with
  /// weak signal everything else still arrives.
  Future<void> _sendAndFetch(bool photos) async {
    try {
      final unsent = book.unsent;
      for (final parcel in _parcels([...unsent.where((one) => !_isPhoto(one))])) {
        if (_stopped) return;
        await service.send(book.me.farm, parcel);
      }
      final photo = photos ? unsent.where(_isPhoto).firstOrNull : null;
      if (photo != null) {
        await _fetch();
        if (_stopped) return;
        await service.send(book.me.farm, [photo]);
      }
    } on ServiceProblem catch (problem) {
      // What others did still has to arrive when the service doesn't accept something of ours.
      if (problem == ServiceProblem.refused) await _fetch();
      rethrow;
    }
    // Our own records come back too, with their numbers. Only then they count as sent.
    await _fetch();
  }

  /// Taking a photo back goes with the photos too. It would be undone when the photo itself came after it.
  static bool _isPhoto(Record record) => record.kind == photoAdded || record.kind == photoRemoved;

  /// When a parcel doesn't come, the next try asks for fewer records, in the end one at a time. What did come is
  /// kept. With [goesOn] it tries again at once, for someone who waits for their first look at the farm.
  Future<void> _fetch({bool goesOn = false}) async {
    while (true) {
      final after = book.receivedUpTo, most = _most;
      final List<Received> received;
      try {
        received = await service.fetch(book.me.farm, after: after, most: most);
      } on ServiceProblem catch (problem) {
        if (problem != ServiceProblem.noSignal) rethrow;
        // After one record at a time it starts over with a full parcel, so it never stays with a way that
        // doesn't work.
        _most = most == 1 ? FarmService.parcel : (most > 20 ? most ~/ 20 : 1);
        if (goesOn && most > 1 && !_stopped) continue;
        rethrow;
      }
      if (received.isEmpty || _stopped) return;
      _check(received, after);
      await book.receive(received);
      if (received.length >= most) _most = (most * 5).clamp(1, FarmService.parcel);
    }
  }

  /// The numbers of a farm have no gaps. One that is missing, or a record of another farm, is never saved.
  void _check(List<Received> received, int after) {
    for (final (index, one) in received.indexed) {
      if (one.number != after + index + 1) throw StateError('Record ${after + index + 1} is missing.');
      if (one.record.farm != book.me.farm) throw StateError('Record ${one.number} is of another farm.');
    }
  }

  /// The service takes 500 records and 2 million characters at once. Half of that leaves room for the way
  /// it counts.
  Iterable<List<Record>> _parcels(List<Record> records) sync* {
    var parcel = <Record>[], size = 0;
    for (final record in records) {
      final length = jsonEncode(record.toLine()).length;
      if (parcel.length == FarmService.parcel || (parcel.isNotEmpty && size + length > 1000000)) {
        yield parcel;
        parcel = [];
        size = 0;
      }
      parcel.add(record);
      size += length;
    }
    if (parcel.isNotEmpty) yield parcel;
  }
}

class SharingState {
  const SharingState({
    this.shared = false,
    this.waiting = 0,
    this.lastContact,
    this.removed = false,
    this.problem,
  });

  /// Whether this farm is online, for the people who were invited.
  final bool shared;

  /// How many records still have to be sent.
  final int waiting;

  /// When the service last answered. Null when it did not answer since the app opened.
  final DateTime? lastContact;

  /// This person was removed from the farm. It closes on this phone.
  final bool removed;

  /// Why the last contact did not work, mostly [ServiceProblem.noSignal]. Null when it did.
  final Object? problem;
}
