import 'package:flutter/material.dart';

import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'look.dart';

String saveProblem(Object e) => e is FormatException
    ? e.message
    : 'Could not confirm the save. Reopen StockMan and check the record before retrying.';

/// Tells apart two animals with the same tag.
String animalDetail(Cattle a) => [
  if (a.groupName != null) a.groupName!,
  'ID …${a.id.length > 6 ? a.id.substring(a.id.length - 6) : a.id}',
].join(' · ');

/// The agreed fixed order. Open checks sit together and a dose comes last.
List<Activity> sessionOrder(Iterable<Activity> all) {
  int rank(Activity a) => switch (a.kind) {
    InputKind.weight => 0,
    InputKind.vaccination => 3,
    _ => a.id == 'tag' ? 1 : 2,
  };
  return [
    for (var place = 0; place < 4; place++)
      ...all.where((a) => rank(a) == place),
  ];
}

/// Plan the work, choose the cattle, then check both and the bottle. Only
/// Start on the last step writes anything.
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
  late final selected = {...?widget.reuse?.jobs.keys};
  final checked = <String>{};
  final product = TextEditingController(), batch = TextEditingController();
  CampOption? location;
  Future<List<Cattle>>? request;
  int step = 0;
  String error = '';
  bool compared = false, saving = false;

  List<Activity> get plan => [
    for (final t in sessionOrder(widget.book.templates))
      if (selected.contains(t.id)) t,
  ];
  bool get dosing => selected.contains('vaccine');

  @override
  void dispose() {
    product.dispose();
    batch.dispose();
    super.dispose();
  }

  void go(int next) {
    FocusScope.of(context).unfocus();
    setState(() {
      step = next;
      error = '';
    });
  }

  /// Another camp means other cattle, and perhaps another bottle.
  void load(CampOption c) => setState(() {
    if (location != c) {
      product.clear();
      batch.clear();
      compared = false;
    }
    location = c;
    checked.clear();
    request = c.load();
  });

  Future<void> create() async {
    final before = {for (final t in widget.book.templates) t.id};
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemplateEditor(book: widget.book),
      ),
    );
    if (!mounted) return;
    setState(
      () => selected.addAll([
        for (final t in widget.book.templates)
          if (!before.contains(t.id)) t.id,
      ]),
    );
  }

  Future<void> start(List<Cattle> list) async {
    if (saving || location == null) return;
    setState(() {
      saving = true;
      error = '';
    });
    try {
      final session = await widget.book.start(location!, list, [
        for (final t in plan)
          ActivityJob(
            t,
            product: t.id == 'vaccine' ? product.text.trim() : '',
            batch: t.id == 'vaccine' ? batch.text.trim() : '',
          ),
      ]);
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
    canPop: !saving && step == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !saving) go(step - 1);
    },
    child: Scaffold(
      body: AbsorbPointer(
        absorbing: saving,
        child: FutureBuilder<List<Cattle>>(
          future: request,
          builder: (context, snap) {
            final ready =
                snap.connectionState == ConnectionState.done && snap.hasData;
            final all = ready ? snap.requireData : <Cattle>[];
            final list = all.where((a) => checked.contains(a.id)).toList();
            final rows = switch (step) {
              0 => _plan(),
              1 => _cattle(snap, all),
              _ => _check(all, list),
            };
            return Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    key: ValueKey(step),
                    padding: const EdgeInsets.all(12),
                    itemCount: rows.length + 1,
                    itemBuilder: (_, i) => i == 0 ? _heading() : rows[i - 1],
                  ),
                ),
                ActionBar(children: _actions(list)),
              ],
            );
          },
        ),
      ),
    ),
  );

  Widget _heading() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Kicker('New session · ${step + 1} of 3')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
      Row(
        spacing: 6,
        children: [
          for (var i = 0; i < 3; i++)
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i <= step ? Herdbook.leaf : Herdbook.line,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 22, bottom: 14),
        child: Text(
          ['Plan your session', 'Choose cattle', 'Check your list'][step],
          style: pageTitle,
        ),
      ),
    ],
  );

  List<Widget> _actions(List<Cattle> list) {
    final count = list.length == 1 ? '1 animal' : '${list.length} cattle';
    switch (step) {
      case 0:
        final missing = location == null
            ? 'Choose a camp'
            : selected.isEmpty
            ? 'Choose an activity'
            : dosing &&
                  (product.text.trim().isEmpty || batch.text.trim().isEmpty)
            ? 'Enter product and batch'
            : null;
        return [
          FilledButton(
            onPressed: missing == null ? () => go(1) : null,
            child: Text(missing ?? 'Choose cattle'),
          ),
        ];
      case 1:
        return [
          FilledButton(
            onPressed: list.isEmpty ? null : () => go(2),
            child: Text(list.isEmpty ? 'Choose cattle' : 'Review $count'),
          ),
        ];
      default:
        // Edit list takes the place Review had, so a second tap goes back.
        return [
          if (error.isNotEmpty) NoteBox(error, kind: NoteKind.problem),
          FilledButton(
            onPressed: saving || (dosing && !compared)
                ? null
                : () => start(list),
            child: Text(
              saving
                  ? 'Saving…'
                  : dosing && !compared
                  ? 'Compare the bottle first'
                  : 'Start with $count',
            ),
          ),
          OutlinedButton(
            onPressed: () => go(1),
            child: const Text('Edit list'),
          ),
        ];
    }
  }

  static const _label = TextStyle(fontSize: 15, fontWeight: FontWeight.bold);
  static const _small = TextStyle(
    fontSize: 13,
    height: 1.4,
    color: Herdbook.dim,
  );

  List<Widget> _plan() => [
    const Text('Farm and camp', style: _label),
    const SizedBox(height: 6),
    FutureBuilder<List<CampOption>>(
      future: locations,
      builder: (context, places) {
        if (places.connectionState != ConnectionState.done) {
          return const LinearProgressIndicator();
        }
        if (places.hasError) {
          return OutlinedButton(
            onPressed: () => setState(() => locations = widget.camps()),
            child: const Text('Could not load camps. Retry'),
          );
        }
        if (places.requireData.isEmpty) {
          return const NoteBox('Add a farm and camp in Profile first.');
        }
        return DropdownButtonFormField<CampOption>(
          value: location,
          isExpanded: true,
          hint: const Text('Choose farm and camp'),
          items: [
            for (final c in places.requireData)
              DropdownMenuItem(
                value: c,
                child: Text(c.label, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (c) {
            if (c != null && c != location) load(c);
          },
        );
      },
    ),
    const SizedBox(height: 18),
    Row(
      children: [
        Expanded(child: Text('Activities · ${selected.length}', style: _label)),
        const Text('Tap to choose', style: _small),
      ],
    ),
    const SizedBox(height: 8),
    for (final t in sessionOrder(widget.book.templates)) _activity(t),
    OutlinedButton(
      onPressed: create,
      child: const Text('+ Create custom activity'),
    ),
    const SizedBox(height: 12),
    if (dosing)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              const Text('Vaccine bottle', style: _label),
              const Text(
                'Copy the product and batch from the bottle in your hand.',
                style: _small,
              ),
              for (final (name, label, text) in [
                ('product', 'Product, as printed', product),
                ('batch', 'Batch', batch),
              ])
                TextField(
                  key: ValueKey(name),
                  controller: text,
                  autocorrect: false,
                  enableSuggestions: false,
                  decoration: InputDecoration(labelText: label),
                  onChanged: (_) => setState(() => compared = false),
                ),
              const Text(
                'Use a separate session if the batch changes.',
                style: _small,
              ),
            ],
          ),
        ),
      ),
  ];

  Widget _activity(Activity t) {
    final on = selected.contains(t.id);
    return _Choice(
      on: on,
      onTap: () => setState(() {
        if (!selected.remove(t.id)) selected.add(t.id);
      }),
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: on ? Herdbook.leaf : Herdbook.note,
          foregroundColor: on ? Colors.white : Herdbook.deep,
          child: Icon(on ? Icons.check : Icons.add, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.title, style: _label),
              Text(switch (t.kind) {
                InputKind.weight => 'Weight in kg',
                InputKind.vaccination => 'Product, batch and dose',
                InputKind.choice => 'Choose one result',
                InputKind.confirmation => 'Confirm it was done',
                InputKind.note => 'Short observation',
              }, style: _small),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _cattle(AsyncSnapshot<List<Cattle>> snap, List<Cattle> all) {
    if (snap.connectionState != ConnectionState.done) {
      return const [LinearProgressIndicator()];
    }
    if (snap.hasError) {
      return [
        OutlinedButton(
          onPressed: () => load(location!),
          child: const Text('Herd unavailable. Retry'),
        ),
      ];
    }
    if (all.isEmpty) return const [NoteBox('No cattle loaded for this camp.')];
    final tagged = [
      for (final a in all)
        if (a.tagNumber.trim().isNotEmpty) a.id,
    ];
    final every = checked.length == tagged.length;
    return [
      Row(
        children: [
          Expanded(
            child: Text(
              '${location!.label.split(' / ').last} · ${all.length} loaded',
              style: _label,
            ),
          ),
          TextButton(
            onPressed: () => setState(() {
              checked.clear();
              if (!every) checked.addAll(tagged);
            }),
            child: Text(every ? 'Clear all' : 'Select all'),
          ),
        ],
      ),
      const SizedBox(height: 6),
      for (final a in all) _animal(a),
      TextButton(onPressed: () => go(0), child: const Text('Back to the plan')),
    ];
  }

  Widget _animal(Cattle a) {
    final on = checked.contains(a.id);
    final untagged = a.tagNumber.trim().isEmpty;
    void toggle() => setState(() {
      if (!checked.remove(a.id)) checked.add(a.id);
    });
    final title = animalTitle(a);
    return _Choice(
      on: on,
      onTap: untagged ? null : toggle,
      children: [
        TagBadge(a),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty) Text(title, style: _label),
              Text(
                untagged ? '${animalDetail(a)} · Needs a tag' : animalDetail(a),
                style: _small,
              ),
            ],
          ),
        ),
        Checkbox(value: on, onChanged: untagged ? null : (_) => toggle()),
      ],
    );
  }

  List<Widget> _check(List<Cattle> all, List<Cattle> list) {
    final busy = [
      for (final a in list)
        if (widget.book.sessions.any(
          (s) =>
              !s.closed &&
              s.farmId == location!.farmId &&
              s.campId == location!.campId &&
              s.animals.containsKey(a.id),
        ))
          a.tagNumber,
    ];
    return [
      _panel([
        FactRow('Camp', location!.label.replaceAll(' / ', ' · '), first: true),
        FactRow('Activities', plan.map((t) => t.title).join(' · ')),
      ]),
      if (dosing) ...[
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Herdbook.leaf, width: 2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (name, value) in [
                ('Product', product.text.trim()),
                ('Batch', batch.text.trim()),
              ]) ...[
                Text(name, style: _small),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 25,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ],
          ),
        ),
        _Choice(
          on: compared,
          onTap: () => setState(() => compared = !compared),
          children: [
            Checkbox(
              value: compared,
              onChanged: (v) => setState(() => compared = v!),
            ),
            const SizedBox(width: 6),
            const Expanded(
              child: Text('I compared this with the bottle', style: _label),
            ),
          ],
        ),
      ],
      if (busy.isNotEmpty)
        NoteBox(
          'Already in an open session in this camp: ${busy.join(', ')}. Go back to resume it, or start a separate one here.',
          kind: NoteKind.warning,
        ),
      _panel([
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Text(
            '${list.length} of ${all.length} selected',
            style: _label,
          ),
        ),
        for (final a in list)
          FactRow(
            a.tagNumber,
            animalTitle(a).isEmpty ? animalDetail(a) : animalTitle(a),
          ),
      ]),
    ];
  }

  Widget _panel(List<Widget> children) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );
}

/// A card that turns green when it is part of the plan.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.on,
    required this.onTap,
    required this.children,
  });
  final bool on;
  final VoidCallback? onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    child: Card(
      color: on ? Herdbook.done : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: on ? Herdbook.leaf : Herdbook.line,
          width: on ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: children),
        ),
      ),
    ),
  );
}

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
            DropdownButtonFormField<InputKind>(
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
          const SizedBox(height: 12),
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
          const SizedBox(height: 14),
          FilledButton(
            onPressed: busy ? null : save,
            child: const Text('Save template'),
          ),
        ],
      ),
    ),
  );
}
