import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'animal_page.dart';
import 'look.dart';
import 'setup.dart';
import 'workbook.dart';

enum _Export { saving, saved, cancelled, failed }

/// Check the results, finish, then export. Finishing cannot be undone, so its
/// confirmation puts Keep open where the first button was.
class SessionReview extends StatefulWidget {
  const SessionReview({super.key, required this.book, required this.session});
  final ActivityBook book;
  final FieldSession session;

  @override
  State<SessionReview> createState() => _SessionReviewState();
}

class _SessionReviewState extends State<SessionReview> {
  FieldSession get s => widget.session;
  bool confirming = false, finishing = false;
  String problem = '', file = '';
  _Export? export;

  bool get busy => finishing || export == _Export.saving;

  /// The last number counts the saved entries, so a later copy of the same
  /// session never carries the name of an earlier one.
  String get fileName {
    final day = s.started.toLocal().toString().substring(0, 10);
    final camp = s.label
        .split(' / ')
        .last
        .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-');
    return 'StockMan-$day-$camp-${s.id.substring(0, 8)}-${s.history.length}.xlsx';
  }

  Future<void> save() async {
    if (busy) return;
    setState(() {
      export = _Export.saving;
      file = fileName;
    });
    _Export result;
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save activity results',
        fileName: file,
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        bytes: resultWorkbook(s),
      );
      result = path == null ? _Export.cancelled : _Export.saved;
    } catch (_) {
      result = _Export.failed;
    }
    if (mounted) setState(() => export = result);
  }

  Future<void> finish() async {
    if (busy) return;
    setState(() {
      finishing = true;
      problem = '';
    });
    try {
      await widget.book.finish(s.id);
      confirming = false;
      export = null;
    } catch (e) {
      problem = saveProblem(e);
    }
    if (mounted) setState(() => finishing = false);
  }

  Future<void> open(Cattle animal) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AnimalPage(book: widget.book, session: s, animal: animal),
      ),
    );
    if (mounted) setState(() => export = null);
  }

  void back() => Navigator.of(context).pop();

  @override
  Widget build(BuildContext context) {
    final results = [for (final a in s.animals.values) a];
    return PopScope(
      canPop: !busy && !confirming,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !busy) setState(() => confirming = false);
      },
      child: Scaffold(
        body: AbsorbPointer(
          absorbing: busy,
          child: Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: confirming ? 1 : results.length + 2,
                  itemBuilder: (context, i) => i == 0
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _top(),
                        )
                      : i <= results.length
                      ? AnimalTile(
                          session: s,
                          animal: results[i - 1],
                          onTap: () => open(results[i - 1]),
                        )
                      : s.closed
                      ? const SizedBox()
                      : _links(),
                ),
              ),
              ActionBar(children: _actions()),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _top() {
    final done = s.jobs.keys.fold(0, (n, j) => n + s.totals(j).done);
    return [
      Kicker(s.label),
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 10),
        child: Text(
          s.closed
              ? 'Session finished'
              : confirming
              ? 'Finish session?'
              : 'Review session',
          style: pageTitle,
        ),
      ),
      if (s.closed) ...[
        NoteBox(
          '✓ Finished and saved on this device.\n'
          '$done done · ${s.skipped} skipped. Nothing can change now.',
        ),
        Card(
          child: ListTile(
            title: const Text(
              'Excel',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'One row per animal and activity, for your own workbook. Keep the file private.',
              style: TextStyle(color: Herdbook.dim),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: save,
          ),
        ),
      ] else
        _tally(),
      if (confirming)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Text(
            'Finishing makes these results read-only. You can export them next.',
            style: TextStyle(fontSize: 15, color: Herdbook.dim, height: 1.4),
          ),
        )
      else
        ..._outcome(),
      if (problem.isNotEmpty) NoteBox(problem, kind: NoteKind.problem),
      if (s.closed)
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 14, 2, 8),
          child: Text('Results', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
    ];
  }

  /// What the phone's save window did, in words.
  List<Widget> _outcome() {
    const safe = 'The results are still on this phone.';
    return switch (export) {
      null => const [],
      _Export.saving => const [NoteBox('Opening the save window…')],
      _Export.saved => [
        NoteBox(
          '✓ Excel copy saved\n$file\nOpen it from the folder you chose. $safe',
        ),
      ],
      _Export.cancelled => const [
        NoteBox(
          'Nothing was exported. You closed the save window. $safe',
          kind: NoteKind.warning,
        ),
      ],
      _Export.failed => [
        const NoteBox(
          'The Excel copy was not saved. Free some space or choose another folder. $safe',
          kind: NoteKind.problem,
        ),
        OutlinedButton(onPressed: save, child: const Text('Try again')),
        const SizedBox(height: 10),
      ],
    };
  }

  Widget _tally() => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (final (i, job) in s.jobs.values.indexed)
            if (s.totals(job.id) case final t)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FactRow(
                    switch (job.definition.kind) {
                      InputKind.weight => 'Weights',
                      InputKind.vaccination => 'Confirmed doses',
                      _ => job.definition.title,
                    },
                    '${t.done}',
                    first: i == 0,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      '${t.skipped} skipped · ${t.left} outstanding',
                      style: const TextStyle(fontSize: 13, color: Herdbook.dim),
                    ),
                  ),
                ],
              ),
          FactRow('Cattle needing work', '${s.outstanding}'),
        ],
      ),
    ),
  );

  Widget _links() => Wrap(
    alignment: WrapAlignment.spaceBetween,
    children: [
      TextButton(onPressed: back, child: const Text('Back to list')),
      TextButton(
        onPressed: save,
        child: const Text('Export without finishing'),
      ),
    ],
  );

  List<Widget> _actions() {
    if (s.closed) {
      return [FilledButton(onPressed: back, child: const Text('Done'))];
    }
    if (confirming) {
      return [
        FilledButton(
          onPressed: finish,
          child: Text(finishing ? 'Saving…' : 'Finish session'),
        ),
        OutlinedButton(
          onPressed: () => setState(() => confirming = false),
          child: const Text('Keep open'),
        ),
      ];
    }
    return [
      if (s.outstanding > 0)
        FilledButton(
          onPressed: back,
          child: Text('Continue · ${s.outstanding} cattle outstanding'),
        )
      else
        FilledButton(
          onPressed: () => setState(() {
            confirming = true;
            problem = '';
          }),
          child: const Text('Finish session'),
        ),
    ];
  }
}

/// One animal with its ear tag and a mark for every job.
class AnimalTile extends StatelessWidget {
  const AnimalTile({
    super.key,
    required this.session,
    required this.animal,
    required this.onTap,
  });
  final FieldSession session;
  final Cattle animal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = animalTitle(animal);
    return Card(
      key: ValueKey(animal.id),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              TagBadge(animal),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title.isNotEmpty)
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    Text(
                      animalDetail(animal),
                      style: const TextStyle(fontSize: 13, color: Herdbook.dim),
                    ),
                    JobMarks(session: session, animal: animal),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Herdbook.dim),
            ],
          ),
        ),
      ),
    );
  }
}
