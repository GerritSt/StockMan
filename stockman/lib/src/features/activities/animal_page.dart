import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'cattle_register.dart';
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

/// What was typed for one job. It never outlives this animal's page.
class _Draft {
  final answer = TextEditingController();
  final skip = TextEditingController();
  final reason = TextEditingController();
  final card = GlobalKey();
  String choice = '', error = '';
  bool skipping = false, correcting = false;
  double height = 0;

  bool get unsaved =>
      choice.isNotEmpty ||
      [answer, skip, reason].any((c) => c.text.trim().isNotEmpty);

  void clearAnswer() {
    answer.clear();
    skip.clear();
    choice = '';
    error = '';
  }

  void clear() {
    clearAnswer();
    reason.clear();
    skipping = correcting = false;
  }

  void dispose() {
    answer.dispose();
    skip.dispose();
    reason.dispose();
  }
}

class _AnimalPageState extends State<AnimalPage> {
  FieldSession get s => widget.session;
  String get animal => widget.animal.id;
  String get tag => widget.animal.tagNumber;
  late final drafts = {for (final id in s.jobs.keys) id: _Draft()};
  late final firstVisit = s.jobs.keys.every((j) => s.result(animal, j) == null);
  String? openDose, saving;
  double keypad = 0;

  bool get unsaved => drafts.values.any((d) => d.unsaved);

  @override
  void dispose() {
    for (final d in drafts.values) {
      d.dispose();
    }
    super.dispose();
  }

