import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/list_check.dart';
import '../../../farm/list/list_groups.dart';
import '../../../farm/list/load_list.dart';
import '../../../farm/people.dart';
import '../../farm_scope.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';
import '../../words/count_words.dart';
import '../../words/list_words.dart';
import 'list_draft.dart';
import 'list_questions.dart';
import 'pick_sheets.dart';

/// What will be loaded, before anything is saved. Rows with a question can wait.
Future<void> openBeforeLoading(BuildContext context, ListDraft draft) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => BeforeLoadingPage(draft)));

class BeforeLoadingPage extends StatelessWidget {
  const BeforeLoadingPage(this.draft, {super.key});

  final ListDraft draft;

  Future<void> _load(BuildContext context, List<ListAnimal> rows, int cattle) async {
    final say = ScaffoldMessenger.of(context), pages = Navigator.of(context);
    await FarmScope.of(
      context,
    ).book.loadList(rows, file: draft.list.name, plan: draft.plan, answers: draft.answers);
    pages.popUntil((page) => page.isFirst);
    say.showSnackBar(SnackBar(content: Text('${cattleWords(cattle)} loaded')));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final scope = FarmScope.of(context), farm = scope.farm;
      final rows = draft.rows(scope.book.today), check = ListCheck(farm, rows, answers: draft.answers);
      final ready = check.ready.length, waiting = check.waiting.length, open = check.unanswered.length;
      return Scaffold(
        appBar: const FarmHeader('Before you load'),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _Ready(check.ready),
            if (check.questions.isNotEmpty) PartHeading('To answer', number: open == 0 ? null : open),
            for (final question in check.questions)
              QuestionAboutRows(
                question,
                answer: draft.answers[question.key],
                onAnswer: (answer) async => draft.answer(question.key, answer),
              ),
            _Numbers('Also read', alsoRead(farm, check)),
            _Numbers('Not in your list', notInList(check.ready)),
            if (notInList(check.ready).isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Look.side, 10, Look.side, 0),
                child: Text(
                  'They load without it. A breed can be added on the animal later.',
                  style: Look.small,
                ),
              ),
          ],
        ),
        bottomNavigationBar: BottomButton(
          line: ready > 0 && waiting > 0
              ? '$waiting ${waiting == 1 ? 'row waits' : 'rows wait'} until you answer'
              : null,
          SaveButton(
            ready == 0 ? 'Nothing to load' : 'Load ${cattleWords(ready)}',
            whileBusy: 'Loading',
            onSave: ready == 0 || !scope.can(Act.changeHerd) ? null : () => _load(context, rows, ready),
          ),
        ),
      );
    },
  );
}

/// How many cattle are ready, and what they are.
class _Ready extends StatelessWidget {
  const _Ready(this.rows);

  final List<ListAnimal> rows;

