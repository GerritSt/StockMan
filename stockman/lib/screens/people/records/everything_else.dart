import '../../../farm/farm.dart';
import '../../../farm/jobs/all_jobs.dart';
import '../../../farm/jobs/dose.dart';
import '../../../farm/jobs/weigh.dart';
import '../../../farm/list/old_weights.dart';
import '../../../farm/people.dart';
import '../../../farm/photos.dart';
import '../../../farm/record.dart';
import '../../../farm/records_out.dart';
import '../../../farm/sessions.dart';
import '../../../output/farm_file.dart';
import '../../../words/words.dart';
import '../../herd/animal_history.dart';
import '../../words/count_words.dart';
import '../../words/news_words.dart';
import '../../words/session_words.dart';

/// So far back that every day in the file is written out, and never as Today.
const _longAgo = Day('0001-01-01');

/// What the app itself keeps, and what stands in another line already.
const _notTold = {
  'farm-started', 'news-seen', 'feedback-asked', 'set-up-hidden', 'session-asked', 'session-ask-stopped', //
  'session-given-up',
  'person-renamed',
  'photo-changed',
  // An Excel file has no place for a photo.
  photoAdded,
  photoRemoved,
  'tag-colour-added',
  'product-added',
  'product-changed',
  'product-removed',
  'list-answered',
  'products-kept',
  'bottle-changed',
  'mark-changed',
  'session-jobs-added',
  oldWeightWrong,
  'session-animal-added', 'session-discarded',
};

/// Everything that is no weight and no medicine, the last day first: births, moves, sales, checks and more.
/// A weight or a dose that was corrected or taken back is told here too, so that nothing goes without a word.
FileSheet everythingElse(Farm farm) {
  final told = <(int, Record, List<List<Object>>)>[];
  for (final (place, record) in farm.records.indexed) {
    if (record.corrects != null || _notTold.contains(record.kind)) continue;
    // What only keeps the questions of a list says nothing.
    if (record.kind == weightsLoaded && weightsIn(record) == 0) continue;
    final by = farm.personName(whoWrote(farm, record).person);
    final lines = [
      for (final (tag, what, more) in _tell(farm, record)) <Object>[tag, record.on.text, what, more, by],
    ];
    told.add((place, record, lines));
  }
  told.sort((a, b) {
    final byDay = b.$2.on.text.compareTo(a.$2.on.text);
    return byDay != 0 ? byDay : b.$1.compareTo(a.$1);
  });
  final rows = [for (final (_, _, lines) in told) ...lines];
  return FileSheet(
    id: 'Everything else',
    name: tr('Everything else'),
    says: rows.length == 1
        ? tr('1 birth, move, sale or other thing')
        : tr('{n} births, moves, sales and more', {'n': rows.length}),
    columns: [fileColumn('Tag'), fileColumn('Day'), fileColumn('What'), fileColumn('More'), fileColumn('By')],
    rows: rows,
  );
}

typedef _Line = (String tag, String what, String more);

List<_Line> _tell(Farm farm, Record record) {
  if (_isElsewhere(farm, record)) return const [];
  if (record.kind == 'session-started') {
    final session = farm.session(record.session!)!;
    final now = session.discarded ? tr('Discarded') : (session.open ? tr('Still busy') : tr('Finished'));
    final cattle = cattleWords(session.animals.length);
    return [('', '${sessionName(farm, session)}, ${jobsWords(session)}', '$cattle. $now')];
  }
  String more(List<String> lines, {String? animal}) =>
      [?undoneWords(farm, record, animal: animal), ...lines].where((line) => line.isNotEmpty).join('. ');
  final lines = [
    // The cattle of a dip stand on the sheet with medicine.
    for (final animal in record.kind == 'dipped' ? const <String>{} : _animalsOf(farm, record))
      if (toldOf(farm, record, animal, _longAgo) case (final what, final said))
        (farm.now(animal, What.tag) as String? ?? '', what, more(said, animal: animal)),
  ];
  if (lines.isEmpty && record.kind == oldWeights) return const [];
  // A group that moved is one line, and those of it that stayed behind have their own.
  if (lines.isNotEmpty && record.kind != 'group-moved') return lines;
  final ofSession = record.session != null && lines.isEmpty;
  if (ofSession) return const [];
  final (what, said) = recordWords(farm, record, _longAgo);
  return [
    ('', what, more([said])),
    ...lines,
  ];
}

/// Whether it is a weight or a dose that stands in its own sheet, with nothing more to say about it.
bool _isElsewhere(Farm farm, Record record) {
  final counts = !farm.wasDiscarded(record) && !farm.wasTakenBack(record);
  final job = jobOf(record.kind);
  if (job is Weigh || job is Dose) return counts && farm.corrections(record).isEmpty;
  // A visit of the vet is more than its medicine. So is a treatment with a day to look again, and a dip that
  // some did not get.
  if (!counts || record.kind == 'vet-visited' || !farm.isMedicine(record)) return false;
  return record.data['notDipped'] == null && !record.changes.any((one) => one.what == What.check);
}

/// The animals that a record tells something about. An animal that was added on two phones counts once.
Set<String> _animalsOf(Farm farm, Record record) {
  // An old weight stands on the sheet with weights, unless it was found wrong.
  if (record.kind == oldWeights) {
    return {
      for (final id in record.about)
        if (farm.oldWeightFoundWrong(record, id) != null) farm.now(id, What.sameAs) as String? ?? id,
    };
  }
  // The mother of a weaned calf has no line of her own.
  final weaned = record.kind == 'weaned', skipped = record.data['skipped'];
  final about = {
    if (!weaned) ...record.about,
    for (final change in record.changes) change.of,
    if (skipped is Map)
      for (final animals in skipped.values) ...(animals as List).cast<String>(),
  };
  return {
    for (final id in about)
      if (farm.now(id, What.type) == Type.animal || farm.now(id, What.sameAs) != null)
        farm.now(id, What.sameAs) as String? ?? id,
  };
}

/// A column that keeps its English name on the phone, with the heading in the language of this person.
FileColumn fileColumn(String id, [String? heading]) => FileColumn(id, tr(heading ?? id));
