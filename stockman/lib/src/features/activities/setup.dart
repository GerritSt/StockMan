import 'package:flutter/material.dart';

import '../../models/cattle_profile.dart';
import 'activity_book.dart';

String saveProblem(Object e) => e is FormatException
    ? e.message
    : 'Could not confirm the save. Reopen StockMan and check the record before retrying.';

class SessionSetup extends StatefulWidget {
  const SessionSetup({
    super.key,
    required this.book,
    required this.camps,
    this.reuse,
  });
  final ActivityBook book;
  final Camps camps;
  final FieldSession? reuse;

  @override
  State<SessionSetup> createState() => _SessionSetupState();
}

class _SessionSetupState extends State<SessionSetup> {
  late Future<List<CampOption>> locations = widget.camps();
  late final selected = <String>[...?widget.reuse?.jobs.keys];
  final checked = <String>{};
  CampOption? location;
  Future<List<Cattle>>? request;
  String product = '', batch = '', error = '';
  bool saving = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void load(CampOption c) {
    setState(() {
      location = c;
      checked.clear();
      error = '';
      request = c.load();
    });
  }

  Future<void> start(List<Cattle> list) async {
    if (saving || location == null) return;
    setState(() {
      saving = true;
      error = '';
    });
    try {
      final jobs = [
        for (final id in selected)
          ActivityJob(
            widget.book.templates.firstWhere((t) => t.id == id),
            product: id == 'vaccine' ? product.trim() : '',
            batch: id == 'vaccine' ? batch.trim() : '',
          ),
      ];
      final session = await widget.book.start(
        location!,
        list.where((a) => checked.contains(a.id)).toList(),
        jobs,
      );
      if (mounted) Navigator.of(context).pop(session);
    } catch (e) {
      if (mounted) {
        setState(() {
          saving = false;
          error = saveProblem(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !saving,
    child: Scaffold(
      appBar: AppBar(title: const Text('New session')),
      body: AbsorbPointer(
        absorbing: saving,
        child: FutureBuilder<List<Cattle>>(
          future: request,
          builder: (context, snap) {
            final ready =
                snap.connectionState == ConnectionState.done && snap.hasData;
            final list = ready ? snap.requireData : <Cattle>[];
            final tagged = list.where((a) => a.tagNumber.trim().isNotEmpty);
            final templates = widget.book.templates;
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(12),
                    itemCount: 1 + list.length,
                    itemBuilder: (context, i) {
                      if (i > 0) {
                        final a = list[i - 1];
                        return CheckboxListTile(
                          title: Text(
                            a.tagNumber.trim().isEmpty ? 'No tag' : a.tagNumber,
                          ),
                          subtitle: Text(animalDetail(a)),
                          value: checked.contains(a.id),
                          onChanged: a.tagNumber.trim().isEmpty
                              ? null
                              : (v) => setState(() {
                                  if (v == true) {
                                    checked.add(a.id);
                                  } else {
                                    checked.remove(a.id);
                                  }
                                }),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '1. Choose activities',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const Text(
                            'Tap in work order. Unselect to remove a step.',
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final t in templates)
                                FilterChip(
                                  label: Text(
                                    selected.contains(t.id)
                                        ? '${selected.indexOf(t.id) + 1}. ${t.title}'
                                        : t.title,
                                  ),
                                  selected: selected.contains(t.id),
                                  onSelected: (v) => setState(() {
                                    if (v) {
                                      selected.add(t.id);
                                    } else {
                                      selected.remove(t.id);
                                    }
                                  }),
                                ),
                            ],
                          ),
                          if (selected.contains('vaccine')) ...[
                            TextFormField(
                              key: const ValueKey('product'),
                              initialValue: product,
                              decoration: const InputDecoration(
                                labelText: 'Vaccine product',
                              ),
                              onChanged: (v) => product = v,
                            ),
                            TextFormField(
                              key: const ValueKey('batch'),
                              initialValue: batch,
                              decoration: const InputDecoration(
                                labelText: 'Batch',
                              ),
                              onChanged: (v) => batch = v,
                            ),
                            const Text(
                              'Use a separate session if the batch changes.',
                            ),
                          ],
                          const SizedBox(height: 20),
                          Text(
                            '2. Confirm the list',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          FutureBuilder<List<CampOption>>(
                            future: locations,
                            builder: (context, places) {
                              if (places.connectionState !=
                                  ConnectionState.done) {
                                return const LinearProgressIndicator();
                              }
                              if (places.hasError) {
                                return TextButton(
                                  onPressed: () => setState(
                                    () => locations = widget.camps(),
                                  ),
                                  child: const Text(
                                    'Could not load camps. Retry',
                                  ),
                                );
                              }
                              if (places.requireData.isEmpty) {
                                return const Text(
                                  'Add a farm and camp in Profile first.',
                                );
                              }
                              return DropdownButton<CampOption>(
                                isExpanded: true,
                                value: location,
                                hint: const Text('Choose farm and camp'),
                                items: [
                                  for (final c in places.requireData)
                                    DropdownMenuItem(
                                      value: c,
                                      child: Text(
                                        c.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                                onChanged: (c) {
                                  if (c != null) load(c);
                                },
                              );
                            },
                          ),
                          if (snap.connectionState == ConnectionState.waiting)
                            const LinearProgressIndicator(),
                          if (snap.hasError && location != null)
                            TextButton(
                              onPressed: () => load(location!),
                              child: const Text('Herd unavailable. Retry'),
                            ),
                          if (ready && list.isEmpty)
                            const Text('No cattle loaded for this camp.'),
                          if (list.isNotEmpty) ...[
                            Text(
                              '${list.length} loaded. Compare with your list before starting. Only selected animals count.',
                            ),
                            TextButton(
                              onPressed: () => setState(() {
                                if (checked.length == tagged.length) {
                                  checked.clear();
                                } else {
                                  checked.addAll(tagged.map((a) => a.id));
                                }
                              }),
                              child: Text(
                                checked.length == tagged.length
                                    ? 'Clear selection'
                                    : 'Select loaded tags',
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (error.isNotEmpty)
                          Text(
                            error,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        FilledButton(
                          onPressed:
                              ready &&
                                  selected.isNotEmpty &&
                                  checked.isNotEmpty &&
                                  !saving
                              ? () => start(list)
                              : null,
                          child: Text(
                            saving
                                ? 'Saving…'
                                : checked.length == 1
                                ? 'Start with 1 animal'
                                : 'Start with ${checked.length} cattle',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

String animalDetail(Cattle a) => [
  if (a.tagColour != null) a.tagColour!,
  if (a.groupName != null) a.groupName!,
  'ID …${a.id.length > 6 ? a.id.substring(a.id.length - 6) : a.id}',
].join(' · ');

class TemplateEditor extends StatefulWidget {
  const TemplateEditor({super.key, required this.book, this.template});
  final ActivityBook book;
  final Activity? template;

  @override
  State<TemplateEditor> createState() => _TemplateEditorState();
}

class _TemplateEditorState extends State<TemplateEditor> {
  late String title = widget.template?.title ?? '';
  late String choices = widget.template?.choices.join(', ') ?? '';
  late InputKind kind = widget.template?.kind ?? InputKind.confirmation;
  bool busy = false;
  String problem = '';

  Future<void> save() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await widget.book.saveTemplate(
        title,
        kind,
        kind == InputKind.choice
            ? choices.split(',').map((v) => v.trim()).toList()
            : [],
        editing: widget.template,
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          problem = saveProblem(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.template == null ? 'Add activity' : 'Edit activity'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            initialValue: title,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Activity name'),
            onChanged: (v) => title = v,
          ),
          if (widget.template == null)
            DropdownButton<InputKind>(
              value: kind,
              isExpanded: true,
              items: const [
                DropdownMenuItem(
                  value: InputKind.confirmation,
                  child: Text('Confirm an action'),
                ),
                DropdownMenuItem(
                  value: InputKind.choice,
                  child: Text('Choose from a list'),
                ),
                DropdownMenuItem(
                  value: InputKind.note,
                  child: Text('Short observation'),
                ),
              ],
              onChanged: (v) => setState(() => kind = v!),
            )
          else
            Text('Record type · ${kind.name}'),
          if (kind == InputKind.choice)
            TextFormField(
              initialValue: choices,
              maxLength: 250,
              decoration: const InputDecoration(
                labelText: 'Choices, separated by commas',
              ),
              onChanged: (v) => choices = v,
            ),
          const SizedBox(height: 12),
          const Text(
            'Existing sessions keep their original settings. Custom records do not change the herd.',
          ),
          if (problem.isNotEmpty)
            Text(
              problem,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          FilledButton(
            onPressed: busy ? null : save,
            child: const Text('Save template'),
          ),
        ],
      ),
    ),
  );
}
