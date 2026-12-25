import '../../farm/breed.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/in_and_out.dart';
import '../../farm/list/loads.dart';
import '../../farm/list/old_weights.dart';
import '../../farm/news.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import 'animal_words.dart';
import 'count_words.dart';
import 'event_words.dart';
import 'group_words.dart';
import 'question_words.dart';
import 'session_words.dart';

/// 3 changes by Ben.
String changesWords(Farm farm, List<Done> work) {
  final people = {for (final done in work) farm.personName(done.record.person)};
  final by = people.length > 2 ? '${people.length} people' : namesWords(people);
  return '${work.length == 1 ? '1 change' : '${work.length} changes'} by $by';
}

/// One thing that was done, with a small line below it that can be empty.
(String, String) doneWords(Farm farm, Done done, {required Day today}) {
  if (done.session != null) return _sessionWords(farm, farm.session(done.session!));
  final record = done.record, first = farm.original(record);
  if (record.corrects == null) return recordWords(farm, record, today);
  if (first.kind == weightsLoaded) return ('${recordWords(farm, first, today).$1}, taken back', '');
  if (first.kind == 'cattle-added') return ('${_cattle(first)} taken back', 'Added by mistake');
  final counts = record.data.isNotEmpty || record.changes.isNotEmpty;
  return (
    '${recordWords(farm, first, today).$1}, ${counts ? 'counts again' : 'undone'}',
    record.reason ?? '',
  );
}

/// What one record says that belongs to no session, and a small line that can be empty.
(String, String) recordWords(Farm farm, Record record, Day today) {
  if (eventWords(farm, record, today: today) case (final title, final lines)) {
    return (title, lines.join('. '));
  }
  Object? to(String what) => record.changes.where((one) => one.what == what).firstOrNull?.to;
  String? before(String what) {
    final of = record.changes.firstWhere((one) => one.what == what).of;
    return farm.before(record, of, what) as String?;
  }

  final name = '${to(What.name) ?? farm.now(record.about.firstOrNull ?? '', What.name) ?? ''}';
  final camp = farm.campName(to(What.camp) as String?);
  switch (record.kind) {
    case 'cattle-added':
      if (farm.fileOf(record) case final file?) return ('${_cattle(record)} loaded', 'From $file');
      final breed = Breed.fromData(to(What.breed))?.name ?? '';
      return (
        '${_cattle(record)} added',
        record.about.length == 1 ? animalWords(to(What.kind) as String? ?? '', breed) : '',
      );
    case 'cattle-sorted':
      final sorted = record.changes.where((one) => one.what == What.group).toList();
      final many = sorted.length > 1, group = to(What.group) as String?, from = before(What.group);
      final who = many ? cattleWords(sorted.length) : tagNow(farm, sorted.first.of);
      final from1 = many || from == null ? '' : 'From ${groupNow(farm, from)}';
      return group == null
          ? ('$who taken out of a group', from1)
          : ('$who moved to ${groupNow(farm, group)}', from1);
    case 'tag-changed':
      final old = before(What.tag) ?? '';
      return (old.isEmpty ? 'First tag ${to(What.tag)}' : '$old is now ${to(What.tag)}', record.reason ?? '');
    case 'breed-added':
      return ('Breed of ${tagNow(farm, record.about.first)}', breedWords(Breed.fromData(to(What.breed))!));
    case 'group-added':
      return ('${groupTitle(name)} made', camp.isEmpty ? '' : 'In $camp');
    case 'camp-added':
      return ('$name added', 'New camp');
    case 'group-renamed':
      return ('${groupTitle(before(What.name) ?? '')} is now ${groupTitle(name)}', 'New name');
    case 'camp-renamed':
      return ('${before(What.name) ?? ''} is now $name', 'New name');
    case 'group-moved':
      // Those that stayed behind can have got a new group, which has a camp too.
      final group = record.about.first;
      final moved = record.changes.lastWhere((one) => one.of == group && one.what == What.camp).to;
      final from = farm.campName(farm.before(record, group, What.camp) as String?);
      return (
        '${groupNow(farm, group)} moved to ${farm.campName(moved as String?)}',
        from.isEmpty ? '' : 'From $from',
      );
    case 'group-removed' || 'camp-removed':
      return ('${groupTitle(name)} removed', '');
    case 'farm-renamed':
      return ('The farm is now called $name', '');
    default:
      return (
        _isNotice(record) ? noticeWords(farm, record, me: '', today: today) : 'Update the app to see this',
        '',
      );
  }
}

(String, String) _sessionWords(Farm farm, Session? session) {
  if (session == null) return ('Update the app to see this', '');
  final results = [
    for (final animal in session.animals)
      for (final job in session.jobs) ?session.result(animal, job),
  ].length;
  final now = session.discarded ? 'discarded' : (session.open ? 'still busy' : 'finished');
  return (
    '${sessionName(farm, session)}, ${jobsWords(session)}',
    '${results == 1 ? '1 result' : '$results results'}, $now',
  );
}

/// 0450, or 12 cattle.
String _cattle(Record added) {
  final tags = [
    for (final change in added.changes)
      if (change.what == What.tag) '${change.to}',
  ];
  return tags.length == 1 ? tags.single : cattleWords(tags.length);
}

bool _isNotice(Record record) =>
    record.answers != null ||
    record.changes.any((one) => const {What.profile, What.recorder, What.left}.contains(one.what));

/// What everyone should know: Ben joined as foreman. [me] is who reads it.
String noticeWords(Farm farm, Record record, {required String me, required Day today}) {
  final by = farm.personName(record.person);
  if (record.answers != null) return '$by answered: ${answerWords(farm, record)}';
  if (farm.takeover(record) case final taken?) {
    final session = farm.session(taken.session),
        name = session == null ? 'a session' : sessionName(farm, session);
    final mine = taken.from == me ? '. What you saved is in it.' : '';
    return '${farm.personName(taken.by)} took over $name$mine';
  }
  final early = farm.soldTooEarly.where((one) => one.dose == record).toList();
  if (early.isNotEmpty) return soldTooEarlyWords(farm, early, today: today);
  final person = record.about.firstOrNull ?? '', who = person == me ? 'you' : farm.personName(person);
  final profile = record.changes.where((one) => one.what == What.profile).firstOrNull?.to;
  return switch (record.kind) {
    'person-joined' => '$by joined as ${_role(profile)}',
    'person-removed' => '$by took $who off the farm',
    'profile-changed' => '$by made $who ${_role(profile)}',
    _ => 'Update the app to see what $by did',
  };
}

String _role(Object? profile) => switch (profile) {
  'worker' => 'a worker',
  _ => '$profile',
};
