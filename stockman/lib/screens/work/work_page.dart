import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../together/question_cards.dart';
import '../together/what_changed.dart';
import '../words/job_words.dart';
import 'new_session.dart';
import 'session_page.dart';

/// Open work, and where new work starts.
class WorkPage extends StatelessWidget {
  const WorkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context);
    return Scaffold(
      appBar: const FarmHeader('Work'),
      body: ListView(
        children: [
          const QuestionCards(),
          const WhatChanged(),
          for (final session in scope.farm.sessions.where((session) => session.open))
            ListTile(
              title: Text(session.jobs.map((job) => jobTitle(job.id)).join(' and ')),
              subtitle: Text(session.day.text),
              onTap: () => openSession(context, session.id),
            ),
        ],
      ),
      floatingActionButton: scope.can(Act.recordWork)
          ? FloatingActionButton.extended(
              onPressed: () => openNewSession(context),
              label: const Text('New session'),
            )
          : null,
    );
  }
}