  Future<void> save(ActivityJob job) async {
    final d = drafts[job.id]!;
    if (saving != null) return;
    if (d.skipping && d.skip.text.trim().isEmpty) {
      setState(() => d.error = 'Give a reason for skipping.');
      return;
    }
    setState(() {
      saving = job.id;
      d.error = '';
    });
    final kind = job.definition.kind;
    try {
      await widget.book.record(
        s.id,
        animal,
        job.id,
        raw: d.skipping
            ? ''
            : switch (kind) {
                InputKind.vaccination || InputKind.confirmation => 'confirmed',
                InputKind.choice => d.choice,
                InputKind.weight || InputKind.note => d.answer.text,
              },
        skip: d.skipping ? d.skip.text.trim() : '',
        previous: s.result(animal, job.id)?.id,
        reason: d.reason.text,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      d.height = d.card.currentContext?.size?.height ?? 0;
      d.clear();
      openDose = null;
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
  Widget build(BuildContext context) {
    final a = widget.animal;
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    keypad = math.max(keypad, inset);
    return PopScope(
      canPop: saving == null && !unsaved,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && saving == null) askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Tag $tag'),
          actions: [
            IconButton(
              tooltip: 'Animal history',
              icon: const Icon(Icons.history),
              onPressed: saving != null
                  ? null
                  : () => showAnimalHistory(context, widget.book, a, s.label),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: saving != null
                  ? null
                  : () => Navigator.of(context).maybePop(),
              child: Text(s.closed ? 'Back to results' : 'Next animal'),
            ),
          ),
        ),
        body: AbsorbPointer(
          absorbing: saving != null,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + keypad - inset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(s.label),
                Text(animalDetail(a)),
                if (s.closed) const Text('Locked results'),
                const SizedBox(height: 8),
                for (final job in s.jobs.values) _card(job),
                if (!s.closed && s.left(animal) == 0)
                  const Text('All activities accounted for on this device.'),
                ExpansionTile(
                  title: const Text('Entry history'),
                  children: [
                    for (final e in s.history.where((e) => e.animal == animal))
                      ListTile(
                        title: Text(
                          '${s.jobs[e.job]!.definition.title} · ${e.label}',
                        ),
                        subtitle: Text('${e.at.toLocal()} ${e.reason}'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(ActivityJob job) {
    final d = drafts[job.id]!;
    final entry = s.result(animal, job.id);
    final form = !s.closed && (entry == null || d.correcting);
    return ConstrainedBox(
      key: ValueKey('job-${job.id}'),
      constraints: BoxConstraints(minHeight: form ? 0 : d.height),
      child: Card(
        key: d.card,
        margin: const EdgeInsets.only(bottom: 12),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(job, entry, d),
              if (form) ..._form(job, entry, d) else ..._result(job, entry),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heading(ActivityJob job, Entry? entry, _Draft d) {
    final (icon, colour, word) = switch (entry) {
      null => (
        Icons.radio_button_unchecked,
        Theme.of(context).colorScheme.outline,
        'Outstanding',
      ),
      Entry(skipped: true) => (
        Icons.remove_circle_outline,
        const Color(0xff8a5a00),
        'Skipped',
      ),
      _ => (
        Icons.check_circle,
        const Color(0xff1b6e3c),
        switch (job.definition.kind) {
          InputKind.weight => 'Weighed',
          InputKind.vaccination => 'Vaccinated',
          InputKind.confirmation => 'Done',
          InputKind.choice || InputKind.note => 'Recorded',
        },
      ),
    };
    return Row(
      children: [
        Icon(icon, color: colour),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.definition.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(word, style: TextStyle(color: colour)),
            ],
          ),
        ),
        if (entry != null && !s.closed)
          TextButton(
            onPressed: () => setState(() {
              if (d.correcting) {
                d.clear();
                openDose = openDose == job.id ? null : openDose;
              } else {
                d.correcting = true;
              }
            }),
            child: Text(d.correcting ? 'Keep' : 'Correct'),
          ),
      ],
    );
  }

  List<Widget> _result(ActivityJob job, Entry? entry) {
    if (entry == null) return const [];
    final dose = job.definition.kind == InputKind.vaccination && !entry.skipped;
    return [
      const SizedBox(height: 8),
      Text(
        dose
            ? '${job.product} · Batch ${job.batch}'
            : entry.skipped
            ? entry.skip
            : entry.label,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
      Text(
        'Saved on this device · ${entry.at.toLocal().toString().substring(0, 16)}',
      ),
    ];
  }

  /// The weight that Save would record, or null while the entry is not valid.
  int? _reading(ActivityJob job, _Draft d) {
    try {
      return job.definition.parse(d.answer.text) as int;
    } on FormatException {
      return null;
    }
  }

  List<Widget> _form(ActivityJob job, Entry? prior, _Draft d) {
    final kind = job.definition.kind;
    final dose = kind == InputKind.vaccination;
    final weighing = kind == InputKind.weight && !d.skipping;
    final reading = weighing ? _reading(job, d) : null;
    final closedDose = dose && openDose != job.id && !d.skipping;
    return [
      if (prior != null) ...[
        Text('Correcting ${prior.label}'),
        TextField(
          key: ValueKey('reason-${job.id}'),
          controller: d.reason,
          decoration: const InputDecoration(labelText: 'Correction reason'),
          onChanged: (_) => setState(() {}),
        ),
      ],
      if (d.skipping)
        TextField(
          key: ValueKey('skip-${job.id}'),
          controller: d.skip,
          decoration: const InputDecoration(labelText: 'Skip reason'),
          onChanged: (_) => setState(() {}),
        )
      else if (dose && !closedDose)
        _bottle(job)
      else if (!dose)
        _input(job, d),
      if (d.error.isNotEmpty)
        Text(
          d.error,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      const SizedBox(height: 12),
      if (closedDose)
        OutlinedButton(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: saving != null
              ? null
              : () => setState(() => openDose = job.id),
          child: const Text('Open vaccination'),
        )
      else
        FilledButton(
          key: ValueKey('save-${job.id}'),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
          onPressed: saving != null || (weighing && reading == null)
              ? null
              : () => save(job),
          child: Text(
            saving == job.id
                ? 'Saving…'
                : d.skipping
                ? 'Record skip for $tag'
                : switch (kind) {
                    InputKind.vaccination => 'Confirm 1 dose for $tag',
                    InputKind.weight =>
                      reading == null
                          ? 'Save weight for $tag'
                          : 'Save ${weightText(reading)} for $tag',
                    InputKind.confirmation => 'Confirm action · $tag',
                    InputKind.choice || InputKind.note => 'Save result · $tag',
                  },
          ),
        ),
      TextButton(
        onPressed: () => setState(() {
          d.skipping = !d.skipping;
          d.clearAnswer();
        }),
        child: Text(d.skipping ? 'Back to activity' : 'Skip this activity'),
      ),
    ];
  }

  /// Takes the place of Open vaccination, which pushes Confirm below it.
  Widget _bottle(ActivityJob job) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in [job.product, 'Batch ${job.batch}', 'Tag $tag'])
          Text(
            line,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        const Text('Confirm only if you vaccinated this animal.'),
      ],
    ),
  );

  Widget _input(ActivityJob job, _Draft d) {
    final kind = job.definition.kind;
    return switch (kind) {
      InputKind.choice => DropdownButton<String>(
        value: d.choice.isEmpty ? null : d.choice,
        isExpanded: true,
        hint: const Text('Select outcome'),
        items: [
          for (final c in job.definition.choices)
            DropdownMenuItem(value: c, child: Text(c)),
        ],
        onChanged: (v) => setState(() => d.choice = v!),
      ),
      InputKind.weight || InputKind.note => TextField(
        key: ValueKey('answer-${job.id}'),
        controller: d.answer,
        autofocus:
            kind == InputKind.weight &&
            firstVisit &&
            job.id == s.jobs.keys.first,
        keyboardType: kind == InputKind.weight
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: kind == InputKind.weight ? 'Weight (kg)' : 'Observation',
          errorText:
              kind == InputKind.weight &&
                  d.answer.text.trim().isNotEmpty &&
                  _reading(job, d) == null
              ? 'Enter positive kg with up to three decimals.'
              : null,
          errorMaxLines: 2,
        ),
        onChanged: (_) => setState(() {}),
      ),
      InputKind.vaccination || InputKind.confirmation => const Text(
        'Confirm only if you completed this action for the selected animal.',
      ),
    };
  }
}
