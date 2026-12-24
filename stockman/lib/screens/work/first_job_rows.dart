import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/first_jobs.dart';
import '../../farm/jobs/vaccinate.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/look.dart';
import '../words/group_words.dart';
import '../people/feedback.dart';
import 'count_waiting.dart';
import 'new_session.dart';
import 'session_page.dart';

/// The small jobs on the sample farm that are still to do, for Needs attention.
class FirstJobRows extends StatelessWidget {
  const FirstJobRows({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: FarmScope.of(context).seen,
    builder: (context, _, _) => Column(
      children: [
        for (final job in firstJobsOf(FarmScope.of(context)))
          switch (job) {
            FirstJob.find0017 => _Row('Find 0017', 'There is also a 17', onTap: () => openFindTag(context)),
            FirstJob.weighAndVaccinate => _Row(
              'Weigh and vaccinate ${_group(FarmScope.of(context).farm)}',
              'Type any weights',
              onTap: () => _weighAndVaccinate(context),
            ),
            FirstJob.correctAndFinish => _Row(
              'Correct one weight and finish',
              'In the same session',
              onTap: () => _weighAndVaccinate(context),
            ),
            FirstJob.tellUs => _Row(
              'Tell us what you think',
              'You tried all three',
              onTap: () => _tellUs(context),
            ),
          },
      ],
    ),
  );

  /// The row goes as soon as the question is open. Feedback can always be sent from the profile.
  Future<void> _tellUs(BuildContext context) async {
    final book = FarmScope.of(context).book;
    openFeedback(context);
    try {
      await book.askedWhatYouThink();
    } on FarmProblem {
      // The phone is full. The row stays, and what they type can still be sent.
    }
  }

  String _group(Farm farm) => switch (farm.groupToTry) {
    final group? => groupTitle(group.name),
    null => 'a group',
  };

  /// Goes on with the open session, or gets a new one ready.
  Future<void> _weighAndVaccinate(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final open = farm.sessions.where((one) => one.open && one.recorder == scope.book.me.person).firstOrNull;
    if (open != null) return openSession(context, open.id);
    return openNewSession(context, groupId: farm.groupToTry?.id, jobs: const [Weigh(), Vaccinate()]);
  }
}

class _Row extends StatelessWidget {
  const _Row(this.title, this.line, {required this.onTap});

  final String title, line;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.assignment_turned_in_outlined, color: Look.main),
    title: Text(title),
    subtitle: Text(line),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}
