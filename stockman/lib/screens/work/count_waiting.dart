import 'package:flutter/widgets.dart';

import '../../farm/people.dart';
import '../../farm/questions.dart';
import '../farm_scope.dart';
import 'first_job_rows.dart';

/// Counts what waits for this person: questions between two phones, and the small jobs of the sample farm.
/// The heading on the Work page and the number on its button at the bottom show the same.
class CountWaiting extends StatelessWidget {
  const CountWaiting({super.key, required this.builder});

  final Widget Function(int waiting) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: FarmScope.of(context).seen,
    builder: (context, _, _) {
      final scope = FarmScope.of(context);
      // Only someone who may answer a question sees that there is one.
      final questions = scope.can(Act.answerQuestions) ? scope.farm.questions.length : 0;
      return builder(questions + firstJobsOf(scope).length);
    },
  );
}
