import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/save_button.dart';
import '../look/word_button.dart';
import '../together/camp_of.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import '../words/job_words.dart';
import 'jobs_to_pick.dart';
import 'mark_field.dart';
import 'others_at_work.dart';
import 'pick_bottle.dart';
import 'session_page.dart';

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

  /// The mark for branding. It starts with the one that was used last.
  late Mark? _mark = FarmScope.of(context).farm.lastMark;

  /// In the order in which they are done at the crush.
  List<Job> get _chosen => allJobs.where(_jobs.contains).toList();

  void _tick<T>(Set<T> all, T one) => setState(() => all.contains(one) ? all.remove(one) : all.add(one));

  Iterable<Animal> get _cattle => FarmScope.of(
    context,
  ).farm.cattle.where((animal) => !animal.isMissing && _groups.contains(animal.group));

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
      mark: _chosen.any((job) => job.needsMark) ? _mark : null,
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
    if (_groups.isEmpty) return tr('Choose the cattle');
    if (_jobs.isEmpty) return tr('Choose the jobs');
    for (final job in _chosen) {
      if (job.needsBottle && _bottles[job] == null) {
        return tr('Choose the {job} bottle', {'job': jobInside(job.id)});
      }
      if (job.needsMark && _mark == null) return tr('Type the mark of the farm');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final missing = _missing();
    return Scaffold(
      appBar: FarmHeader(tr('New session'), line: false),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 18),
        children: [
          ..._whichCattle(farm),
          _Heading(tr('Jobs')),
          JobTicks(picked: _jobs, onTap: (job) => _tick(_jobs, job)),
          if (_chosen.any((job) => job.needsMark)) ...[
            _Heading(tr('Mark of the farm')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
              child: MarkField(_mark, onChanged: (mark) => setState(() => _mark = mark)),
            ),
          ],
          for (final job in _chosen)
            if (job.needsBottle) ...[
              _Heading(capital(tr('{job} bottle', {'job': small(jobResult(job.id))}))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide),
                child: BottleButton(_bottles[job], onTap: () => _pick(job)),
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
              missing ?? tr('Start with {cattle}', {'cattle': cattleWords(_cattle.length)}),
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
        tr('Which cattle'),
        button: all.isEmpty
            ? null
            : WordButton(
                everything ? tr('None') : tr('All cattle'),
                onPressed: () => setState(() => everything ? _groups.clear() : _groups.addAll(all)),
              ),
      ),
      if (all.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Look.side),
          child: Text(tr('No cattle yet'), style: Look.plain.copyWith(color: Look.quiet)),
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
                tr('No group yet'),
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
