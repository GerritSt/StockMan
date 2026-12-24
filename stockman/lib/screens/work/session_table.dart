import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/job.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../words/job_words.dart';
import 'signs.dart';

/// The cattle of a session under each other, with a column for each of its jobs. A new kind of job needs
/// no change here.
class SessionTable extends StatelessWidget {
  const SessionTable(
    this.session, {
    super.key,
    required this.animals,
    required this.last,
    required this.mayRecord,
    required this.onTap,
    required this.onAdd,
  });

  final Session session;

  /// The IDs of the cattle to show, and of the one that was open last.
  final List<String> animals;
  final String? last;
  final bool mayRecord;
  final ValueChanged<String> onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => ListView.builder(
    itemCount: animals.length + 1,
    itemBuilder: (context, index) {
      if (index < animals.length) {
        final animal = animals[index];
        return SessionRow(
          session,
          animal,
          last: animal == last,
          mayRecord: mayRecord,
          onTap: () => onTap(animal),
        );
      }
      return Column(
        children: [
          if (animals.isEmpty)
            Padding(
              padding: const EdgeInsets.all(22),
              child: Text('Everything is done', style: Look.plain.copyWith(color: Look.quiet)),
            ),
          if (onAdd != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: TextButton.icon(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add),
                  label: const Text('Add cattle'),
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// The name of each job, with how many animals have it.
class SessionColumnNames extends StatelessWidget {
  const SessionColumnNames(this.session, {super.key});

  final Session session;

  @override
  Widget build(BuildContext context) => _Columns(
    height: 52,
    tag: Text('Tag', style: Look.strong),
    others: [
      for (final job in session.jobs)
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              jobResult(job.id),
              style: Look.strong.copyWith(fontSize: 15, color: Look.quiet),
              maxLines: 1,
            ),
            Text(
              '${session.animals.where((animal) => session.result(animal, job) != null).length}'
              ' of ${session.animals.length}',
              style: Look.small.copyWith(fontSize: 13),
              maxLines: 1,
            ),
          ],
        ),
    ],
  );
}

/// One animal with what was done for each job.
class SessionRow extends StatelessWidget {
  const SessionRow(
    this.session,
    this.animalId, {
    super.key,
    this.last = false,
    required this.mayRecord,
    required this.onTap,
  });

  final Session session;
  final String animalId;
  final bool last, mayRecord;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final animal = FarmScope.of(context).farm.animal(animalId)!;
    return Material(
      color: last ? Look.picked : Look.background,
      child: InkWell(
        onTap: onTap,
        child: _Columns(
          height: 58,
          tag: EarTag(tag: animal.tag, colour: animal.colour),
          others: [for (final job in session.jobs) _cell(animal, job)],
        ),
      ),
    );
  }

  Widget _cell(Animal animal, Job job) {
    final result = session.result(animal.id, job);
    if (result != null) {
      final words = resultShort(job, result.data);
      if (words == null) return const DoneSign();
      return Text(
        words,
        style: Look.heading.copyWith(fontSize: 17),
        semanticsLabel: resultWords(job, result.data),
      );
    }
    if (session.skip(animal.id, job) != null) return const SkippedSign();
    if (!mayRecord) {
      return Text(
        '–',
        style: Look.plain.copyWith(color: Look.quiet),
        semanticsLabel: 'Not done',
      );
    }
    return ToDoSign(typed: job.parts.any((part) => part.asks != Asks.bottle));
  }
}

/// One line of the table: the tag, the red line, and a column for each job. All jobs fit beside each
/// other, so nobody slides the table sideways in the crush.
class _Columns extends StatelessWidget {
  const _Columns({required this.height, required this.tag, required this.others});

  final double height;
  final Widget tag;
  final List<Widget> others;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: height),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          Container(
            width: Look.tagColumn,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Look.tagLine)),
            ),
            child: tag,
          ),
          for (final column in others)
            Expanded(
              child: Center(
                child: FittedBox(fit: BoxFit.scaleDown, child: column),
              ),
            ),
        ],
      ),
    ),
  );
}
