import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../Pages/main_page.dart';
import '../config/app_theme.dart';
import '../herd/herd_repository.dart';
import '../providers/stock_data.dart';
import 'demo_data.dart';

class DemoApp extends StatefulWidget {
  const DemoApp({super.key, this.store});
  final DemoStore? store;

  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  DemoData? session;
  late Future<DemoStore> loading = load();
  Future<DemoStore> load() async =>
      widget.store ??
      await DemoStore.open(await getApplicationSupportDirectory());

  @override
  Widget build(BuildContext context) {
    final data = session;
    if (data == null) {
      return MaterialApp(
        title: 'StockMan Demo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: FutureBuilder<DemoStore>(
          future: loading,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => setState(() {
                      loading = load();
                    }),
                    child: const Text('Could not open demo data. Retry'),
                  ),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return _Chooser(
              store: snapshot.requireData,
              select: (user) => setState(() {
                session = DemoData(snapshot.requireData, user);
              }),
            );
          },
        ),
      );
    }
    // A fresh Navigator also drops open forms and activity routes on switch.
    return StockScope(
      key: ValueKey(data.user),
      data: data,
      switchUser: () => setState(() {
        session = null;
      }),
      child: MaterialApp(
        title: 'StockMan Demo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: MainPage(
          farmerUID: data.user.id,
          repository: HerdRepository(
            farmsFor: data.getFarms,
            cattleFor: (scope) =>
                data.getCattle(farmId: scope.farmId, campId: scope.campId),
          ),
          openBook: data.openBook,
          identity: '${data.user.name} · ${data.user.role}',
          changes: _Changes(data),
          statistics: _Stats(data),
        ),
      ),
    );
  }
}

class _Chooser extends StatefulWidget {
  const _Chooser({required this.store, required this.select});
  final DemoStore store;
  final ValueChanged<DemoUser> select;
  @override
  State<_Chooser> createState() => _ChooserState();
}

class _ChooserState extends State<_Chooser> {
  bool busy = false;
  Future<void> reset() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'Restore both sample farms and all three profiles. This clears all demo edits, attachments and saved activities for everyone on this phone. Export any results you need first.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset demo'),
          ),
        ],
      ),
    );
    if (!mounted || yes != true) return;
    setState(() => busy = true);
    var message = 'Demo restored';
    try {
      await widget.store.reset();
    } catch (_) {
      message = 'Reset incomplete. Please retry.';
    }
    if (!mounted) return;
    setState(() => busy = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(22),
            children: [
              const Row(
                children: [
                  Icon(Icons.agriculture_outlined, color: darkGreen, size: 34),
                  SizedBox(width: 10),
                  Text(
                    'StockMan Demo',
                    style: TextStyle(
                      fontSize: 20,
                      color: darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              const Text(
                'Who’s working today?',
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: darkGreen,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Try a role without signing in. Everyone shares the same sample farms. Each person’s activities stay separate on this phone.',
              ),
              const SizedBox(height: 22),
              for (final u in DemoUser.values)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: darkGreen,
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: busy ? null : () => widget.select(u),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: baige,
                              foregroundColor: darkGreen,
                              child: Text(u.name[0]),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${u.name} · ${u.role}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    u.access,
                                    style: const TextStyle(color: baige),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, color: baige),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              TextButton.icon(
                onPressed: busy ? null : reset,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset demo data'),
                style: TextButton.styleFrom(foregroundColor: darkGreen),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Changes extends StatelessWidget {
  const _Changes(this.data);
  final DemoData data;
  @override
  Widget build(BuildContext context) {
    final changes = data.changes;
    return Scaffold(
      appBar: AppBar(title: const Text('Change log')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Demo farm and herd changes on this phone. Activity results are in Activities.',
          ),
          const SizedBox(height: 16),
          if (changes.isEmpty)
            const Text('No changes yet. Try editing an animal.'),
          for (final row in changes)
            Card(
              child: ListTile(
                title: Text(row['label']),
                subtitle: Text(
                  "${row['actor']} · ${row['time'].toString().substring(0, 16).replaceFirst('T', ' ')}",
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats(this.data);
  final DemoData data;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Herd statistics')),
    body: FutureBuilder(
      future: data.getFarms(data.user.id),
      builder: (context, snap) {
        if (snap.hasError) {
          return const Center(child: Text('Could not load statistics.'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final farms = snap.requireData;
        final total = farms
            .expand((f) => f.cattle)
            .where((a) => a.status == 'alive')
            .length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '$total live cattle',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const Text('Demo register · all farms'),
            for (final farm in farms) ...[
              const SizedBox(height: 24),
              Text(farm.name, style: Theme.of(context).textTheme.titleLarge),
              for (final camp in farm.camps)
                Card(
                  child: ListTile(
                    title: Text(camp.name),
                    trailing: Text(
                      '${farm.cattle.where((a) => a.campId == camp.id && a.status == "alive").length} live',
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    ),
  );
}
