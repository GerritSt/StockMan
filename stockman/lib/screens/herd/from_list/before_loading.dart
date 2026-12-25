import 'package:flutter/material.dart';

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/list/list_animal.dart';
import '../../../farm/list/list_check.dart';
import '../../../farm/list/list_groups.dart';
import '../../../farm/list/load_list.dart';
import '../../../farm/list/weight_check.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../words/words.dart';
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

  Future<void> _load(BuildContext context, List<ListAnimal> rows, String brought) async {
    final say = ScaffoldMessenger.of(context), pages = Navigator.of(context);
    await FarmScope.of(
      context,
    ).book.loadList(rows, file: draft.list.name, plan: draft.plan, answers: draft.answers);
    pages.popUntil((page) => page.isFirst);
    say.showSnackBar(
      SnackBar(
        content: Text(
          brought == 'the notes' ? tr('The notes are loaded') : tr('{brought} loaded', {'brought': brought}),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: draft,
    builder: (context, _) {
      final scope = FarmScope.of(context), farm = scope.farm;
      final today = scope.book.today, check = draft.checkIn(farm, today), weights = check.weights;
      final ready = check.ready.length, waiting = check.waiting.length, open = check.unanswered.length;
      final onlyNotes = ready == 0 && weights.ready.isEmpty && weights.notes.isNotEmpty;
      final brought = onlyNotes ? tr('the notes') : broughtWords(ready, weights.ready.length);
      final nothing = ready == 0 && weights.ready.isEmpty && !onlyNotes;
      final weightsWait = weights.waiting.length + weights.withTheirRow.length;
      return Scaffold(
        appBar: FarmHeader(tr('Before you load')),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            _Ready(check),
            if (check.questions.isNotEmpty) PartHeading(tr('To answer'), number: open == 0 ? null : open),
            for (final question in check.questions)
              QuestionAboutRows(
                question,
                answer: draft.answers[question.key],
                monthFirst: draft.monthFirst,
                onAnswer: (answer) async => draft.answer(question.key, answer),
              ),
            _Numbers(tr('Old weights by day'), weightsByDay(weights)),
            _Numbers(tr('Weights that stay out'), weightsOutWords(weights)),
            _Numbers(tr('Also read'), alsoRead(farm, check)),
            _Numbers(tr('Not in your list'), notInList(check.ready)),
            if (notInList(check.ready).isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Look.side, 10, Look.side, 0),
                child: Text(
                  tr('They load without it. A breed can be added on the animal later.'),
                  style: Look.small,
                ),
              ),
          ],
        ),
        bottomNavigationBar: BottomButton(
          line: nothing || waiting + weightsWait == 0
              ? null
              : weightsWait == 0
              ? tr(waiting == 1 ? '{n} row waits until you answer' : '{n} rows wait until you answer', {
                  'n': waiting,
                })
              : tr(
                  waiting + weightsWait == 1
                      ? '{what} waits until you answer'
                      : '{what} wait until you answer',
                  {
                    'what': listWords([
                      if (waiting > 0) waiting == 1 ? tr('1 row') : tr('{n} rows', {'n': waiting}),
                      oldWeightsWords(weightsWait),
                    ]),
                  },
                ),
          SaveButton(
            nothing ? tr('Nothing to load') : tr('Load {brought}', {'brought': brought}),
            whileBusy: tr('Loading'),
            onSave: nothing || !scope.can(Act.changeHerd)
                ? null
                : () => _load(context, draft.rows(today), brought),
          ),
        ),
      );
    },
  );
}

/// How many cattle and old weights are ready, and what the cattle are.
class _Ready extends StatelessWidget {
  const _Ready(this.check);

  final ListCheck check;

