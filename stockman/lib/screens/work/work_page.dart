import 'package:flutter/material.dart';

import '../../farm/farm.dart';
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
import '../words/job_words.dart';
import '../words/session_words.dart';
import 'new_session.dart';
import 'session_page.dart';

export '../words/session_words.dart';

/// Where work starts and goes on, what needs attention, and what was done.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final mine = farm.sessions.where((one) => one.open && one.recorder == scope.book.me.person);
    final attention = attentionCount(scope);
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
          PartHeading('Needs attention', number: attention == 0 ? null : attention),
          const QuestionCards(),
          if (attention == 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 14),
              child: Text('Nothing needs attention', style: Look.plain.copyWith(color: Look.quiet)),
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
