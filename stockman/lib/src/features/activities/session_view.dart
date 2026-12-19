import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../herd/tag_lookup.dart';
import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'cattle_register.dart';
import 'setup.dart';
import 'workbook.dart';

class SessionView extends StatefulWidget {
  const SessionView({super.key, required this.book, required this.session});
  final ActivityBook book;
  final FieldSession session;

  @override
  State<SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  FieldSession get s => widget.session;
  String query = '';
  bool remainingOnly = false, busy = false, confirming = false;
  String message = '';
  final search = TextEditingController();
  final scroll = ScrollController();

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> export() async {
    if (busy) return;
    setState(() {
      busy = true;
      message = '';
    });
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Save activity results',
        fileName:
            'StockMan-${s.started.toLocal().toString().substring(0, 10)}-${s.id.substring(0, 8)}-${s.history.length}.xlsx',
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        bytes: resultWorkbook(s),
      );
      if (mounted) {
        setState(
          () => message = path == null
              ? 'Export cancelled.'
              : 'Workbook exported.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => message = 'Export failed. The session is still on this device.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> finish() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.book.finish(s.id);
      if (mounted) {
        setState(() {
          confirming = false;
          message = 'Finished on this device.';
        });
      }
    } catch (e) {
      if (mounted) setState(() => message = saveProblem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> capture(Cattle a) async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _AnimalPage(book: widget.book, session: s, animal: a),
      ),
    );
    if (!mounted) return;
    if (query.isNotEmpty && scroll.hasClients) scroll.jumpTo(0);
    search.clear();
    setState(() {
      query = '';
      confirming = false;
      message = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = findTags(s.animals.values, query);
    final rows = filtered.matches
        .where((a) => !remainingOnly || s.left(a.id) > 0)
        .toList();
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(s.closed ? 'Session results' : 'Record activities'),
          actions: [
            if (!s.closed)
              TextButton(
                onPressed: busy ? null : () => Navigator.pop(context),
                child: const Text('Pause'),
              ),
          ],
        ),
        body: ListView.builder(
          controller: scroll,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(14),
          itemCount: rows.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(s.label, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    '${s.animals.length} selected · ${s.outstanding} outstanding · Device only',
                  ),
                  const SizedBox(height: 8),
                  for (final job in s.jobs.values) _progress(job),
                  ExpansionTile(
                    title: const Text('Review and export'),
                    subtitle: Text('${s.skipped} skipped · No cloud sync'),
                    initiallyExpanded: s.closed,
                    children: [
                      const Text(
                        'Exports one row per animal and activity. Keep the file private.',
                      ),
                      OutlinedButton.icon(
                        onPressed: busy ? null : export,
                        icon: const Icon(Icons.file_download_outlined),
                        label: const Text('Export Excel copy'),
                      ),
                      if (!s.closed && s.outstanding > 0)
                        const Text(
                          'Check outstanding cattle before finishing.',
                        ),
                      if (!s.closed && s.outstanding == 0)
                        if (!confirming)
                          FilledButton(
                            onPressed: () => setState(() => confirming = true),
                            child: const Text('Finish session'),
                          )
                        else ...[
                          Text(
                            'Lock these results with ${s.skipped} skipped? You can still export them.',
                          ),
                          Wrap(
                            children: [
                              TextButton(
                                onPressed: busy
                                    ? null
                                    : () => setState(() => confirming = false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: busy ? null : finish,
                                child: const Text('Lock results'),
                              ),
                            ],
                          ),
                        ],
                      if (message.isNotEmpty) Text(message),
                    ],
                  ),
                  TextField(
                    controller: search,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      labelText: 'Find tag',
                    ),
                    onChanged: (value) => setState(() => query = value),
                  ),
                  if (filtered.exactCount > 1)
                    const Text(
                      'Duplicate tag. Check group, colour and ID before choosing.',
                    ),
                  if (!s.closed)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: FilterChip(
                        label: const Text('Outstanding only'),
                        selected: remainingOnly,
                        onSelected: (v) => setState(() => remainingOnly = v),
                      ),
                    ),
                  if (rows.isEmpty)
                    Text(
                      query.isNotEmpty
                          ? 'No matching cattle in this list.'
                          : 'Nothing outstanding.',
                    ),
                ],
              );
            }
            final a = rows[i - 1];
            final left = s.left(a.id);
            return Card(
              child: ListTile(
                key: ValueKey(a.id),
                onTap: busy ? null : () => capture(a),
                title: Text(
                  a.tagNumber,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  [
                    animalDetail(a),
                    for (final j in s.jobs.values)
                      '${j.definition.title} · ${s.result(a.id, j.id)?.label ?? "Outstanding"}',
                  ].join('\n'),
                ),
                trailing: left > 0
                    ? Text('$left left')
                    : const Icon(Icons.chevron_right),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _progress(ActivityJob job) {
    final tally = s.totals(job.id);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            job.definition.title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            '${tally.done} done · ${tally.skipped} skipped · ${tally.left} left',
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: tally.done / s.animals.length),
        ],
      ),
    );
  }
}

