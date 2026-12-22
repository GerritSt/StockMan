import 'package:flutter/material.dart';

import '../../herd/tag_lookup.dart';
import '../../models/cattle_profile.dart';
import 'activity_book.dart';
import 'animal_history.dart';
import 'look.dart';
import 'setup.dart' show animalDetail;

String _time(DateTime value) => value.toLocal().toString().substring(0, 16);

class CattleRegister extends StatefulWidget {
  const CattleRegister({super.key, required this.book, required this.camps});
  final ActivityBook book;
  final Camps camps;

  @override
  State<CattleRegister> createState() => _CattleRegisterState();
}

class _CattleRegisterState extends State<CattleRegister> {
  late Future<List<CampOption>> camps = Future.sync(widget.camps);

  void open(CampOption camp, {DateTime? saved}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _CampList(book: widget.book, camp: camp, saved: saved),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final saved = widget.book.sessions.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Cattle register')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Choose a camp', style: Theme.of(context).textTheme.titleLarge),
          FutureBuilder<List<CampOption>>(
            future: camps,
            builder: (_, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError || snapshot.requireData.isEmpty) {
                return _Retry(
                  snapshot.hasError
                      ? 'Could not load camps.'
                      : 'No camps available.',
                  () => setState(() {
                    camps = Future.sync(widget.camps);
                  }),
                );
              }
              return Column(
                children: [
                  for (final camp in snapshot.requireData)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.location_on_outlined),
                        title: Text(camp.label),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => open(camp),
                      ),
                    ),
                ],
              );
            },
          ),
          const Divider(height: 32),
          Text(
            'Saved session lists',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Text(
            'Available offline. Each list includes only cattle selected for that session.',
          ),
          if (saved.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Start a session to save its list here.'),
            ),
          for (final s in saved)
            ListTile(
              leading: const Icon(Icons.history),
              title: Text(s.label),
              subtitle: Text(
                '${_time(s.started)} · ${s.animals.length} cattle\n'
                '${s.jobs.values.map((j) => j.definition.title).join(' · ')}',
              ),
              onTap: () => open((
                farmId: s.farmId,
                campId: s.campId,
                label: s.label,
                load: () async => s.animals.values.toList(),
              ), saved: s.started),
            ),
        ],
      ),
    );
  }
}

class _Retry extends StatelessWidget {
  const _Retry(this.message, this.retry);
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(message),
      TextButton(onPressed: retry, child: const Text('Retry')),
    ],
  );
}

class _CampList extends StatefulWidget {
  const _CampList({required this.book, required this.camp, this.saved});
  final ActivityBook book;
  final CampOption camp;
  final DateTime? saved;

  @override
  State<_CampList> createState() => _CampListState();
}

class _CampListState extends State<_CampList> {
  late Future<List<Cattle>> request = load();
  String query = '';

  Future<List<Cattle>> load() async {
    final camp = widget.camp;
    final animals = await camp.load();
    final seen = <String>{};
    for (final animal in animals) {
      if (camp.farmId.trim().isEmpty ||
          camp.campId.trim().isEmpty ||
          animal.farmId != camp.farmId ||
          animal.campId != camp.campId ||
          animal.id.trim().isEmpty ||
          !seen.add(animal.id)) {
        throw const FormatException('Ambiguous roster.');
      }
    }
    return animals;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.camp.label)),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: FutureBuilder<List<Cattle>>(
          future: request,
          builder: (_, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: _Retry(
                  'Could not verify the camp list.',
                  () => setState(() {
                    request = load();
                  }),
                ),
              );
            }
            final all = snapshot.requireData;
            final found = findTags(all, query);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.saved != null)
                  Text('Session list · ${_time(widget.saved!)}'),
                const SizedBox(height: 8),
                TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Search by tag',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => query = value),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    found.exactCount > 1
                        ? 'Same tag on several animals. Check the ID.'
                        : all.isEmpty
                        ? 'No cattle on this list.'
                        : found.matches.isEmpty
                        ? 'No matching tag on this list.'
                        : '${found.matches.length} of ${all.length} cattle',
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: found.matches.length,
                    itemBuilder: (_, i) {
                      final animal = found.matches[i];
                      return Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          leading: TagBadge(animal),
                          title: Text(
                            animalTitle(animal).isEmpty
                                ? animalDetail(animal)
                                : animalTitle(animal),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: animalTitle(animal).isEmpty
                              ? null
                              : Text(animalDetail(animal)),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => showAnimalHistory(
                            context,
                            widget.book,
                            animal,
                            widget.camp.label,
                          ),
                        ),
                      );
                    },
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

void showAnimalHistory(
  BuildContext context,
  ActivityBook book,
  Cattle animal,
  String listLabel,
) {
  final history = AnimalHistory(book, animal.farmId!, animal.id);
  final last = history.latestWeight;
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) {
        final text = Theme.of(context).textTheme;
        return Scaffold(
          appBar: AppBar(title: Text('Tag ${animal.tagNumber}')),
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.results.length + 1,
            itemBuilder: (_, index) {
              if (index > 0) return _ResultCard(history.results[index - 1]);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TagBadge(animal),
                  const SizedBox(height: 10),
                  Text('Selected list · $listLabel'),
                  if (animal.tagColour != null ||
                      animal.groupName != null ||
                      animal.sex != null)
                    Text(
                      [
                        animal.tagColour,
                        animal.groupName,
                        animal.sex,
                      ].nonNulls.join(' · '),
                    ),
                  SelectableText(
                    'Animal ID · ${animal.id}',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: Herdbook.done,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text('Last weight on this phone'),
                          Text(
                            last?.current.label ?? 'No weight recorded',
                            style: text.headlineSmall,
                          ),
                          if (last != null)
                            Text(
                              '${_time(last.original.at)} · ${last.session.label}',
                            ),
                          if (history.outstanding > 0)
                            Text(
                              'Unfinished activities · ${history.outstanding}',
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Activity history', style: text.titleLarge),
                  const Text(
                    'This phone only · All saved sessions on this farm',
                  ),
                  if (history.results.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: Text('No activity results for this animal yet.'),
                    ),
                ],
              );
            },
          ),
        );
      },
    ),
  );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(this.row);
  final AnimalResult row;

  @override
  Widget build(BuildContext context) {
    final answer = row.current;
    final tag = row.session.animals[answer.animal]!.tagNumber;
    final title = row.job.definition.title;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$title · ${answer.label}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (row.job.definition.kind == InputKind.vaccination &&
                !answer.skipped)
              Text('${row.job.product} · Batch ${row.job.batch}'),
            Text('${_time(row.original.at)} · ${row.session.label} · Tag $tag'),
            if (row.revisions.length > 1)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Correction history'),
                children: [
                  for (final revision in row.revisions)
                    ListTile(
                      title: Text(revision.label),
                      subtitle: Text(
                        '${_time(revision.at)} · ${revision.previous == null ? "Original" : revision.reason}',
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
