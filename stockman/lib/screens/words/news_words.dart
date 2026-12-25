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
import '../../words/words.dart';
import 'animal_words.dart';
import 'count_words.dart';
import 'event_words.dart';
import 'group_words.dart';
import 'question_words.dart';
import 'session_words.dart';

/// 3 changes by Ben.
String changesWords(Farm farm, List<Done> work) {
  final people = {for (final done in work) farm.personName(done.record.person)};
  final by = people.length > 2 ? tr('{n} people', {'n': people.length}) : namesWords(people);
  return work.length == 1
      ? tr('1 change by {by}', {'by': by})
      : tr('{n} changes by {by}', {'n': work.length, 'by': by});
}

/// One thing that was done, with a small line below it that can be empty.
(String, String) doneWords(Farm farm, Done done, {required Day today}) {
  if (done.session != null) return _sessionWords(farm, farm.session(done.session!));
  final record = done.record, first = farm.original(record);
  if (record.corrects == null) return recordWords(farm, record, today);
  if (first.kind == weightsLoaded) {
    return (tr('{record}, taken back', {'record': recordWords(farm, first, today).$1}), '');
  }
  if (first.kind == 'cattle-added') {
    return (tr('{cattle} taken back', {'cattle': _cattle(first)}), tr('Added by mistake'));
  }
  final counts = record.data.isNotEmpty || record.changes.isNotEmpty;
  return (
    '${recordWords(farm, first, today).$1}, ${counts ? tr('counts again') : tr('undone')}',
    said(record.reason ?? ''),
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
      if (farm.fileOf(record) case final file?) {
        return (tr('{cattle} loaded', {'cattle': _cattle(record)}), tr('From {file}', {'file': file}));
      }
      final breed = Breed.fromData(to(What.breed))?.name ?? '';
      return (
        tr('{cattle} added', {'cattle': _cattle(record)}),
        record.about.length == 1 ? animalWords(to(What.kind) as String? ?? '', breed) : '',
      );
    case 'cattle-sorted':
      final sorted = record.changes.where((one) => one.what == What.group).toList();
      final many = sorted.length > 1, group = to(What.group) as String?, from = before(What.group);
      final who = many ? cattleWords(sorted.length) : tagNow(farm, sorted.first.of);
      final from1 = many || from == null ? '' : tr('From {group}', {'group': groupNow(farm, from)});
      return group == null
          ? (tr('{who} taken out of a group', {'who': who}), from1)
          : (tr('{who} moved to {group}', {'who': who, 'group': groupNow(farm, group)}), from1);
    case 'tag-changed':
      final old = before(What.tag) ?? '';
      return (
        old.isEmpty
            ? tr('First tag {to}', {'to': to(What.tag)})
            : tr('{old} is now {to}', {'old': old, 'to': to(What.tag)}),
        said(record.reason ?? ''),
      );
    case 'breed-added':
      return (
        tr('Breed of {tag}', {'tag': tagNow(farm, record.about.first)}),
        breedWords(Breed.fromData(to(What.breed))!),
      );
    case 'group-added':
      return (
        tr('{group} made', {'group': groupTitle(name)}),
        camp.isEmpty ? '' : tr('In {camp}', {'camp': camp}),
      );
    case 'camp-added':
      return (tr('{name} added', {'name': name}), tr('New camp'));
    case 'group-renamed':
      return (
        tr('{group} is now {group2}', {
          'group': groupTitle(before(What.name) ?? ''),
          'group2': groupTitle(name),
        }),
        tr('New name'),
      );
    case 'camp-renamed':
      return (
        tr('{before} is now {name}', {'before': before(What.name) ?? '', 'name': name}),
        tr('New name'),
      );
    case 'group-moved':
      // Those that stayed behind can have got a new group, which has a camp too.
      final group = record.about.first;
      final moved = record.changes.lastWhere((one) => one.of == group && one.what == What.camp).to;
      final from = farm.campName(farm.before(record, group, What.camp) as String?);
      return (
        tr('{group} moved to {camp}', {
          'group': groupNow(farm, group),
          'camp': farm.campName(moved as String?),
        }),
        from.isEmpty ? '' : tr('From {from}', {'from': from}),
      );
    case 'group-removed' || 'camp-removed':
      return (tr('{group} removed', {'group': groupTitle(name)}), '');
    case 'farm-renamed':
      return (tr('The farm is now called {name}', {'name': name}), '');
    default:
      return (
        _isNotice(record)
            ? noticeWords(farm, record, me: '', today: today)
            : tr('Update the app to see this'),
        '',
      );
  }
}

(String, String) _sessionWords(Farm farm, Session? session) {
  if (session == null) return (tr('Update the app to see this'), '');
  final results = [
    for (final animal in session.animals)
      for (final job in session.jobs) ?session.result(animal, job),
  ].length;
  final now = session.discarded ? tr('discarded') : (session.open ? tr('still busy') : tr('finished'));
  return (
    '${sessionName(farm, session)}, ${jobsWords(session)}',
    '${results == 1 ? tr('1 result') : tr('{results} results', {'results': results})}, $now',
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
  if (record.answers != null) {
    return tr('{by} answered: {answer}', {'by': by, 'answer': answerWords(farm, record)});
  }
  if (farm.takeover(record) case final taken?) {
    final session = farm.session(taken.session),
        name = session == null ? tr('a session') : sessionName(farm, session);
    final mine = taken.from == me ? tr('. What you saved is in it.') : '';
    return tr('{person} took over {name}{mine}', {
      'person': farm.personName(taken.by),
      'name': name,
      'mine': mine,
    });
  }
  final early = farm.soldTooEarly.where((one) => one.dose == record).toList();
  if (early.isNotEmpty) return soldTooEarlyWords(farm, early, today: today);
  final person = record.about.firstOrNull ?? '', who = person == me ? tr('you') : farm.personName(person);
  final profile = record.changes.where((one) => one.what == What.profile).firstOrNull?.to;
  return switch (record.kind) {
    'person-joined' => tr('{by} joined as {role}', {'by': by, 'role': _role(profile)}),
    'person-removed' => tr('{by} took {who} off the farm', {'by': by, 'who': who}),
    'profile-changed' => tr('{by} made {who} {role}', {'by': by, 'who': who, 'role': _role(profile)}),
    _ => tr('Update the app to see what {by} did', {'by': by}),
  };
}

String _role(Object? profile) => switch (profile) {
  'worker' => tr('a worker'),
  'farmer' => tr('farmer'),
  'foreman' => tr('foreman'),
  _ => '$profile',
};
