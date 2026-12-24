import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/session_report.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/popup.dart';
import 'dose_sheet.dart';
import 'finish_session.dart';
import 'record_popup.dart';
import 'session_files.dart';
import 'session_search.dart';
import 'session_table.dart';
import 'take_over_bar.dart';
import 'work_page.dart';

/// The page of a session: its cattle in a table, and a tap on one opens the popup to record in.
Future<void> openSession(BuildContext context, String sessionId) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _SessionPage(sessionId)));

class _SessionPage extends StatefulWidget {
  const _SessionPage(this.sessionId);

  final String sessionId;

  @override
  State<_SessionPage> createState() => _SessionPageState();
}

class _SessionPageState extends State<_SessionPage> {
  final _typed = TextEditingController();
  bool _finding = false, _onlyToDo = false;

  /// The animal that was open last, so that the farmer finds the place again.
  String? _last;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _open(String animal) async {
    // Two quick taps open one popup.
    if (!ModalRoute.of(context)!.isCurrent) return;
    setState(() => _last = animal);
    await openRecord(context, sessionId: widget.sessionId, animalId: animal);
  }

  void _closeSearch() {
    _typed.clear();
    setState(() => _finding = false);
  }

  /// An animal of another group that stands in the crush today. It stays in its own group.
  Future<void> _add(Animal animal) async {
    final added = await askToAdd(context, widget.sessionId, animal);
    if (added != true || !mounted) return;
    _closeSearch();
    await _open(animal.id);
  }

  Future<void> _more(SessionReport report) => showSheet(
    context,
    title: 'Export without finishing',
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SessionFiles(report),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Close')),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final session = farm.session(widget.sessionId)!;
    final mayRecord = mayRecordIn(scope, session);
    if (_finding) {
      return Scaffold(
        appBar: FindHeader(typed: _typed, onClose: _closeSearch),
        body: ListenableBuilder(
          listenable: _typed,
          builder: (context, _) =>
              FoundInSession(session, _typed.text.trim(), onTap: _open, onAdd: mayRecord ? _add : null),
        ),
      );
    }
    final toDo = [
      for (final animal in session.animals)
        if (session.jobs.any((job) => session.toDo(animal, job))) animal,
    ];
    return Scaffold(
      appBar: FarmHeader(
        sessionName(farm, session),
        line: false,
        actions: [
          IconButton(
            tooltip: 'Find a tag number',
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _finding = true),
          ),
          if (session.open)
            IconButton(
              tooltip: 'More',
              icon: const Icon(Icons.more_vert),
              onPressed: () => _more(SessionReport.of(farm, session.id)),
            ),
        ],
      ),
      body: Column(
        children: [
          TakeOverBar(session.id),
          _WhereAndWhich(
            camps: _camps(farm, session),
            all: session.animals.length,
            toDo: toDo.length,
            onlyToDo: _onlyToDo,
            onPicked: (only) => setState(() => _onlyToDo = only),
          ),
          const DoubleLine(),
          SessionColumnNames(session),
          Expanded(
            child: SessionTable(
              session,
              animals: _onlyToDo ? toDo : session.animals,
              last: _last,
              mayRecord: mayRecord,
              onTap: _open,
              onAdd: mayRecord ? () => setState(() => _finding = true) : null,
            ),
          ),
          if (mayRecord && _last != null && !toDo.contains(_last))
            _LastDone(tagWords(farm.animal(_last!)!), jobs: session.jobs.length),
        ],
      ),
      bottomNavigationBar: session.open
          ? _Progress(
              done: session.animals.length - toDo.length,
              all: session.animals.length,
              onFinish: mayRecord ? () => openFinish(context, session.id) : null,
            )
          : SafeArea(
              minimum: const EdgeInsets.all(8),
              child: SessionFiles(SessionReport.of(farm, session.id)),
            ),
    );
  }

  String _camps(Farm farm, Session session) => {
    for (final id in session.groups) farm.campName(farm.group(id)?.camp),
  }.where((name) => name.isNotEmpty).join(', ');
}

/// The camps on the left, and on the right whether all cattle show or only those with work left.
class _WhereAndWhich extends StatelessWidget {
  const _WhereAndWhich({
    required this.camps,
    required this.all,
    required this.toDo,
    required this.onlyToDo,
    required this.onPicked,
  });

  final String camps;
  final int all, toDo;
  final bool onlyToDo;
  final ValueChanged<bool> onPicked;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Look.side, 0, Look.side, 10),
    child: Row(
      children: [
        Expanded(child: CampName(camps)),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(color: Look.tint, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              _choice('All $all', picked: !onlyToDo, onTap: () => onPicked(false)),
              _choice('To do $toDo', picked: onlyToDo, onTap: () => onPicked(true)),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _choice(String words, {required bool picked, required VoidCallback onTap}) => Semantics(
    selected: picked,
    child: Material(
      color: picked ? Look.background : Colors.transparent,
      elevation: picked ? 1 : 0,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(words, style: picked ? Look.strong : Look.plain.copyWith(color: Look.quiet)),
        ),
      ),
    ),
  );
}

/// Says that the animal that was open last is ready, while the farmer looks for the next one.
class _LastDone extends StatelessWidget {
  const _LastDone(this.tag, {required this.jobs});

  final String tag;
  final int jobs;

  @override
  Widget build(BuildContext context) => Container(
    color: Look.main,
    constraints: const BoxConstraints(minHeight: 48),
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 8),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: tag,
            style: Look.heading.copyWith(color: Colors.white),
          ),
          TextSpan(
            text: switch (jobs) {
              1 => ' done',
              2 => ' both jobs done',
              _ => ' all $jobs jobs done',
            },
          ),
        ],
      ),
      style: Look.plain.copyWith(color: Colors.white),
    ),
  );
}

/// How far the session is, and the button to finish it for the one who records.
class _Progress extends StatelessWidget {
  const _Progress({required this.done, required this.all, required this.onFinish});

  final int done, all;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DoubleLine(),
        Container(
          constraints: const BoxConstraints(minHeight: 62),
          padding: const EdgeInsets.only(left: Look.side, right: 8),
          child: Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '$done', style: Look.heading),
                      TextSpan(text: ' of $all done'),
                    ],
                  ),
                  style: Look.plain,
                ),
              ),
              if (onFinish != null) TextButton(onPressed: onFinish, child: const Text('Finish session')),
            ],
          ),
        ),
      ],
    ),
  );
}
