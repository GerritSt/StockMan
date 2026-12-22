import 'package:flutter/material.dart';

import '../../features/activities/activity_book.dart';
import '../../features/activities/cattle_register.dart';
import '../../features/activities/journal.dart';
import '../../features/activities/look.dart';
import '../../features/activities/session_review.dart';
import '../../features/activities/session_view.dart';
import '../../features/activities/setup.dart';

class ActivitiesPage extends StatefulWidget {
  const ActivitiesPage({
    super.key,
    required this.userId,
    required this.camps,
    this.active = true,
    this.sample = false,
    this.offlinePractice = false,
    this.header = true,
    this.openBook,
  });

  final String userId;
  final Camps camps;
  final bool active, sample, offlinePractice;

  /// False where the app around this page already shows the StockMan header.
  final bool header;
  final Future<ActivityBook> Function()? openBook;

  @override
  State<ActivitiesPage> createState() => _ActivitiesPageState();
}

class _ActivitiesPageState extends State<ActivitiesPage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Tie all session routes, including an open capture form, to the account.
    final workspace = _Workspace(key: ValueKey(widget.userId), page: widget);
    return Theme(
      data: herdbookTheme(),
      child: widget.header
          ? Scaffold(
              appBar: StockHeader(note: widget.sample ? 'Sample data' : ''),
              body: workspace,
            )
          : workspace,
    );
  }
}

class _Workspace extends StatefulWidget {
  const _Workspace({super.key, required this.page});
  final ActivitiesPage page;

  @override
  State<_Workspace> createState() => _WorkspaceState();
}

class _WorkspaceState extends State<_Workspace> {
  final nav = GlobalKey<NavigatorState>();
  late Future<ActivityBook> book = open();

  Future<ActivityBook> open() async {
    final p = widget.page;
    final result = p.openBook == null
        ? await ActivityBook.open(
            p.userId,
            await PhoneJournal.forUser(p.userId),
          )
        : await p.openBook!();
    if (result.owner != p.userId) throw StateError('Wrong account.');
    return result;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ActivityBook>(
    future: book,
    builder: (context, snap) {
      if (snap.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Could not read saved activities.'),
              TextButton(
                onPressed: () => setState(() {
                  book = open();
                }),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
      if (!snap.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      return NavigatorPopHandler<Object?>(
        enabled: widget.page.active,
        onPopWithResult: (result) => nav.currentState?.maybePop(result),
        child: Navigator(
          key: nav,
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => _Home(book: snap.requireData, page: widget.page),
          ),
        ),
      );
    },
  );
}

class _Home extends StatefulWidget {
  const _Home({required this.book, required this.page});
  final ActivityBook book;
  final ActivitiesPage page;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  ActivityBook get book => widget.book;

  Future<void> showSession(FieldSession session) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => session.closed
            ? SessionReview(book: book, session: session)
            : SessionView(book: book, session: session),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> start([FieldSession? reuse]) async {
    final session = await Navigator.of(context).push(
      MaterialPageRoute<FieldSession>(
        builder: (_) =>
            SessionSetup(book: book, camps: widget.page.camps, reuse: reuse),
      ),
    );
    if (mounted && session != null) await showSession(session);
  }

  Future<void> edit([Activity? template]) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TemplateEditor(book: book, template: template),
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Text(
          widget.page.offlinePractice ? 'Offline practice' : 'Activities',
          style: pageTitle,
        ),
        const SizedBox(height: 4),
        Text(
          widget.page.sample
              ? 'Practice herd only. Changes stay on this device.'
              : 'Saved on this device only. Export a copy before switching phones. No cloud sync.',
          style: const TextStyle(color: Herdbook.dim, height: 1.4),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () => start(),
          child: const Text('Start new session'),
        ),
        for (final closed in [false, true])
          if (book.sessions.any((s) => s.closed == closed)) ...[
            _heading(closed ? 'Finished sessions' : 'Open sessions'),
            for (final s in book.sessions.where((s) => s.closed == closed))
              _session(s),
          ],
        _heading('Cattle and activities'),
        _tile(
          Icons.manage_search,
          'Cattle register',
          'Find a tag and review past activities',
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) =>
                  CattleRegister(book: book, camps: widget.page.camps),
            ),
          ),
        ),
        for (final t in book.templates)
          _tile(
            switch (t.kind) {
              InputKind.weight => Icons.scale_outlined,
              InputKind.vaccination => Icons.vaccines_outlined,
              InputKind.choice => Icons.checklist,
              InputKind.confirmation => Icons.task_alt,
              InputKind.note => Icons.notes,
            },
            t.title,
            'Activity · version ${t.version}',
            () => edit(t),
          ),
        OutlinedButton(
          onPressed: () => edit(),
          child: const Text('Add activity'),
        ),
        const SizedBox(height: 8),
        const Text(
          'Edits apply to future sessions. Custom checks only record information.',
          style: TextStyle(color: Herdbook.dim, height: 1.4),
        ),
      ],
    ),
  );

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 2, 8),
    child: Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );

  Widget _tile(IconData icon, String title, String note, VoidCallback open) =>
      Card(
        child: ListTile(
          leading: Icon(icon, color: Herdbook.leaf),
          title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(note, style: const TextStyle(color: Herdbook.dim)),
          trailing: const Icon(Icons.chevron_right),
          onTap: open,
        ),
      );

  Widget _session(FieldSession s) {
    final jobs = s.animals.length * s.jobs.length;
    final done = s.jobs.keys.fold(0, (n, j) => n + s.totals(j).done);
    final open = jobs - done - s.skipped;
    return Card(
      child: InkWell(
        onTap: () => showSession(s),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Kicker(s.label),
              const SizedBox(height: 4),
              Text(
                s.jobs.values.map((j) => j.definition.title).join(' · '),
                style: const TextStyle(
                  fontSize: 19,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${s.animals.length} cattle · Started ${s.started.toLocal().toString().substring(0, 16)}',
                style: const TextStyle(fontSize: 13, color: Herdbook.dim),
              ),
              ProgressLine(done: done, skipped: s.skipped, all: jobs),
              Text(
                [
                  '$done done',
                  if (s.skipped > 0) '${s.skipped} skipped',
                  if (open > 0) '$open outstanding',
                ].join(' · '),
                style: const TextStyle(fontSize: 14),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => showSession(s),
                    child: Text(s.closed ? 'View results' : 'Resume session'),
                  ),
                  TextButton(
                    onPressed: () => start(s),
                    child: const Text('Reuse activities'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
