import 'package:flutter/material.dart';

import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'cattle_register.dart';
import 'look.dart';
import 'setup.dart';

/// Every job for one animal. Opening the page records nothing.
///
/// A saved card keeps the height its form had and the scroll range survives the
/// keypad closing, so a repeated tap lands on the result and never on another
/// action. A dose always needs its own step after any other save.
class AnimalPage extends StatefulWidget {
  const AnimalPage({
    super.key,
    required this.book,
    required this.session,
    required this.animal,
  });
  final ActivityBook book;
  final FieldSession session;
  final Cattle animal;

  @override
  State<AnimalPage> createState() => _AnimalPageState();
}

/// What a card is asking for. A dose card rests until it is opened.
enum _Step { rest, record, skip, correct, notDone }

const _own = 'Another reason';

/// What was typed for one job. It never outlives this animal's page.
class _Draft {
  final answer = TextEditingController();
  final note = TextEditingController();
  final card = GlobalKey();
  String choice = '', reason = '', error = '';
  _Step step = _Step.rest;
  double height = 0;

  bool get unsaved =>
      choice.isNotEmpty ||
      reason.isNotEmpty ||
      answer.text.trim().isNotEmpty ||
      note.text.trim().isNotEmpty;

  /// The reason in the farmer's words, or empty while it still needs one.
  String get why => reason == _own ? note.text.trim() : reason;

  void go(_Step next) {
    step = next;
    reason = error = '';
    note.clear();
  }

  void clear() {
    go(_Step.rest);
    answer.clear();
    choice = '';
  }

  void dispose() {
    answer.dispose();
    note.dispose();
  }
}

class _AnimalPageState extends State<AnimalPage> {
  FieldSession get s => widget.session;
  String get animal => widget.animal.id;
  String get tag => widget.animal.tagNumber;
  late final drafts = {for (final id in s.jobs.keys) id: _Draft()};
  late final firstVisit = s.jobs.keys.every((j) => s.result(animal, j) == null);
  String? saving;
  Size space = Size.zero;

  bool get unsaved => drafts.values.any((d) => d.unsaved);

  static bool _dose(ActivityJob job) =>
      job.definition.kind == InputKind.vaccination;

  @override
  void dispose() {
    for (final d in drafts.values) {
      d.dispose();
    }
    super.dispose();
  }

  /// The step on screen. An open check needs no tap to start.
  _Step _step(ActivityJob job, Entry? entry, _Draft d) =>
      d.step == _Step.rest && entry == null && !_dose(job) && !s.closed
      ? _Step.record
      : d.step;

