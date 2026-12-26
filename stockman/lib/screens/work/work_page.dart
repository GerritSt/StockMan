import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../farm/work_done.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../settings/settings_page.dart';
import '../together/what_changed.dart';
import '../words/session_words.dart';
import 'attention_list.dart';
import 'new_session.dart';
import 'others_at_work.dart';
import 'session_page.dart';
import 'work_done_row.dart';
import 'work_tiles.dart';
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
      appBar: FarmHeader(tr('Work'), actions: [FindTagButton(), SettingsButton()]),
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
                      tr('Continue {session}, {progress}', {
                        'session': sessionName(farm, session),
                        'progress': progressWords(session),
                      }),
                      textAlign: TextAlign.center,
                    ),
                  ),
                if (mine.isEmpty && scope.can(Act.recordWork))
                  FilledButton(
                    onPressed: () => openNewSession(context),
                    child: Text(tr('Start new session')),
                  ),
              ],
            ),
          ),
          const WorkTiles(),
          const OthersAtWork(),
          const AttentionList(),
          if (done.isNotEmpty) PartHeading(tr('Done')),
          for (final work in done.take(3)) WorkDoneRow(work),
          if (done.length > 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: WordButton(tr('All earlier work'), onPressed: () => openEarlierWork(context)),
            ),
        ],
      ),
    );
  }
}
