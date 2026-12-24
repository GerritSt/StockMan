import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/job.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../together/question_cards.dart';
import '../together/what_changed.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import 'count_waiting.dart';
import 'first_job_rows.dart';
import 'new_session.dart';
import 'session_page.dart';

/// Where work starts and goes on, what needs attention, and what was done.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final mine = farm.sessions.where((one) => one.open && one.recorder == scope.book.me.person);
    final done = farm.sessions.where((one) => !one.open).take(3);
    return Scaffold(
      appBar: const FarmHeader('Work', actions: [FindTagButton()]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 14, Look.boxSide, 0),
            child: Column(
              spacing: 10,
              children: [
                for (final session in mine)
                  FilledButton(
                    onPressed: () => openSession(context, session.id),
                    child: Text(_goOn(farm, session), textAlign: TextAlign.center),
                  ),
                if (mine.isEmpty && scope.can(Act.recordWork))
                  FilledButton(
                    onPressed: () => openNewSession(context),
                    child: const Text('Start new session'),
                  ),
              ],
            ),
          ),
          const WhatChanged(),
          CountWaiting(
            builder: (waiting) => PartHeading('Needs attention', number: waiting == 0 ? null : waiting),
          ),
          const QuestionCards(),
          const FirstJobRows(),
          CountWaiting(
            builder: (waiting) => waiting > 0
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 14),
                    child: Text('Nothing needs attention', style: Look.plain.copyWith(color: Look.quiet)),
                  ),
          ),
          if (done.isNotEmpty) const PartHeading('Done'),
          for (final session in done)
            _DoneRow(
              day: dayWords(session.day, today: scope.book.today),
              title: '${sessionName(farm, session)}, ${_jobs(session)}',
              line: cattleWords(session.animals.length),
              onTap: () => openSession(context, session.id),
            ),
        ],
      ),
    );
  }

  String _goOn(Farm farm, Session session) {
    final done = session.animals.where((animal) => session.jobs.every((job) => _has(session, animal, job)));
    return 'Continue ${sessionName(farm, session)}, ${done.length} of ${session.animals.length} done';
  }

  bool _has(Session session, String animal, Job job) => session.result(animal, job) != null;

  String _jobs(Session session) => session.jobs.map((job) => jobTitle(job.id).toLowerCase()).join(' and ');
}

/// A session is called after its groups: Group 1, Groups 1 and 2, or 4 groups. Cattle without a group can
/// have a session too.
String sessionName(Farm farm, Session session) {
  final names = [for (final id in session.groups) farm.group(id)?.name ?? ''];
  if (names.isEmpty) return 'Cattle without a group';
  if (names.length == 1) return groupTitle(names.single);
  if (names.length > 3 || names.any((name) => int.tryParse(name) == null)) return groupWords(names.length);
  return 'Groups ${names.take(names.length - 1).join(', ')} and ${names.last}';
}

class _DoneRow extends StatelessWidget {
  const _DoneRow({required this.day, required this.title, required this.line, required this.onTap});

  final String day, title, line;
  final VoidCallback onTap;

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
                Text(title, style: Look.strong),
                Text(line, style: Look.small),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
