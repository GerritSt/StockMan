import 'package:flutter/material.dart';

import '../../farm/sessions.dart';
import '../look/look.dart';
import '../look/word_button.dart';

/// Says that the animal that was open last is ready, while the farmer looks for the next one. A tap
/// opens it again, for when something was wrong.
class LastDone extends StatelessWidget {
  const LastDone(this.session, {super.key, required this.animal, required this.tag, required this.onChange});

  final Session session;

  /// The ID of the animal.
  final String animal;
  final String tag;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) => Material(
    color: Look.main,
    child: InkWell(
      onTap: onChange,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: tag,
                      style: Look.heading.copyWith(color: Colors.white),
                    ),
                    TextSpan(text: ' ${_outcome()}'),
                  ],
                ),
                style: Look.plain.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'Change',
              style: Look.strong.copyWith(
                color: Colors.white,
                decoration: TextDecoration.underline,
                decorationColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _outcome() {
    final jobs = session.jobsOf(animal).length;
    final skipped = session.jobsOf(animal).where((job) => session.result(animal, job) == null).length;
    if (skipped == jobs) return 'skipped';
    if (skipped > 0) return '${jobs - skipped} done, $skipped skipped';
    return switch (jobs) {
      1 => 'done',
      2 => 'both jobs done',
      _ => 'all $jobs jobs done',
    };
  }
}

/// How far the session is, and the button to finish it for the one who records.
class SessionProgress extends StatelessWidget {
  const SessionProgress({super.key, required this.done, required this.all, required this.onFinish});

  final int done, all;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DoubleLine(),
        Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.only(left: Look.side, right: 8),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$done', style: Look.heading),
                      TextSpan(text: ' of $all done'),
                    ],
                  ),
                  style: Look.plain,
                ),
              ),
              if (onFinish != null) WordButton('Finish session', onPressed: onFinish),
            ],
          ),
        ),
      ],
    ),
  );
}