  @override
  Widget build(BuildContext context) {
    final kinds = {
      for (final kind in [...animalKinds, '']) kind: rows.where((row) => row.kind == kind).length,
    }..removeWhere((_, n) => n == 0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(Look.side, 18, Look.side, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${rows.length}', style: Look.heading.copyWith(fontSize: 46, height: 1)),
          Text(
            rows.length == 1 ? 'animal is ready' : 'cattle are ready',
            style: Look.strong.copyWith(fontSize: 19),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final MapEntry(key: kind, value: n) in kinds.entries)
                Expanded(
                  child: Column(
                    children: [
                      Text('$n', style: Look.heading.copyWith(fontSize: 22, height: 1.2)),
                      FittedBox(child: Text(kindsWords(kind, n), style: Look.small.copyWith(fontSize: 14))),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lines with a name and a number. Nothing when there are none.
class _Numbers extends StatelessWidget {
  const _Numbers(this.title, this.lines);

  final String title;
  final List<(String, String)> lines;

  @override
  Widget build(BuildContext context) => lines.isEmpty
      ? const SizedBox.shrink()
      : Column(
          children: [
            PartHeading(title),
            for (final (name, value) in lines)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: Look.side),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Look.line)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(name)),
                    const SizedBox(width: 12),
                    Text(value, style: Look.strong),
                  ],
                ),
              ),
          ],
        );
}

/// What else was in the list: what comes along, what is kept in the farmer's own words, and which rows stay
/// out and why. Every row of the list is in one of these numbers, so nothing disappears without a word.
List<(String, String)> alsoRead(Farm farm, ListCheck check) {
  final ready = check.ready, own = <String, int>{}, groups = <String, int>{};
  for (final row in ready) {
    for (final name in row.details.keys) {
      own[name] = (own[name] ?? 0) + 1;
    }
    if (row.group.isNotEmpty) groups[row.group] = (groups[row.group] ?? 0) + 1;
  }
  const asWritten = {Kept.breed, Kept.kind, Kept.colour};
  final years = ready.where((row) => isOnlyYear(row.details[Kept.born])).length;
  final odd = (own[Kept.born] ?? 0) - years;
  final alike = _alike([...farm.cattle.map((one) => one.tag), ...ready.map((row) => row.tag)]);
  int count(bool Function(ListAnimal row) test) => ready.where(test).length;
  return [
    for (final (name, n) in [
      ('Weights, for later', count((row) => row.weights > 0)),
      ('With a mother', count((row) => row.mother.isNotEmpty)),
      for (final MapEntry(key: name, value: n) in groups.entries)
        (
          farm.groupNamed(name) == null
              ? 'In ${groupWordsOf(name)}, a new group'
              : 'In ${groupWordsOf(name)}',
          n,
        ),
      ('Born, only the year', years),
      ('Born, kept as you wrote it', odd),
      for (final name in asWritten) ('$name, kept as you wrote it', own[name] ?? 0),
      for (final MapEntry(key: name, value: n) in own.entries)
        if (!asWritten.contains(name) && name != Kept.born) (name, n),
      ('Sold or dead, left out', check.gone.length),
      ('Already in the herd', check.inHerd.length),
      ('Left the herd before, left out', check.leftHerd.length),
      ('Left out by you before', check.leftOutBefore.length),
    ])
      if (n > 0) (name, '$n'),
    if (check.noAnimal.isNotEmpty)
      (
        check.noAnimal.length == 1 ? 'Not an animal, left out' : 'Not cattle, left out',
        check.noAnimal.length > 3
            ? '${check.noAnimal.length} rows'
            : [for (final row in check.noAnimal) 'row ${row.row}'].join(', '),
      ),
    if (alike != null) (alike, 'Kept apart'),
  ];
}

/// What the app would like to know and the list doesn't say.
List<(String, String)> notInList(List<ListAnimal> ready) {
  int without(bool Function(ListAnimal row) has) => ready.where((row) => !has(row)).length;
  return [
    for (final (name, n) in [
      ('No breed', without((row) => row.breed != null || row.details.containsKey(Kept.breed))),
      ('No kind', without((row) => row.kind.isNotEmpty || row.details.containsKey(Kept.kind))),
      ('No birth date', without((row) => row.born != null || row.details.containsKey(Kept.born))),
      ('No mother', without((row) => row.mother.isNotEmpty)),
      ('No tag colour', without((row) => row.colour.isNotEmpty || row.details.containsKey(Kept.colour))),
    ])
      if (n > 0) (name, '$n'),
  ];
}

/// Such as "17 and 0017": tags that differ only in their zeros.
String? _alike(List<String> tags) {
  final byNumber = <String, Set<String>>{};
  for (final tag in tags) {
    final plain = tag.toUpperCase().replaceFirst(RegExp('^0+'), '');
    if (plain.isNotEmpty) (byNumber[plain] ??= {}).add(tag);
  }
  final pairs = byNumber.values.where((same) => same.length > 1).toList();
  if (pairs.isEmpty) return null;
  final first = pairs.first.join(' and ');
  return pairs.length == 1 ? first : '$first, and ${pairs.length - 1} more like it';
}