  @override
  Widget build(BuildContext context) {
    final rows = check.ready, weights = check.weights.ready.length;
    final kinds = {
      for (final kind in [...animalKinds, '']) kind: rows.where((row) => row.kind == kind).length,
    }..removeWhere((_, n) => n == 0);
    Widget number(int n, String words) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$n', style: Look.heading.copyWith(fontSize: 46, height: 1)),
        Text(words, style: Look.strong.copyWith(fontSize: 19)),
      ],
    );
    final onlyWeights = rows.isEmpty && check.inHerd.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Look.side, 18, Look.side, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (weights == 0)
            number(rows.length, rows.length == 1 ? tr('animal is ready') : tr('cattle are ready'))
          else
            Wrap(
              spacing: 40,
              runSpacing: 14,
              children: [
                number(
                  rows.length,
                  onlyWeights ? tr('new cattle') : (rows.length == 1 ? tr('animal') : tr('cattle')),
                ),
                number(weights, weights == 1 ? tr('old weight') : tr('old weights')),
              ],
            ),
          if (weights > 0 && onlyWeights) ...[
            const SizedBox(height: 10),
            Text(
              tr('These cattle are in the herd already, so only their old weights come in.'),
              style: Look.small,
            ),
          ],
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

/// How many old weights load for each day, the last day first, with what they were on average. A column that got
/// a wrong day stands out there.
List<(String, String)> weightsByDay(WeightCheck weights) {
  final byDay = <Day, List<int>>{};
  for (final (animal: _, :on, :grams, weight: _) in weights.ready) {
    (byDay[on] ??= []).add(grams);
  }
  final days = byDay.keys.toList()..sort((a, b) => b.text.compareTo(a.text));
  String average(List<int> grams) => '${(grams.reduce((a, b) => a + b) / grams.length / 1000).round()} kg';
  return [
    for (final day in days.take(_daysShown))
      (
        bornWords(day),
        byDay[day]!.length == 1
            ? '1, ${average(byDay[day]!)}'
            : tr('{n}, on average {average}', {'n': byDay[day]!.length, 'average': average(byDay[day]!)}),
      ),
    if (days.length > _daysShown)
      (
        tr('{n} earlier days', {'n': days.length - _daysShown}),
        '${[for (final day in days.skip(_daysShown)) byDay[day]!.length].reduce((a, b) => a + b)}',
      ),
  ];
}

const _daysShown = 8;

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
      (tr('With a mother'), count((row) => row.mother.isNotEmpty)),
      for (final MapEntry(key: name, value: n) in groups.entries)
        (
          farm.groupNamed(name) == null
              ? tr('In {group}, a new group', {'group': groupWordsOf(name)})
              : tr('In {group}', {'group': groupWordsOf(name)}),
          n,
        ),
      (tr('Born, only the year'), years),
      (tr('Born, kept as you wrote it'), odd),
      for (final name in asWritten) (tr('{name}, kept as you wrote it', {'name': name}), own[name] ?? 0),
      for (final MapEntry(key: name, value: n) in own.entries)
        if (!asWritten.contains(name) && name != Kept.born) (name, n),
      (tr('Sold or dead, left out'), check.gone.length),
      (tr('Already in the herd'), check.inHerd.length),
      (tr('Left the herd before, left out'), check.leftHerd.length),
      (tr('Left out by you before'), check.leftOutBefore.length),
    ])
      if (n > 0) (name, '$n'),
    if (check.noAnimal.isNotEmpty)
      (
        check.noAnimal.length == 1 ? tr('Not an animal, left out') : tr('Not cattle, left out'),
        check.noAnimal.length > 3
            ? tr('{n} rows', {'n': check.noAnimal.length})
            : [
                for (final row in check.noAnimal) tr('row {row}', {'row': row.row}),
              ].join(', '),
      ),
    if (alike != null) (alike, tr('Kept apart')),
  ];
}

/// What the app would like to know and the list doesn't say.
List<(String, String)> notInList(List<ListAnimal> ready) {
  int without(bool Function(ListAnimal row) has) => ready.where((row) => !has(row)).length;
  return [
    for (final (name, n) in [
      (tr('No breed'), without((row) => row.breed != null || row.details.containsKey(Kept.breed))),
      (tr('No kind'), without((row) => row.kind.isNotEmpty || row.details.containsKey(Kept.kind))),
      (tr('No birth date'), without((row) => row.born != null || row.details.containsKey(Kept.born))),
      (tr('No mother'), without((row) => row.mother.isNotEmpty)),
      (tr('No tag colour'), without((row) => row.colour.isNotEmpty || row.details.containsKey(Kept.colour))),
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
  final first = listWords(pairs.first);
  return pairs.length == 1
      ? first
      : tr('{first}, and {n} more like it', {'first': first, 'n': pairs.length - 1});
}