class _AnimalPage extends StatefulWidget {
  const _AnimalPage({
    required this.book,
    required this.session,
    required this.animal,
  });
  final ActivityBook book;
  final FieldSession session;
  final Cattle animal;

  @override
  State<_AnimalPage> createState() => _AnimalPageState();
}

class _AnimalPageState extends State<_AnimalPage> {
  FieldSession get s => widget.session;
  String get animal => widget.animal.id;
  String? active;
  bool busy = false;
  String raw = '', reason = '', skip = '', error = '';
  bool skipping = false;

  @override
  void initState() {
    super.initState();
    active = next();
  }

  String? next() {
    for (final id in s.jobs.keys) {
      if (s.result(animal, id) == null) return id;
    }
    return null;
  }

  void choose(String? id) {
    setState(() {
      active = id;
      raw = '';
      reason = '';
      skip = '';
      error = '';
      skipping = false;
    });
  }

  Future<void> save(ActivityJob job, Entry? prior) async {
    if (busy || active != job.id) return;
    if (skipping && skip.trim().isEmpty) {
      setState(() => error = 'Give a reason for skipping.');
      return;
    }
    setState(() {
      busy = true;
      error = '';
    });
    final kind = job.definition.kind;
    final confirm =
        kind == InputKind.vaccination || kind == InputKind.confirmation;
    try {
      await widget.book.record(
        s.id,
        animal,
        job.id,
        raw: skipping
            ? ''
            : confirm
            ? 'confirmed'
            : raw,
        skip: skipping ? skip.trim() : '',
        previous: prior?.id,
        reason: reason,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      choose(next());
    } catch (e) {
      if (mounted) setState(() => error = saveProblem(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.animal;
    final job = s.jobs[active];
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Tag ${a.tagNumber}'),
          actions: [
            IconButton(
              tooltip: 'Animal history',
              icon: const Icon(Icons.history),
              onPressed: busy
                  ? null
                  : () => showAnimalHistory(context, widget.book, a, s.label),
            ),
          ],
        ),
        body: AbsorbPointer(
          absorbing: busy,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(s.label),
              Text(animalDetail(a)),
              if (job != null && !s.closed)
                _form(job)
              else ...[
                const SizedBox(height: 12),
                Text(
                  s.closed
                      ? 'Locked results'
                      : 'All activities accounted for on this device.',
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(s.closed ? 'Back to results' : 'Next animal'),
                ),
              ],
              for (final j in s.jobs.values) _line(j),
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
    );
  }

  Widget _line(ActivityJob j) {
    final e = s.result(animal, j.id);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(j.definition.title),
      subtitle: Text(e?.label ?? 'Outstanding'),
      trailing: s.closed || active == j.id
          ? null
          : TextButton(
              onPressed: () => choose(j.id),
              child: Text(e == null ? 'Open' : 'Correct'),
            ),
    );
  }

  Widget _form(ActivityJob job) {
    final t = job.definition;
    final prior = s.result(animal, job.id);
    final verb = switch (t.kind) {
      InputKind.weight => 'Save weight',
      InputKind.vaccination => 'Confirm vaccination',
      InputKind.confirmation => 'Confirm action',
      _ => 'Save result',
    };
    return Card(
      key: ValueKey(job.id),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.title, style: Theme.of(context).textTheme.titleLarge),
            if (t.kind == InputKind.vaccination)
              Text('${job.product} · Batch ${job.batch}'),
            if (prior != null) ...[
              Text('Correcting ${prior.label}'),
              TextField(
                key: const ValueKey('reason'),
                decoration: const InputDecoration(
                  labelText: 'Correction reason',
                ),
                onChanged: (v) => reason = v,
              ),
            ],
            if (skipping)
              TextField(
                key: const ValueKey('skip'),
                decoration: const InputDecoration(labelText: 'Skip reason'),
                onChanged: (v) => skip = v,
              )
            else if (t.kind == InputKind.choice)
              DropdownButton<String>(
                value: raw.isEmpty ? null : raw,
                isExpanded: true,
                hint: const Text('Select outcome'),
                items: [
                  for (final c in t.choices)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => raw = v!),
              )
            else if (t.kind == InputKind.weight || t.kind == InputKind.note)
              TextField(
                key: const ValueKey('answer'),
                keyboardType: t.kind == InputKind.weight
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: t.kind == InputKind.weight
                      ? 'Weight (kg)'
                      : 'Observation',
                ),
                onChanged: (v) => raw = v,
              )
            else
              const Text(
                'Confirm only if you completed this action for the selected animal.',
              ),
            if (error.isNotEmpty)
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: busy ? null : () => save(job, prior),
              child: Text(
                busy
                    ? 'Saving…'
                    : '${skipping ? "Record skip" : verb} · ${widget.animal.tagNumber}',
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                skipping = !skipping;
                skip = '';
                raw = '';
                error = '';
              }),
              child: Text(skipping ? 'Back to activity' : 'Skip this activity'),
            ),
          ],
        ),
      ),
    );
  }
}
