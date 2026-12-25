import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/first_jobs.dart';
import '../../farm/jobs/vaccinate.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/look.dart';
import '../words/group_words.dart';
import '../people/feedback.dart';
import 'new_session.dart';
import 'session_page.dart';

/// The small jobs that are still to do on the sample farm.
List<FirstJob> firstJobsOf(FarmScope scope) => firstJobs(
  scope.farm,
  found: scope.seen.value.any((animal) => scope.farm.animal(animal)?.tag == '0017'),
  person: scope.book.me.person,
);

/// One of them, for Needs attention.
class FirstJobRow extends StatelessWidget {
  const FirstJobRow(this.job, {super.key});

  final FirstJob job;

  @override
  Widget build(BuildContext context) => switch (job) {
    FirstJob.find0017 => _Row(tr('Find 0017'), tr('There is also a 17'), onTap: () => openFindTag(context)),
    FirstJob.weighAndVaccinate => _Row(
      tr('Weigh and vaccinate {group}', {'group': _group(FarmScope.of(context).farm)}),
      tr('Type any weights'),
      onTap: () => _weighAndVaccinate(context),
    ),
    FirstJob.correctAndFinish => _Row(
      tr('Correct one weight and finish'),
      tr('In the same session'),
      onTap: () => _weighAndVaccinate(context),
    ),
    FirstJob.tellUs => _Row(
      tr('Tell us what you think'),
      tr('You tried all three'),
      onTap: () => _tellUs(context),
    ),
  };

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
    null => tr('a group'),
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
