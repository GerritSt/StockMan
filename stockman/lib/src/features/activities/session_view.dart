import 'package:flutter/material.dart';

import '../../herd/tag_lookup.dart';
import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'animal_page.dart';
import 'look.dart';
import 'session_review.dart';

/// The cattle of an open session, with what each one still needs.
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
  bool remainingOnly = false;
  final search = TextEditingController();
  final scroll = ScrollController();

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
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
    setState(() => query = '');
  }

  Future<void> review() async {
    FocusScope.of(context).unfocus();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SessionReview(book: widget.book, session: s),
      ),
    );
    if (!mounted) return;
    // A finished session has nothing left to record here.
    if (s.closed) return Navigator.of(context).pop();
    setState(() {});
  }

  /// A search keeps the exact tag first. Otherwise unfinished cattle lead,
  /// and a skip never hides among the finished ones.
  List<Object> _rows(List<Cattle> found) {
    final shown = found
        .where((a) => !remainingOnly || s.left(a.id) > 0)
        .toList();
    if (query.trim().isNotEmpty) return shown;
    bool skipped(Cattle a) =>
        s.jobs.keys.any((j) => s.result(a.id, j)?.skipped ?? false);
    final open = shown.where((a) => s.left(a.id) > 0).toList();
    final rest = shown.where((a) => s.left(a.id) == 0);
    return [
      for (final (name, group) in [
        ('Outstanding', open),
        ('Skipped jobs', rest.where(skipped).toList()),
        ('Finished', rest.where((a) => !skipped(a)).toList()),
      ])
        if (group.isNotEmpty) ...['$name · ${group.length}', ...group],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filtered = findTags(s.animals.values, query);
    final rows = _rows(filtered.matches);
    final last = s.history.firstOrNull;
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(12),
              itemCount: rows.length + 1,
              itemBuilder: (context, i) {
                if (i > 0) {
                  final row = rows[i - 1];
                  return row is Cattle
                      ? AnimalTile(
                          session: s,
                          animal: row,
                          onTap: () => capture(row),
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
                          child: Text(
                            row as String,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Herdbook.dim,
                            ),
                          ),
                        );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Kicker(s.label)),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('Pause'),
                        ),
                      ],
                    ),
                    Text(
                      s.jobs.values.map((j) => j.definition.title).join(' · '),
                      style: pageTitle,
                    ),
                    NoteBox(
                      [
                        '${s.outstanding} of ${s.animals.length} cattle need work · Saved on this device',
                        if (last != null)
                          'Last saved · Tag ${s.animals[last.animal]!.tagNumber}',
                      ].join('\n'),
                    ),
                    const SizedBox(height: 4),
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
                      const NoteBox(
                        'Duplicate tag. Check group, colour and ID before choosing.',
                        kind: NoteKind.warning,
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final only in [false, true])
                          Flexible(
                            child: TextButton(
                              onPressed: remainingOnly == only
                                  ? null
                                  : () => setState(() => remainingOnly = only),
                              child: Text(
                                only ? 'Only outstanding' : 'All cattle',
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (rows.isEmpty)
                      Text(
                        query.trim().isNotEmpty
                            ? 'No matching cattle in this list.'
                            : 'Nothing outstanding.',
                      ),
                  ],
                );
              },
            ),
          ),
          ActionBar(
            children: [
              if (s.outstanding > 0)
                OutlinedButton(
                  onPressed: review,
                  child: const Text('Review session'),
                )
              else
                FilledButton(
                  onPressed: review,
                  child: const Text('Review and finish'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
