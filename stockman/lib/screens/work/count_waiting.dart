import 'package:flutter/widgets.dart';

import '../../farm/cattle.dart';
import '../../farm/first_jobs.dart';
import '../../farm/people.dart';
import '../farm_scope.dart';
import '../herd/from_list/list_questions.dart';
import '../together/question_cards.dart';
import 'vet/visit_sheet.dart';

/// Counts what waits for this person: questions between two phones or about a list, cattle that lost their
/// tag, reports of the vet that are still to come, and the
/// small jobs of the sample farm. The heading on the Work page and the number on its button at the bottom
/// show the same.
class CountWaiting extends StatelessWidget {
  const CountWaiting({super.key, required this.builder});

  final Widget Function(int waiting) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: FarmScope.of(context).seen,
    builder: (context, _, _) {
      final scope = FarmScope.of(context);
      return builder(
        questionsFor(scope).length +
            withoutTagFor(scope).length +
            openListsFor(scope).length +
            reportsToCome(scope).length +
            firstJobsOf(scope).length,
      );
    },
  );
}

/// The small jobs that are still to do on this farm. The page of a worker has no place for them.
List<FirstJob> firstJobsOf(FarmScope scope) => scope.can(Act.changeHerd)
    ? firstJobs(
        scope.farm,
        found: scope.seen.value.any((animal) => scope.farm.animal(animal)?.tag == '0017'),
        person: scope.book.me.person,
      )
    : const [];
