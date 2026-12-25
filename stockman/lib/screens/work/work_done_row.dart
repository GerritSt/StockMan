import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/list/loads.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../farm/work_done.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/day_row.dart';
import '../look/header.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/event_words.dart';
import '../words/group_words.dart';
import '../words/session_words.dart';
import '../words/who_words.dart';
import 'session_page.dart';
import 'vet/visit_sheet.dart';

/// One piece of finished work, with who did it and when. A tap opens it when it was a session.
class WorkDoneRow extends StatelessWidget {
  const WorkDoneRow(this.work, {super.key});

  final WorkDone work;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final (title, lines) = work.load == null
        ? eventWords(farm, work.record, today: today) ?? _told(farm)
        : _told(farm);
    return DayRow(
      day: dayWords(work.day, today: today),
      title: title,
      lines: [...lines, ?whoWords(farm, work.record, today: today)].where((line) => line.isNotEmpty).toList(),
      onTap: switch (work) {
        WorkDone(:final session?) => () => openSession(context, session),
        WorkDone(record: Record(kind: 'vet-visited', :final id)) => () => openVisit(context, id),
        _ => null,
      },
    );
  }

  (String, List<String>) _told(Farm farm) {
    final record = work.record, group = work.group;
    if (work.session case final id?) {
      final session = farm.session(id)!;
      return ('${sessionName(farm, session)}, ${jobsWords(session)}', [cattleWords(session.animals.length)]);
    }
    final name = group == null ? '' : groupTitle(farm.then(record, group, What.name) as String? ?? '');
    return switch (record.kind) {
      'group-moved' => (
        tr('{name} moved to {camp}', {
          'name': name,
          'camp': farm.campName(farm.then(record, group!, What.camp) as String?),
        }),
        [
          [cattleWords(_inGroupThen(farm, group)), ?_fromCamp(farm, group)].join(', '),
        ],
      ),
      'cattle-sorted' => (
        group == null
            ? tr('{cattle} taken out of a group', {'cattle': cattleWords(work.cattle)})
            : tr('{cattle} put in {name}', {'cattle': cattleWords(work.cattle), 'name': name}),
        const [],
      ),
      _ when farm.loadWith(record) != null => (
        tr('{brought} loaded', {'brought': broughtWords(work.cattle, farm.loadWith(record)!.weights)}),
        [
          tr('From {file}', {'file': farm.fileOf(record)}),
        ],
      ),
      _ => (
        tr('{cattle} added', {'cattle': cattleWords(work.cattle)}),
        [
          if (group != null) tr('In {name}', {'name': name}),
        ],
      ),
    };
  }

  int _inGroupThen(Farm farm, String group) =>
      farm.cattle.where((animal) => farm.then(work.record, animal.id, What.group) == group).length;

  String? _fromCamp(Farm farm, String group) {
    final before = farm.before(work.record, group, What.camp) as String?;
    return before == null ? null : tr('from {camp}', {'camp': farm.campName(before)});
  }
}

/// Opens the list of everything that was done.
Future<void> openEarlierWork(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EarlierWorkPage()));

/// Everything that was done on the farm, the newest first.
class EarlierWorkPage extends StatelessWidget {
  const EarlierWorkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final done = FarmScope.of(context).farm.workDone;
    return Scaffold(
      appBar: FarmHeader(tr('Earlier work')),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 16),
        itemCount: done.length,
        itemBuilder: (context, index) => WorkDoneRow(done[index]),
      ),
    );
  }
}
