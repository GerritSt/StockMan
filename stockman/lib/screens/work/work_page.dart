import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../farm/work_done.dart';
import '../farm_scope.dart';
import '../herd/from_list/list_questions.dart';
import '../herd/herd_page.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../people/profile_page.dart';
import '../together/question_cards.dart';
import '../together/what_changed.dart';
import '../words/session_words.dart';
import 'count_waiting.dart';
import 'first_job_rows.dart';
import 'new_session.dart';
import 'others_at_work.dart';
import 'session_page.dart';
import 'vet/vet_visit_page.dart';
import 'vet/visit_sheet.dart';
import 'work_done_row.dart';
import 'worker_page.dart';

/// Where work starts and goes on, what needs attention, and what was done.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    // This page is there as long as the farm is open, also below other pages.
    GivesUp(scope.book);
    // Whoever only does the work gets a page with only their own.
    if (!scope.can(Act.changeHerd)) return const WorkerPage();
    final mine = farm.sessions.where((one) => scope.book.mayRecordIn(one.id));
    final done = farm.workDone;
    return Scaffold(
      appBar: const FarmHeader('Work', actions: [FindTagButton(), ProfileButton()]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const WhatChanged(),
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 14, Look.boxSide, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                for (final session in mine)
                  FilledButton(
                    onPressed: () => openSession(context, session.id),
                    child: Text(
                      'Continue ${sessionName(farm, session)}, ${progressWords(session)}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (mine.isEmpty && scope.can(Act.recordWork))
                  FilledButton(
                    onPressed: () => openNewSession(context),
                    child: const Text('Start new session'),
                  ),
                if (scope.can(Act.recordWork))
                  OutlinedButton.icon(
                    onPressed: () => openVetVisit(context),
                    icon: const Icon(vetSign),
                    label: const Text('Vet\'s visit'),
                  ),
              ],
            ),
          ),
          const OthersAtWork(),
          CountWaiting(
            builder: (waiting) => PartHeading('Needs attention', number: waiting == 0 ? null : waiting),
          ),
          const QuestionCards(),
          const ListQuestionRows(),
          const ReportsToCome(),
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
          for (final work in done.take(3)) WorkDoneRow(work),
          if (done.length > 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: TextButton(
                onPressed: () => openEarlierWork(context),
                child: const Text('All earlier work'),
              ),
            ),
        ],
      ),
    );
  }
}
