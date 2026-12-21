import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../herd/tag_lookup.dart';
import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'animal_page.dart';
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
        builder: (_) => AnimalPage(book: widget.book, session: s, animal: a),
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
