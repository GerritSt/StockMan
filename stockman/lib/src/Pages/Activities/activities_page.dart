import 'package:flutter/material.dart';

import '../../features/activities/activity_book.dart';
import '../../features/activities/cattle_register.dart';
import '../../features/activities/journal.dart';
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
    this.openBook,
  });

  final String userId;
  final Camps camps;
  final bool active, sample, offlinePractice;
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
    return Theme(
      data: ThemeData(
        colorSchemeSeed: const Color(0xff164c3a),
        useMaterial3: true,
      ),
      child: _Workspace(key: ValueKey(widget.userId), page: widget),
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
        builder: (_) => SessionView(book: book, session: session),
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
    appBar: AppBar(
      title: Text(
        widget.page.offlinePractice
            ? 'Offline practice'
            : widget.page.sample
            ? 'Activities · Sample'
            : 'Activities',
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: const Color(0xff164c3a),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Work at the kraal',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.page.sample
                      ? 'Practice herd only. Changes stay on this device.'
                      : 'Saved on this device only. Export a copy before switching phones. No cloud sync.',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffddf3ad),
                    foregroundColor: const Color(0xff123928),
                    minimumSize: const Size(0, 50),
                  ),
                  onPressed: () => start(),
                  icon: const Icon(Icons.add),
                  label: const Text('Start a session'),
                ),
              ],
            ),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.manage_search),
            title: const Text('Cattle register'),
            subtitle: const Text('Find a tag and review past activities'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    CattleRegister(book: book, camps: widget.page.camps),
              ),
            ),
          ),
        ),
        for (final closed in [false, true])
          if (book.sessions.any((s) => s.closed == closed)) ...[
            _heading(closed ? 'Finished' : 'In progress'),
            for (final s in book.sessions.where((s) => s.closed == closed))
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      title: Text(s.label),
                      subtitle: Text(
                        '${s.started.toLocal().toString().substring(0, 16)}\n'
                        '${s.jobs.values.map((j) => j.definition.title).join(' · ')}\n'
                        '${s.animals.length} cattle · ${s.outstanding} left · ${s.skipped} skips',
                      ),
                      isThreeLine: true,
                      onTap: () => showSession(s),
                    ),
                    Wrap(
                      alignment: WrapAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => start(s),
                          child: const Text('Reuse activities'),
                        ),
                        FilledButton.tonal(
                          onPressed: () => showSession(s),
                          child: Text(s.closed ? 'View results' : 'Resume'),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        _heading('Activity templates'),
        for (final t in book.templates)
          Card(
            child: ListTile(
              leading: Icon(switch (t.kind) {
                InputKind.weight => Icons.scale_outlined,
                InputKind.vaccination => Icons.vaccines_outlined,
                InputKind.choice => Icons.checklist,
                InputKind.confirmation => Icons.task_alt,
                InputKind.note => Icons.notes,
              }),
              title: Text(t.title),
              subtitle: Text('${t.kind.name} · v${t.version}'),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => edit(t),
            ),
          ),
        OutlinedButton.icon(
          onPressed: () => edit(),
          icon: const Icon(Icons.add),
          label: const Text('Add activity'),
        ),
        const Text(
          'Edits apply to future sessions. Custom checks only record information.',
        ),
      ],
    ),
  );

  Widget _heading(String title) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}
