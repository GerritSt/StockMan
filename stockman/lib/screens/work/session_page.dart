import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/job.dart';
import '../../farm/session_report.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/add_cattle.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/question_words.dart';
import '../words/session_words.dart';
import 'finish_session.dart';
import 'record_popup.dart';
import 'session_bottom.dart';
import 'session_files.dart';
import 'session_menu.dart';
import 'session_order.dart';
import 'session_search.dart';
import 'session_table.dart';
import 'take_over_bar.dart';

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
  var _order = const SessionOrder();

  /// The animal that was open last, so that the farmer finds the place again.
  String? _last;

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Future<void> _open(String animal, [Job? job]) async {
    // Two quick taps open one popup.
    if (!ModalRoute.of(context)!.isCurrent) return;
    setState(() => _last = animal);
    await openRecord(context, sessionId: widget.sessionId, animalId: animal, first: job);
  }

  /// Keeps the session on this phone for a while, because something of it is open.
  Future<T> _busy<T>(Future<T> Function() work) async {
    final phone = GivesUp(FarmScope.of(context).book), what = Object();
    phone.busy(what, typing: false);
    try {
      return await work();
    } finally {
      phone.done(what);
    }
  }

  void _closeSearch() {
    _typed.clear();
    setState(() => _finding = false);
  }

  /// An animal of another group that stands in the crush today. It stays in its own group.
  Future<void> _add(Animal animal) async {
    final added = await _busy(() => askToAdd(context, widget.sessionId, animal));
    if (added != true || !mounted) return;
    _closeSearch();
    await _open(animal.id);
  }

  /// A tag that nobody knows yet. It joins the herd and this session.
  Future<void> _addNew(String tag) async {
    final id = await _busy(() => openUnknownTag(context, tag: tag, sessionId: widget.sessionId));
    if (id == null || !mounted) return;
    _closeSearch();
    await _open(id);
  }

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
          builder: (context, _) => FoundInSession(
            session,
            _typed.text.trim(),
            onTap: _open,
            onAdd: mayRecord ? _add : null,
            onAddNew: mayRecord ? _addNew : null,
          ),
        ),
      );
    }
    final toDo = const SessionOrder().of(session, onlyToDo: true);
    final toDoHere = session.animals.where((animal) => _order.isToDo(session, animal)).length;
    return Scaffold(
      appBar: FarmHeader(
        sessionName(farm, session),
        line: false,
        actions: [
          IconButton(
            tooltip: tr('Find a tag number'),
            icon: const Icon(Icons.search),
            onPressed: () => setState(() => _finding = true),
          ),
          if (session.open)
            IconButton(
              tooltip: tr('More'),
              icon: const Icon(Icons.more_vert),
              onPressed: () => _busy(() => openSessionMenu(context, session)),
            ),
        ],
      ),
      body: Column(
        children: [
          TakeOverBar(session.id),
          _WhereAndWhich(
            camps: _camps(farm, session),
            all: session.animals.length,
            toDo: toDoHere,
            onlyToDo: _onlyToDo,
            onPicked: (only) => setState(() => _onlyToDo = only),
          ),
          const DoubleLine(),
          Expanded(
            child: SessionTable(
              session,
              animals: _order.of(session, onlyToDo: _onlyToDo),
              order: _order,
              onOrder: (order) => setState(() => _order = order),
              last: _last,
              mayRecord: mayRecord,
              onTap: _open,
              onAdd: mayRecord ? () => setState(() => _finding = true) : null,
            ),
          ),
          if (mayRecord && _last != null && !toDo.contains(_last))
            LastDone(
              session,
              animal: _last!,
              tag: tagWords(farm.animal(_last!)!),
              onChange: () => _open(_last!),
            ),
        ],
      ),
      bottomNavigationBar: session.open
          ? SessionProgress(
              done: session.animals.length - toDo.length,
              all: session.animals.length,
              onFinish: mayRecord
                  ? () => _busy(
                      () => openFinish(
                        context,
                        session.id,
                        onAnimal: _open,
                        onMore: () => setState(() {
                          _onlyToDo = true;
                          _order = const SessionOrder();
                        }),
                      ),
                    )
                  : null,
            )
          : SafeArea(
              minimum: const EdgeInsets.all(8),
              child: SessionFiles(SessionReport.of(farm, session.id)),
            ),
    );
  }

  String _camps(Farm farm, Session session) => {
    for (final id in session.groups)
      if (farm.group(id) case final group?) campNow(farm, group),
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
              _choice(tr('All {all}', {'all': all}), picked: !onlyToDo, onTap: () => onPicked(false)),
              _choice(tr('To do {toDo}', {'toDo': toDo}), picked: onlyToDo, onTap: () => onPicked(true)),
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
