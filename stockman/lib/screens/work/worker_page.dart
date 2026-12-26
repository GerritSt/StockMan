import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../farm/work_done.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../settings/settings_page.dart';
import '../together/what_changed.dart';
import '../words/session_words.dart';
import 'new_session.dart';
import 'others_at_work.dart';
import 'session_page.dart';
import 'work_done_row.dart';
import 'work_tiles.dart';

/// The Work page of a worker: the open session, finding an animal, and what they did today.
class WorkerPage extends StatelessWidget {
  const WorkerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, book = scope.book;
    final open = farm.sessions.where((one) => book.mayRecordIn(one.id));
    final mine = farm.workDone.where(
      (work) => work.record.person == book.me.person && work.record.on == book.today,
    );
    return Scaffold(
      appBar: FarmHeader(tr('Work'), actions: [FindTagButton(), SettingsButton()]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const WhatChanged(),
          for (final session in open) _OpenSession(farm, session),
          const OthersAtWork(),
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 14, Look.boxSide, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                if (open.isEmpty)
                  FilledButton(
                    onPressed: () => openNewSession(context),
                    child: Text(tr('Start new session')),
                  ),
                OutlinedButton.icon(
                  onPressed: () => openFindTag(context),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                  icon: const Icon(Icons.search),
                  label: Text(tr('Find an animal')),
                ),
              ],
            ),
          ),
          const WorkTiles(),
          PartHeading(tr('My work today')),
          if (mine.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 14),
              child: Text(tr('Nothing yet'), style: Look.plain.copyWith(color: Look.quiet)),
            ),
          for (final work in mine) WorkDoneRow(work),
        ],
      ),
    );
  }
}

/// The session this person records in, with how far it is.
class _OpenSession extends StatelessWidget {
  const _OpenSession(this.farm, this.session);

  final Farm farm;
  final Session session;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(Look.boxSide, 14, Look.boxSide, 0),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      border: Border.all(color: Look.main, width: 2),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(tr('Open session'), style: Look.plain.copyWith(color: Look.quiet)),
        Text(sessionName(farm, session), style: Look.sheetTitle),
        Text(jobsTitle(session), style: Look.plain),
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 4),
          child: LinearProgressIndicator(
            value: session.animals.isEmpty ? 0 : cattleDone(session) / session.animals.length,
            minHeight: 5,
            borderRadius: BorderRadius.circular(4),
            color: Look.done,
            backgroundColor: Look.line,
          ),
        ),
        Text(progressWords(session), style: Look.plain.copyWith(color: Look.quiet)),
        const SizedBox(height: 10),
        FilledButton(onPressed: () => openSession(context, session.id), child: Text(tr('Continue'))),
      ],
    ),
  );
}
