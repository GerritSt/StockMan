import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/word_button.dart';
import '../words/job_words.dart';
import 'job_choices.dart';
import 'session_order.dart';
import 'signs.dart';
import 'sliding_columns.dart';

/// The cattle of a session under each other, with a column for each of its jobs. A new kind of job needs
/// no change here.
class SessionTable extends StatelessWidget {
  const SessionTable(
    this.session, {
    super.key,
    required this.animals,
    required this.order,
    required this.onOrder,
    required this.last,
    required this.mayRecord,
    required this.onTap,
    required this.onAdd,
  });

  final Session session;

  /// The IDs of the cattle to show, and of the one that was open last.
  final List<String> animals;
  final String? last;
  final SessionOrder order;
  final ValueChanged<SessionOrder> onOrder;
  final bool mayRecord;

  /// Gives the job as well when its own column was tapped.
  final void Function(String animal, Job? job) onTap;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => SlidingColumns(
    columns: session.jobs.length,
    child: Column(
      children: [
        SessionColumnNames(session, order: order, onOrder: onOrder),
        Expanded(
          child: ListView.builder(
            itemCount: animals.length + 1,
            itemBuilder: (context, index) => index < animals.length
                ? SessionRow(
                    session,
                    animals[index],
                    last: animals[index] == last,
                    mayRecord: mayRecord,
                    onTap: (job) => onTap(animals[index], job),
                  )
                : StaysInView(child: _end()),
          ),
        ),
      ],
    ),
  );

  Widget _end() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (animals.isEmpty)
        Padding(
          padding: const EdgeInsets.all(22),
          child: Text(
            order.job == null
                ? tr('Everything is done')
                : tr('Nothing to do for {job}', {'job': jobInside(order.job!.id)}),
            textAlign: TextAlign.center,
            style: Look.plain.copyWith(color: Look.quiet),
          ),
        ),
      if (onAdd != null)
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: WordButton(tr('Add cattle'), sign: Icons.add, onPressed: onAdd),
          ),
        ),
    ],
  );
}

/// The name of each job, with how many animals have it. A tap sorts by it.
class SessionColumnNames extends StatelessWidget {
  const SessionColumnNames(this.session, {super.key, this.order = const SessionOrder(), this.onOrder});

  final Session session;
  final SessionOrder order;

  /// Null where the order is fixed.
  final ValueChanged<SessionOrder>? onOrder;

  @override
  Widget build(BuildContext context) => ColumnsRow(
    height: 52,
    tag: _tappable(
      null,
      label: tr('Tag'),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(tr('Tag'), style: Look.strong),
          if (order.job == null && order.down) _arrow(),
        ],
      ),
    ),
    others: [for (final job in session.jobs) _tappable(job, label: jobTitle(job.id), child: _name(job))],
  );

  Widget _name(Job job) {
    final cattle = session.animals.where((animal) => session.isFor(animal, job));
    final done = cattle.where((animal) => session.result(animal, job) != null).length;
    final picked = order.job == job;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          jobColumn(job.id),
          style: Look.strong.copyWith(fontSize: 15, color: picked ? Look.main : Look.quiet),
          maxLines: 1,
        ),
        if (picked)
          _arrow()
        else
          Text(
            tr('{done} of {n}', {'done': done, 'n': cattle.length}),
            style: Look.small.copyWith(fontSize: 13),
            maxLines: 1,
          ),
      ],
    );
  }

  Widget _arrow() => Icon(order.down ? Icons.arrow_downward : Icons.arrow_upward, size: 17, color: Look.main);

  Widget _tappable(Job? job, {required String label, required Widget child}) {
    if (onOrder == null) return Center(child: child);
    final picked = order.job == job;
    return Semantics(
      button: true,
      selected: picked,
      hint: picked
          ? (order.down ? tr('sorted high to low') : tr('sorted low to high'))
          : tr('sort by {label}', {'label': label.toLowerCase()}),
      child: InkWell(
        onTap: () => onOrder!(order.tapped(job)),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
      ),
    );
  }
}

/// One animal with what was done for each job.
class SessionRow extends StatelessWidget {
  const SessionRow(
    this.session,
    this.animalId, {
    super.key,
    this.last = false,
    this.was,
    required this.mayRecord,
    required this.onTap,
  });

  final Session session;
  final String animalId;

  /// The older tag that a search found it by.
  final String? was;
  final bool last, mayRecord;

  /// Gives the job as well when its own column was tapped.
  final ValueChanged<Job?> onTap;

  @override
  Widget build(BuildContext context) {
    final animal = FarmScope.of(context).farm.animal(animalId)!;
    final colour = last ? Look.picked : Look.background;
    return Material(
      color: colour,
      child: ColumnsRow(
        height: 58,
        colour: colour,
        tag: _cell(
          null,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              EarTag(tag: animal.tag, colour: animal.colour),
              if (was != null)
                Text(tr('Was {was}', {'was': was}), style: Look.small.copyWith(color: Look.warning)),
            ],
          ),
        ),
        others: [for (final job in session.jobs) _cell(job, _result(context, animal, job))],
      ),
    );
  }

  Widget _cell(Job? job, Widget child) => InkWell(
    onTap: () => onTap(job),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: FittedBox(fit: BoxFit.scaleDown, child: child),
      ),
    ),
  );

  Widget _result(BuildContext context, Animal animal, Job job) {
    if (session.result(animal.id, job) case final result?) {
      final words = cellWords(job, result.data);
      if (words == null) return const DoneSign();
      return Text(
        words.$1,
        style: Look.heading.copyWith(fontSize: 17, color: words.$2 ? Look.warning : null),
        semanticsLabel: resultWords(job, result.data),
      );
    }
    if (session.skip(animal.id, job) != null) return const SkippedSign();
    if (!mayRecord || !session.isFor(animal.id, job)) {
      final mark = job is Brand ? FarmScope.of(context).farm.results(animal.id, job).lastOrNull?.data : null;
      return Text(
        mark == null || session.isFor(animal.id, job) ? '–' : Mark.fromData(mark).text,
        style: Look.plain.copyWith(color: Look.quiet),
        semanticsLabel: session.isFor(animal.id, job) ? tr('Not done') : tr('Not for this animal'),
      );
    }
    return ToDoSign(typed: job.partFor(Asks.weight) != null);
  }
}
