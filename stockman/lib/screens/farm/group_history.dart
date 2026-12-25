import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/day_row.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/event_words.dart';
import '../words/group_words.dart';
import '../words/question_words.dart';
import '../words/session_words.dart';
import '../words/who_words.dart';
import '../work/session_page.dart';

/// What was done with a group: moves, new names, cattle that came in, and sessions. The newest first.
class GroupHistory extends StatelessWidget {
  const GroupHistory(this.group, {super.key});

  final Group group;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final lines = _lines(farm, scope.book.today);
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
          DayRow(
            day: dayWords(lines[i].day, today: scope.book.today),
            title: lines[i].title,
            lines: lines[i].lines,
            onTap: lines[i].session == null ? null : () => openSession(context, lines[i].session!),
          ),
      ],
    );
  }

  /// One line for each thing that was done, the newest first. Tags that one person put in one after another
  /// on the same day are one line together.
  List<_Line> _lines(Farm farm, Day today) {
    final lines = <_Line>[];
    Record? before;
    var together = 0;
    for (final record in farm.records) {
      if (farm.wasDiscarded(record) || farm.wasTakenBack(record)) continue;
      final came = _cameIn(farm, record);
      if (came > 0) {
        final goesOn = before != null && before.person == record.person && before.on == record.on;
        if (goesOn) lines.removeLast();
        together = goesOn ? together + came : came;
        before = record;
        lines.add(
          _Line(
            record.on,
            tr('{cattle} put in {nameThen}', {
              'cattle': cattleWords(together),
              'nameThen': _nameThen(farm, record),
            }),
            [?whoWords(farm, record, today: today)],
            null,
          ),
        );
      } else if (record.about.contains(group.id)) {
        before = null;
        lines.add(_line(farm, record, today));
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

  _Line _line(Farm farm, Record record, Day today) {
    final id = group.id;
    final name = _nameThen(farm, record);
    final camp = farm.campName(farm.then(record, id, What.camp) as String?);
    _Line line(String title, [String small = '']) => _Line(record.on, title, [
      if (small.isNotEmpty) small,
      ?whoWords(farm, record, today: today),
    ], record.session);

    switch (record.kind) {
      case 'group-added':
        return line(tr('{name} made', {'name': name}), camp.isEmpty ? '' : tr('In {camp}', {'camp': camp}));
      case 'group-renamed':
        final before = farm.before(record, group.id, What.name) as String?;
        return line(
          before == null
              ? tr('Now {name}', {'name': name})
              : tr('{group} is now {name}', {'group': groupTitle(before), 'name': name}),
          tr('New name'),
        );
      case 'question-answered':
        final (title, small) = answerHistory(farm, record);
        return line(title, small);
      case 'group-moved' when record.about.first == id:
        final from = farm.campName(farm.before(record, group.id, What.camp) as String?);
        final stayed = _stayed(record);
        return line(
          tr('{name} moved to {camp}', {'name': name, 'camp': camp}),
          [
            if (from.isNotEmpty) tr('From {from}', {'from': from}),
            if (stayed > 0) tr('{cattle} stayed behind', {'cattle': cattleWords(stayed)}),
          ].join('. '),
        );
      case 'group-moved':
        // This is the group in which the others stayed behind.
        final moved = groupTitle(farm.then(record, record.about.first, What.name) as String? ?? '');
        return line(
          tr('{cattle} stayed behind', {'cattle': cattleWords(_stayed(record))}),
          tr('From {moved}', {'moved': moved}),
        );
      case 'session-started':
        final session = farm.session(record.session!)!;
        return line(
          '${sessionName(farm, session)}, ${jobsWords(session)}',
          cattleWords(session.animals.length),
        );
      default:
        if (eventWords(farm, record, today: today) case (final title, final lines)) {
          return _Line(record.on, title, [...lines, ?whoWords(farm, record, today: today)], null);
        }
        return line(tr('Update the app to see this'));
    }
  }

  /// A move names the group, its new camp, and only when some stayed, the other group and those animals.
  int _stayed(Record move) => move.about.length > 3 ? move.about.length - 3 : 0;
}

class _Line {
  const _Line(this.day, this.title, this.lines, this.session);

  final Day day;
  final String title;

  /// Small ones below it, such as who did it.
  final List<String> lines;

  /// The session to open, when it was one.
  final String? session;
}