  Future<void> save(ActivityJob job) async {
    final d = drafts[job.id]!;
    if (saving != null) return;
    setState(() {
      saving = job.id;
      d.error = '';
    });
    final prior = s.result(animal, job.id);
    final undone = d.step == _Step.skip || d.step == _Step.notDone;
    try {
      await widget.book.record(
        s.id,
        animal,
        job.id,
        raw: undone
            ? ''
            : switch (job.definition.kind) {
                InputKind.vaccination || InputKind.confirmation => 'confirmed',
                InputKind.choice => d.choice,
                InputKind.weight || InputKind.note => d.answer.text,
              },
        skip: undone ? d.why : '',
        previous: prior?.id,
        reason: prior == null
            ? ''
            : d.step == _Step.record
            ? 'Done later'
            : d.why,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      d.height = d.card.currentContext?.size?.height ?? 0;
      d.clear();
      // An opened dose rests again after any save, so it needs both taps.
      for (final j in s.jobs.values.where(_dose)) {
        if (drafts[j.id]!.step == _Step.record) drafts[j.id]!.clear();
      }
    } catch (e) {
      d.error = saveProblem(e);
    } finally {
      if (mounted) setState(() => saving = null);
    }
  }

  Future<void> askToLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: Text('Leave $tag without saving?'),
        content: const Text('What you typed for this animal is not saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Leave without saving'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
        ],
      ),
    );
    if (mounted && leave == true) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: saving == null && !unsaved,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && saving == null) askToLeave();
    },
    child: Scaffold(
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: saving != null,
          child: LayoutBuilder(
            builder: (context, box) {
              // The least room this page had. The rest is kept as empty space
              // when the keypad closes, so nothing slides under a finger.
              if (space.width != box.maxWidth || space.height > box.maxHeight) {
                space = box.biggest;
              }
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  12,
                  12,
                  12,
                  16 + box.maxHeight - space.height,
                ),
                child: _page(),
              );
            },
          ),
        ),
      ),
    ),
  );

  Widget _page() {
    final left = s.left(animal);
    void next() => Navigator.of(context).maybePop();
    final done = s.closed || left == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _identity(),
        if (s.closed) const NoteBox('Locked results'),
        const SizedBox(height: 10),
        for (final job in s.jobs.values) _card(job),
        if (!done)
          const Padding(
            padding: EdgeInsets.fromLTRB(2, 0, 2, 10),
            child: Text(
              'Save each job on its own. Moving on leaves the rest outstanding.',
              style: TextStyle(color: Herdbook.dim, height: 1.4),
            ),
          ),
        if (s.closed)
          OutlinedButton(onPressed: next, child: const Text('Back to results'))
        else if (done)
          FilledButton(onPressed: next, child: const Text('Next animal'))
        else
          OutlinedButton(onPressed: next, child: const Text('Next animal')),
        if (s.history.any((e) => e.animal == animal))
          ExpansionTile(
            shape: const Border(),
            tilePadding: const EdgeInsets.symmetric(horizontal: 4),
            title: const Text('Entry history', style: TextStyle(fontSize: 14)),
            children: [
              for (final e in s.history.where((e) => e.animal == animal))
                ListTile(
                  title: Text(
                    '${s.jobs[e.job]!.definition.title} · ${e.label}',
                  ),
                  subtitle: Text(
                    [
                      _time(e.at),
                      if (e.reason.isNotEmpty) e.reason,
                    ].join(' · '),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _identity() {
    final a = widget.animal;
    final about = [
      animalTitle(a),
      s.label.split(' / ').last,
    ].where((t) => t.isNotEmpty).join(' · ');
    return Row(
      children: [
        TagBadge(a),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tag $tag',
                style: const TextStyle(
                  fontSize: 23,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(about, style: const TextStyle(color: Herdbook.dim)),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Animal history',
          icon: const Icon(Icons.history, color: Herdbook.dim),
          onPressed: saving != null
              ? null
              : () => showAnimalHistory(context, widget.book, a, s.label),
        ),
      ],
    );
  }

  Widget _card(ActivityJob job) {
    final d = drafts[job.id]!;
    final entry = s.result(animal, job.id);
    final step = _step(job, entry, d);
    final resting = step == _Step.rest;
    final (fill, line) = !resting || entry == null
        ? (Herdbook.paper, Herdbook.line)
        : entry.skipped
        ? (Herdbook.skipped, Herdbook.skippedLine)
        : (Herdbook.done, Herdbook.doneLine);
    return Padding(
      key: ValueKey('job-${job.id}'),
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        key: d.card,
        constraints: BoxConstraints(minHeight: resting ? d.height : 0),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: fill,
          border: Border.all(color: line),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: resting
              ? _summary(job, entry, d)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _form(job, entry, d, step),
                ),
        ),
      ),
    );
  }

  static const _name = TextStyle(fontSize: 16, fontWeight: FontWeight.bold);
  static const _small = TextStyle(
    fontSize: 13,
    height: 1.4,
    color: Herdbook.dim,
  );

  /// A saved job, or a dose that has not been opened.
  Widget _summary(ActivityJob job, Entry? entry, _Draft d) {
    final bottle = '${job.product} · ${job.batch}';
    void open(_Step step) => setState(() => d.go(step));
    final was = entry == null
        ? null
        : s.history.where((e) => e.id == entry.previous).firstOrNull;
    return Row(
      children: [
        JobMark(entry, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(job.definition.title, style: _name),
              if (entry == null) ...[
                const Text('Outstanding', style: _small),
                if (_dose(job)) Text(bottle, style: _small),
              ] else if (entry.skipped)
                Text(
                  entry.label,
                  style: const TextStyle(
                    height: 1.4,
                    fontWeight: FontWeight.bold,
                    color: Herdbook.amber,
                  ),
                )
              else if (_dose(job))
                Text('1 dose · $bottle', style: _small)
              else
                Text(
                  entry.value == true ? 'Done' : entry.label,
                  style: const TextStyle(
                    fontSize: 24,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (was != null)
                Text('Was ${was.label} · ${entry!.reason}', style: _small),
              if (entry != null)
                Text(
                  'Saved on this device · ${_time(entry.at)}',
                  style: _small,
                ),
            ],
          ),
        ),
        if (!s.closed)
          if (entry == null)
            FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              onPressed: () => open(_Step.record),
              child: const Text('Open'),
            )
          else
            TextButton(
              onPressed: () => open(
                entry.skipped
                    ? _Step.record
                    : _dose(job)
                    ? _Step.notDone
                    : _Step.correct,
              ),
              child: Text(entry.skipped ? 'Do now' : 'Correct'),
            ),
      ],
    );
  }

  /// The weight that Save would record, or null while the entry is not valid.
  int? _reading(ActivityJob job, _Draft d) {
    try {
      return job.definition.parse(d.answer.text) as int;
    } on FormatException {
      return null;
    }
  }

  List<Widget> _form(ActivityJob job, Entry? prior, _Draft d, _Step step) {
    final title = job.definition.title;
    final kg = job.definition.kind == InputKind.weight ? ' · kg' : '';
    final first = prior == null;
    final heading = switch (step) {
      _Step.correct => 'Correct $title$kg',
      _Step.skip => 'Skip $title',
      _Step.notDone =>
        _dose(job) ? 'Was no dose given?' : 'Was this job not done?',
      _ => first ? '$title$kg' : '$title after all$kg',
    };
    final asksWhy = step != _Step.record;
    final (label, ready) = _action(job, prior, d, step);
    void go(_Step next) => setState(() => d.go(next));
    return [
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            if (step == _Step.record) ...[
              JobMark(prior, size: 28),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(heading, style: _name)),
            if (step == _Step.record && first && !_dose(job))
              TextButton(
                onPressed: () => go(_Step.skip),
                child: const Text('Skip'),
              ),
          ],
        ),
      ),
      if (!first) FactRow('Saved now', prior.label),
      if (step == _Step.record || step == _Step.correct)
        if (_dose(job)) ...[
          FactRow('Product', job.product),
          FactRow('Batch', job.batch),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Confirm only after the dose has been given to $tag.',
              style: const TextStyle(color: Herdbook.dim, height: 1.4),
            ),
          ),
        ] else
          _input(job, d),
      if (asksWhy) ..._why(job, d, step),
      if (d.error.isNotEmpty) NoteBox(d.error, kind: NoteKind.problem),
      FilledButton(
        key: ValueKey('save-${job.id}'),
        style: _dose(job) && step == _Step.record
            ? FilledButton.styleFrom(backgroundColor: Herdbook.leaf)
            : null,
        onPressed: saving == null && ready ? () => save(job) : null,
        child: Text(
          saving == job.id ? 'Saving…' : label,
          textAlign: TextAlign.center,
        ),
      ),
      if (step != _Step.record || !first || _dose(job))
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (step == _Step.record && _dose(job) && first)
              TextButton(
                onPressed: () => go(_Step.skip),
                child: const Text('Skip with reason'),
              ),
            TextButton(
              onPressed: () => setState(d.clear),
              child: Text(first ? 'Back' : 'Keep the saved result'),
            ),
            if (step == _Step.record && !first)
              TextButton(
                onPressed: () => go(_Step.skip),
                child: const Text('Change the reason'),
              ),
            if (step == _Step.correct)
              TextButton(
                onPressed: () => go(_Step.notDone),
                child: const Text('Not done at all'),
              ),
          ],
        ),
    ];
  }

  /// What the button says and whether it can be pressed.
  (String, bool) _action(ActivityJob job, Entry? prior, _Draft d, _Step step) {
    final kind = job.definition.kind;
    if (step == _Step.skip || step == _Step.notDone) {
      if (d.why.isEmpty) return ('Choose a reason', false);
      if (step == _Step.skip) return ('Record skip for $tag', true);
      return (
        _dose(job) ? 'Record no dose for $tag' : 'Record not done for $tag',
        true,
      );
    }
    final Object? value = switch (kind) {
      InputKind.weight => _reading(job, d),
      InputKind.choice => d.choice.isEmpty ? null : d.choice,
      InputKind.note =>
        d.answer.text.trim().isEmpty ? null : d.answer.text.trim(),
      InputKind.vaccination || InputKind.confirmation => true,
    };
    final shown = value is int ? weightText(value) : 'result';
    if (value == null) {
      return (
        kind == InputKind.weight
            ? 'Enter weight for $tag'
            : 'Enter result for $tag',
        false,
      );
    }
    if (step == _Step.correct) {
      if (kind != InputKind.confirmation && value == prior!.value) {
        return ('Same as the saved result', false);
      }
      if (d.why.isEmpty) return ('Choose a reason', false);
      return ('Change to $shown for $tag', true);
    }
    return (
      switch (kind) {
        InputKind.vaccination => 'Confirm 1 dose for $tag',
        InputKind.confirmation => 'Confirm ${job.definition.title} for $tag',
        _ => 'Save $shown for $tag',
      },
      true,
    );
  }

  List<Widget> _why(ActivityJob job, _Draft d, _Step step) {
    final reasons = switch (step) {
      _Step.correct => ['Entered wrongly', 'Checked again'],
      _Step.notDone => [
        _dose(job) ? 'Confirmed by mistake' : 'Entered by mistake',
        'Wrong animal',
      ],
      _ => ['Needs review', 'Animal absent'],
    };
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          step == _Step.correct ? 'Why is it changing?' : 'Reason',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      DropdownButtonFormField<String>(
        key: ValueKey('reason-${job.id}-${step.name}'),
        value: d.reason.isEmpty ? null : d.reason,
        isExpanded: true,
        hint: const Text('Choose a reason'),
        items: [
          for (final r in [...reasons, _own])
            DropdownMenuItem(value: r, child: Text(r)),
        ],
        onChanged: (v) => setState(() => d.reason = v!),
      ),
      if (d.reason == _own)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: TextField(
            key: ValueKey('note-${job.id}'),
            controller: d.note,
            decoration: const InputDecoration(hintText: 'Type the reason'),
            onChanged: (_) => setState(() {}),
          ),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Text(switch (step) {
          _Step.correct => 'The first entry stays in the history.',
          _Step.notDone =>
            'The first entry stays in the history. You can still do this job later.',
          _ =>
            'Skip only this activity. A skip never counts as a completed result.',
        }, style: const TextStyle(color: Herdbook.dim, height: 1.4)),
      ),
    ];
  }

  Widget _input(ActivityJob job, _Draft d) {
    final kind = job.definition.kind;
    if (kind == InputKind.vaccination || kind == InputKind.confirmation) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text(
          'Confirm only if you completed this action for this animal.',
          style: TextStyle(color: Herdbook.dim, height: 1.4),
        ),
      );
    }
    final weighing = kind == InputKind.weight;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: kind == InputKind.choice
          ? DropdownButtonFormField<String>(
              value: d.choice.isEmpty ? null : d.choice,
              isExpanded: true,
              hint: const Text('Select outcome'),
              items: [
                for (final c in job.definition.choices)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => d.choice = v!),
            )
          : TextField(
              key: ValueKey('answer-${job.id}'),
              controller: d.answer,
              autofocus: weighing && firstVisit && job.id == s.jobs.keys.first,
              keyboardType: weighing
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              textAlign: weighing ? TextAlign.center : TextAlign.start,
              style: weighing
                  ? const TextStyle(
                      fontSize: 36,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    )
                  : null,
              decoration: InputDecoration(
                hintText: weighing ? '0.0' : 'Observation',
                hintStyle: const TextStyle(color: Color(0xffb5ad9c)),
                contentPadding: weighing
                    ? const EdgeInsets.symmetric(horizontal: 12, vertical: 9)
                    : null,
                errorText:
                    weighing &&
                        d.answer.text.trim().isNotEmpty &&
                        _reading(job, d) == null
                    ? 'Enter positive kg with up to three decimals.'
                    : null,
              ),
              onChanged: (_) => setState(() {}),
            ),
    );
  }
}

String _time(DateTime at) {
  final local = at.toLocal().toString();
  final today = DateTime.now().toString().substring(0, 10);
  return local.startsWith(today)
      ? local.substring(11, 16)
      : local.substring(0, 16);
}
