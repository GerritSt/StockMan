import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../together/camp_of.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import 'others_at_work.dart';
import 'pick_bottle.dart';
import 'session_page.dart';
import 'signs.dart';

/// Picks the cattle, the jobs and the bottle of a new session, and opens it. The group with [groupId]
/// and the [jobs] are ticked at the start.
Future<void> openNewSession(BuildContext context, {String? groupId, List<Job> jobs = const []}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => _NewSession(groupId, jobs)));

class _NewSession extends StatefulWidget {
  const _NewSession(this.groupId, this.jobs);

  final String? groupId;
  final List<Job> jobs;

  @override
  State<_NewSession> createState() => _NewSessionState();
}

class _NewSessionState extends State<_NewSession> {
  /// The IDs of the groups. Null stands for the cattle without a group.
  late final _groups = <String?>{?widget.groupId};
  late final _jobs = {...widget.jobs};

  /// The bottle for each job that needs one. Each was compared with the real one.
  final _bottles = <Job, Bottle>{};

  /// In the order in which they are done at the crush.
  List<Job> get _chosen => allJobs.where(_jobs.contains).toList();

  void _tick<T>(Set<T> all, T one) => setState(() => all.contains(one) ? all.remove(one) : all.add(one));

  Iterable<Animal> get _cattle =>
      FarmScope.of(context).farm.cattle.where((animal) => _groups.contains(animal.group));

  Future<void> _start() async {
    if (!await mayStart(context, [for (final animal in _cattle) animal.id], _chosen)) return;
    if (!mounted) return;
    final id = await FarmScope.of(context).book.startSession(
      groups: _groups.nonNulls.toList(),
      withoutGroup: _groups.contains(null),
      jobs: _chosen,
      bottles: {
        for (final job in _chosen)
          if (job.needsBottle) job.id: _bottles[job]!,
      },
    );
    if (!mounted) return;
    Navigator.of(context).pop();
    await openSession(context, id);
  }

  Future<void> _pick(Job job) async {
    final bottle = await pickBottle(context, job);
    if (bottle != null && mounted) setState(() => _bottles[job] = bottle);
  }

  /// What is still missing, as the words on the button. Null when the session can start.
  String? _missing() {
    if (_groups.isEmpty) return 'Choose the cattle';
    if (_jobs.isEmpty) return 'Choose the jobs';
    for (final job in _chosen) {
      if (job.needsBottle && _bottles[job] == null) {
        return 'Choose the ${jobResult(job.id).toLowerCase()} bottle';
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final missing = _missing();
    return Scaffold(
      appBar: const FarmHeader('New session', line: false),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 18),
        children: [
          ..._whichCattle(farm),
          const _Heading('Jobs'),
          _JobTicks(picked: _jobs, onTap: (job) => _tick(_jobs, job)),
          for (final job in _chosen)
            if (job.needsBottle) ...[
              _Heading('${jobResult(job.id)} bottle'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
                child: _BottleButton(_bottles[job], onTap: () => _pick(job)),
              ),
            ],
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const DoubleLine(),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(Look.boxSide, 9, Look.boxSide, 9),
            child: SaveButton(
              missing ?? 'Start with ${cattleWords(_cattle.length)}',
              onSave: missing == null ? _start : null,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _whichCattle(Farm farm) {
    final alone = farm.withoutGroup.length;
    final all = {
      for (final group in farm.groups)
        if (group.cattle.isNotEmpty) group.id,
      if (alone > 0) null,
    };
    final everything = all.every(_groups.contains);
    return [
      _Heading(
        'Which cattle',
        button: all.isEmpty
            ? null
            : TextButton(
                onPressed: () => setState(() => everything ? _groups.clear() : _groups.addAll(all)),
                child: Text(everything ? 'None' : 'All cattle'),
              ),
      ),
      if (all.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Look.side),
          child: Text('No cattle yet', style: Look.plain.copyWith(color: Look.quiet)),
        ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
        child: BoxGrid(
          inRow: 2,
          children: [
            for (final group in farm.groups)
              if (group.cattle.isNotEmpty)
                BoxButton(
                  groupTitle(group.name),
                  ticked: _groups.contains(group.id),
                  lines: [
                    Text(cattleWords(group.cattle.length), style: Look.small),
                    CampOf(group),
                  ],
                  onTap: () => _tick(_groups, group.id),
                ),
            if (alone > 0)
              BoxButton(
                'No group yet',
                ticked: _groups.contains(null),
                lines: [Text(cattleWords(alone), style: Look.small)],
                onTap: () => _tick(_groups, null),
              ),
          ],
        ),
      ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.words, {this.button});

  final String words;
  final Widget? button;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 48),
    padding: const EdgeInsets.fromLTRB(Look.side, 0, 6, 0),
    child: Row(
      children: [
        Expanded(child: Text(words, style: Look.heading)),
        ?button,
      ],
    ),
  );
}

/// All jobs, two beside each other, each with a tick.
class _JobTicks extends StatelessWidget {
  const _JobTicks({required this.picked, required this.onTap});

  final Set<Job> picked;
  final ValueChanged<Job> onTap;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(border: Border(top: _line)),
    child: BoxGrid(
      inRow: 2,
      gap: 0,
      children: [
        for (final (index, job) in allJobs.indexed)
          Semantics(
            checked: picked.contains(job),
            child: InkWell(
              onTap: () => onTap(job),
              child: Container(
                constraints: const BoxConstraints(minHeight: 50),
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
                decoration: BoxDecoration(
                  border: Border(bottom: _line, right: index.isEven ? _line : BorderSide.none),
                ),
                child: Row(
                  children: [
                    TickBox(picked.contains(job)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(jobTitle(job.id), style: Look.strong),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );

  static const _line = BorderSide(color: Look.line);
}

/// Opens the bottles, and shows the one that was compared.
class _BottleButton extends StatelessWidget {
  const _BottleButton(this.bottle, {required this.onTap});

  final Bottle? bottle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      foregroundColor: Look.text,
      minimumSize: const Size(48, 64),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(switch (bottle) {
                null => 'Choose the bottle',
                final bottle => '${bottle.name}, batch ${bottle.batch}',
              }),
              if (bottle != null)
                Text(monthWords(bottle!.expires), style: Look.small.copyWith(fontWeight: FontWeight.w400)),
              if (bottle != null && bottle!.expired(FarmScope.of(context).book.today))
                const WarningLine('Expired'),
            ],
          ),
        ),
        bottle == null ? const Icon(Icons.chevron_right) : const DoneSign(),
      ],
    ),
  );
}

extension on Job {
  bool get needsBottle => parts.any((part) => part.asks == Asks.bottle);
}
