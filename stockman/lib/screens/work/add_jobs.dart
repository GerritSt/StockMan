import 'package:flutter/material.dart';

import '../../farm/jobs/all_jobs.dart';
import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/medicine.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/job_words.dart';
import 'jobs_to_pick.dart';
import 'mark_field.dart';
import 'pick_bottle.dart';

/// Adds jobs to a session that is already busy. What is in it stays, because its results do.
Future<void> openAddJobs(BuildContext context, String sessionId) =>
    showSheet(context, title: tr('Add jobs'), builder: (_) => _AddJobs(sessionId));

class _AddJobs extends StatefulWidget {
  const _AddJobs(this.sessionId);

  final String sessionId;

  @override
  State<_AddJobs> createState() => _AddJobsState();
}

class _AddJobsState extends State<_AddJobs> {
  final _new = <Job>{};
  final _bottles = <Job, Bottle>{};
  late Mark? _mark = FarmScope.of(context).farm.lastMark;

  /// In the order in which they are done at the crush.
  List<Job> get _chosen => allJobs.where(_new.contains).toList();

  bool get _needsMark => _new.any((job) => job.needsMark);

  Future<void> _pick(Job job) async {
    final bottle = await pickBottle(context, job);
    if (bottle != null && mounted) setState(() => _bottles[job] = bottle);
  }

  Future<void> _save() async {
    final sheet = Navigator.of(context);
    await FarmScope.of(context).book.addJobs(
      widget.sessionId,
      _chosen,
      bottles: {
        for (final job in _chosen)
          if (job.needsBottle) job.id: _bottles[job]!,
      },
      mark: _needsMark ? _mark : null,
    );
    if (mounted) sheet.pop();
  }

  @override
  Widget build(BuildContext context) {
    final now = FarmScope.of(context).farm.session(widget.sessionId)!.jobs.toSet();
    final bottle = _chosen.where((job) => job.needsBottle && _bottles[job] == null).firstOrNull;
    final missing = _new.isEmpty
        ? tr('Choose the jobs')
        : _needsMark && _mark == null
        ? tr('Type the mark of the farm')
        : (bottle == null ? null : tr('Choose the {job} bottle', {'job': jobInside(bottle.id)}));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JobTicks(
          picked: {...now, ..._new},
          fixed: now,
          onTap: (job) => setState(() => _new.contains(job) ? _new.remove(job) : _new.add(job)),
        ),
        if (_needsMark) ...[
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 6),
            child: Text(tr('Mark of the farm'), style: Look.heading),
          ),
          MarkField(_mark, onChanged: (mark) => setState(() => _mark = mark)),
        ],
        for (final job in _chosen)
          if (job.needsBottle) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Text(
                capital(tr('{job} bottle', {'job': small(jobResult(job.id))})),
                style: Look.heading,
              ),
            ),
            BottleButton(_bottles[job], onTap: () => _pick(job)),
          ],
        const SizedBox(height: 14),
        SaveButton(
          missing ??
              (_new.length == 1
                  ? tr('Add {job}', {'job': jobTitle(_new.single.id).toLowerCase()})
                  : tr('Add {n} jobs', {'n': _new.length})),
          onSave: missing == null ? _save : null,
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}
