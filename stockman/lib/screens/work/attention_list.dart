import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../farm/group_page.dart';
import '../herd/animal_card.dart';
import '../herd/from_list/list_questions.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/page_bar.dart';
import '../look/word_button.dart';
import '../together/question_cards.dart';
import '../words/event_words.dart';
import 'first_job_rows.dart';
import 'vet/visit_sheet.dart';

/// One kind of thing that waits, such as missing cattle, with a row for each.
typedef Waiting = ({String title, List<Widget> rows});

/// Everything that waits for this person, in the order of the list. The Work page, the whole list and the
/// number on the button at the bottom all come from here, so they never differ.
///
/// The page of a worker has no place for it.
List<Waiting> waitingFor(FarmScope scope) {
  if (!scope.can(Act.changeHerd)) return const [];
  final waiting = scope.farm.attention(scope.book.today);
  return [
    (
      title: tr('Two phones disagree'),
      rows: [for (final question in questionsFor(scope)) QuestionRow(question)],
    ),
    (title: tr('Your list'), rows: [for (final load in openListsFor(scope)) ListQuestionRow(load)]),
    (title: tr('Reports of the vet'), rows: [for (final visit in reportsToCome(scope)) ReportToCome(visit)]),
    (title: tr('To try'), rows: [for (final job in firstJobsOf(scope)) FirstJobRow(job)]),
    for (final waits in Waits.values)
      (
        title: _titles[waits]!,
        rows: [
          for (final one in waiting)
            if (one.waits == waits) _Row(one),
        ],
      ),
  ];
}

Map<Waits, String> get _titles => {
  Waits.check: tr('To check'),
  Waits.missing: tr('Missing'),
  Waits.reminder: tr('Reminders'),
  Waits.noTag: tr('No tag'),
  Waits.wrongCount: tr('Groups'),
};

/// What needs attention on the Work page: the first five, and the rest one tap away.
class AttentionList extends StatelessWidget {
  const AttentionList({super.key});

  static const _first = 5;

  @override
  Widget build(BuildContext context) => _Waiting(
    builder: (waiting) {
      final rows = [for (final kind in waiting) ...kind.rows];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PartHeading(tr('Needs attention'), number: rows.isEmpty ? null : rows.length),
          if (rows.isEmpty) const _Nothing(),
          ...rows.take(_first),
          if (rows.length > _first)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: WordButton(
                  tr('Show all {n}', {'n': rows.length}),
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _AttentionPage())),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Everything that waits, each kind under its own heading.
class _AttentionPage extends StatelessWidget {
  const _AttentionPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FarmHeader(tr('Needs attention')),
    body: _Waiting(
      builder: (waiting) => ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          if (waiting.every((kind) => kind.rows.isEmpty)) const _Nothing(),
          for (final (:title, :rows) in waiting)
            if (rows.isNotEmpty) ...[PartHeading(title, number: rows.length), ...rows],
        ],
      ),
    ),
    bottomNavigationBar: const PageBar(),
  );
}

/// Looks again when an animal was opened, because that is one of the jobs to try on the sample farm.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.builder});

  final Widget Function(List<Waiting> waiting) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: FarmScope.of(context).seen,
    builder: (context, _, _) => builder(waitingFor(FarmScope.of(context))),
  );
}

class _Nothing extends StatelessWidget {
  const _Nothing();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 14),
    child: Text(tr('Nothing needs attention'), style: Look.plain.copyWith(color: Look.quiet)),
  );
}

/// One animal or group that waits. A tap only opens it, and there it is answered.
class _Row extends StatelessWidget {
  const _Row(this.one);

  final Attention one;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final (title, line) = attentionRow(farm, one, today: scope.book.today);
    final animal = one.waits == Waits.wrongCount ? null : farm.animal(one.of);
    return ListTile(
      leading: animal == null
          ? const SizedBox(width: 50, child: Icon(Icons.grid_view_outlined))
          : EarTag(tag: animal.tag, colour: animal.colour),
      title: Text(title),
      subtitle: Text(line),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => animal == null ? openGroup(context, one.of) : openAnimal(context, one.of),
    );
  }
}
