import 'farm.dart';
import 'farm_book.dart';
import 'in_and_out.dart';
import 'list/old_weights.dart';
import 'people.dart';
import 'photos.dart';
import 'record.dart';
import 'take_over.dart';

/// What the others did that this person has not looked at yet.
class News {
  const News({required this.work, required this.notices});

  /// The work, the newest first. All of it is put away together.
  final List<Done> work;

  /// What everyone on the farm should know, the oldest first. Each stays until someone taps OK: who came or
  /// left, whose profile changed, who took over a session, who answered a question, and a dose that shows that
  /// something was sold too early.
  final List<Record> notices;
}

/// One thing that was done, as one line. A whole session is one thing, however many weights are in it.
class Done {
  const Done(this.record);

  /// The last record of it.
  final Record record;

  String? get session => record.session;
}

/// Says what someone looked at. It changes nothing on the farm. Because every record says what its phone
/// had at that moment, this one also says up to where the news was seen.
const _seen = 'news-seen';

/// The one notice that was put away, when it was only that one.
const _only = 'only';

/// What someone did in the app and not on the farm.
const _aboutTheApp = {_seen, 'feedback-asked', 'set-up-hidden'};

/// Too small to tell. An app that doesn't know a new kind of record does show it.
const _small = {
  ..._aboutTheApp,
  'session-asked',
  'session-ask-stopped',
  'person-renamed',
  'photo-changed',
  photoAdded,
  photoRemoved,
  'tag-colour-added',
  'product-added',
  'product-changed',
  'product-removed',
  'list-answered',
  'products-kept',
  // One line says how many weights a list had.
  oldWeights,
};

extension FarmNews on Farm {
  News newsFor(String person) => worked(('news', person), () {
    // Whoever joins gets the whole farm at once. What was there by then is no news.
    final joined = history(person).where((record) => record.kind == 'person-joined').toList();
    final looked = <Record>[], putAway = <Object?>{};
    for (final record in records.where((one) => one.kind == _seen && one.person == person)) {
      record.data[_only] == null ? looked.add(record) : putAway.add(record.data[_only]);
    }
    bool knew(List<Record> earlier, Record record) => earlier.any((one) => one.knew(record));

    final work = <Record>[], notices = <Record>[];
    for (final record in records) {
      if (knew(joined, record) || joined.contains(record)) continue;
      if (_isNotice(record)) {
        final forMe = record.answers == null || may(profileOf(person), Act.answerQuestions);
        if (forMe && _doneBy(record) != person && !putAway.contains(record.id)) notices.add(record);
      } else if (record.person != person && !_isSmall(record) && !knew(looked, record)) {
        work.add(record);
      }
    }
    // The seller has to know it too. It hangs on the dose, so that another dose tells it again.
    final early = {for (final one in soldTooEarly) one.dose};
    notices.addAll(early.where((dose) => !knew(joined, dose) && !putAway.contains(dose.id)));
    return News(work: summed(work), notices: notices);
  });

  /// The lines for these records, the newest first. What is too small to tell is left out.
  List<Done> summed(Iterable<Record> records) {
    final done = <String, Done>{};
    for (final record in records) {
      if (_isSmall(record)) continue;
      final one = record.session ?? record.id;
      // Taken out first, so that a session stands at its last record.
      done
        ..remove(one)
        ..[one] = Done(record);
    }
    return done.values.toList().reversed.toList();
  }

  /// A second answer to the same question doesn't count, so nobody has to hear of it.
  bool _isSmall(Record record) =>
      _small.contains(record.kind) ||
      record.kind == weightsLoaded && weightsIn(original(record)) == 0 ||
      record.answers != null && answer(record.answers!) != record;

  bool _isNotice(Record record) {
    if (record.answers != null) return answer(record.answers!) == record;
    // A new farm or session also says who is on it, but that is only its start.
    final starts = record.changes.any(
      (change) => change.what == What.type && (change.to == Type.farm || change.to == Type.session),
    );
    return !starts &&
        record.changes.any(
          (change) => switch (change.what) {
            What.profile => true,
            // Two people can take the same session without signal. Only one of them got it.
            What.recorder => whoRecords(change.of)?.since == record,
            What.left => now(change.of, What.profile) != null,
            _ => false,
          },
        );
  }

  /// Who has to be told is everyone else. A session is given up by the phone that had it, but it is the other
  /// person who took it.
  String _doneBy(Record record) =>
      record.changes.where((change) => change.what == What.recorder).firstOrNull?.to as String? ??
      record.person;

  /// Who took over a session, who had it until then, and which one it is. Null for any other record.
  ({String session, String by, String from})? takeover(Record record) {
    final taken = record.changes.where((change) => change.what == What.recorder).firstOrNull;
    if (taken == null) return null;
    final before = changes(taken.of, What.recorder).takeWhile((one) => one.record != record).lastOrNull;
    final by = taken.to as String, from = record.person == by ? before?.to as String? ?? '' : record.person;
    return (session: taken.of, by: by, from: from);
  }
}

extension NewsActions on FarmBook {
  /// Puts away what the others did so far.
  Future<void> newsSeen() async {
    // The diary stays small: nothing to put away is nothing to write down.
    if (farm.newsFor(me.person).work.isNotEmpty) await save(Act.own, (_) => const Entry(_seen));
  }

  /// Puts away one notice.
  Future<void> noticeSeen(Record notice) => save(Act.own, (_) => Entry(_seen, data: {_only: notice.id}));

  /// The records that the others can't see yet. What someone looked at is not worth counting.
  List<Record> get waiting => [
    for (final record in unsent)
      if (!_aboutTheApp.contains(record.kind)) record,
  ];
}
