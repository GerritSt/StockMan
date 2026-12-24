import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import '../words/question_words.dart';
import '../work/session_page.dart';
import '../work/work_page.dart';

/// What was done with a group: moves, new names, cattle that came in, and sessions. The newest first.
class GroupHistory extends StatelessWidget {
  const GroupHistory(this.group, {super.key});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final lines = _lines(farm);
    // A move of last week that is written down today stands at last week. The number keeps lines of the
    // same day in their order.
    final order = [for (var i = 0; i < lines.length; i++) i]
      ..sort((a, b) {
        final byDay = lines[b].day.text.compareTo(lines[a].day.text);
        return byDay != 0 ? byDay : a.compareTo(b);
      });
    return Column(
      children: [
        for (final i in order)
          _Row(
            lines[i],
            day: dayWords(lines[i].day, today: scope.book.today),
            onTap: lines[i].session == null ? null : () => openSession(context, lines[i].session!),
          ),
      ],
    );
  }

  /// One line for each thing that was done, the newest first. Tags that one person put in one after another
  /// on the same day are one line together.
  List<_Line> _lines(Farm farm) {
    final lines = <_Line>[];
    Record? before;
    var together = 0;
    for (final record in farm.records) {
      if (farm.wasDiscarded(record)) continue;
      final came = _cameIn(farm, record);
      if (came > 0) {
        final goesOn = before != null && before.person == record.person && before.on == record.on;
        if (goesOn) lines.removeLast();
        together = goesOn ? together + came : came;
        before = record;
        lines.add(_Line(record.on, '${cattleWords(together)} put in ${_nameThen(farm, record)}', '', null));
      } else if (record.about.contains(group.id)) {
        before = null;
        lines.add(_line(farm, record));
      }
    }
    return lines.reversed.toList();
  }

  /// How many cattle this record put in the group, from the herd or as new ones. Not what was taken back.
  int _cameIn(Farm farm, Record record) => switch (record.kind) {
    'cattle-sorted' || 'cattle-added' when farm.latest(record) == record =>
      record.changes.where((one) => one.what == What.group && one.to == group.id).length,
    _ => 0,
  };

  String _nameThen(Farm farm, Record record) =>
      groupTitle(farm.then(record, group.id, What.name) as String? ?? '');

  _Line _line(Farm farm, Record record) {
    final id = group.id;
    final name = _nameThen(farm, record);
    final camp = farm.campName(farm.then(record, id, What.camp) as String?);
    // With one person on the farm, who did it says nothing.
    final by = farm.people.length > 1 ? farm.personName(record.person) : '';
    _Line line(String title, [String small = '']) =>
        _Line(record.on, title, [small, by].where((words) => words.isNotEmpty).join('\n'), record.session);

    switch (record.kind) {
      case 'group-added':
        return line('$name made', camp.isEmpty ? '' : 'In $camp');
      case 'group-renamed':
        final before = _before(farm, record, What.name);
        return line(before == null ? 'Now $name' : '${groupTitle(before)} is now $name', 'New name');
      case 'question-answered':
        final (title, small) = answerHistory(farm, record);
        return line(title, small);
      case 'group-moved' when record.about.first == id:
        final from = farm.campName(_before(farm, record, What.camp));
        final stayed = _stayed(record);
        return line(
          '$name moved to $camp',
          [
            if (from.isNotEmpty) 'From $from',
            if (stayed > 0) '${cattleWords(stayed)} stayed behind',
          ].join('. '),
        );
      case 'group-moved':
        // This is the group in which the others stayed behind.
        final moved = groupTitle(farm.then(record, record.about.first, What.name) as String? ?? '');
        return line('${cattleWords(_stayed(record))} stayed behind', 'From $moved');
      case 'session-started':
        final session = farm.session(record.session!)!;
        final jobs = session.jobs.map((job) => jobTitle(job.id).toLowerCase()).join(' and ');
        return line('${sessionName(farm, session)}, $jobs', cattleWords(session.animals.length));
      default:
        return line('Update the app to see this');
    }
  }

  /// A move names the group, its new camp, and only when some stayed, the other group and those animals.
  int _stayed(Record move) => move.about.length > 3 ? move.about.length - 3 : 0;

  /// What the group had just before this record, as far as that phone knew.
  String? _before(Farm farm, Record record, String what) =>
      farm.changes(group.id, what).where((one) => record.knew(one.record)).lastOrNull?.to as String?;
}

class _Line {
  const _Line(this.day, this.title, this.small, this.session);

  final Day day;
  final String title, small;

  /// The session to open, when it was one.
  final String? session;
}

class _Row extends StatelessWidget {
  const _Row(this.line, {required this.day, required this.onTap});

  final _Line line;
  final String day;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 74,
            child: Text(day, style: Look.plain.copyWith(color: Look.quiet)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.title, style: Look.strong),
                if (line.small.isNotEmpty) Text(line.small, style: Look.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
