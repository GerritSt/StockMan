import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/people.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/look.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../words/check_words.dart';
import '../words/day_words.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import 'dose_sheet.dart';
import 'signs.dart';

/// Records the jobs of a session for one animal, over the table. It only shows them to someone who may
/// not record in this session.
Future<void> openRecord(BuildContext context, {required String sessionId, required String animalId}) =>
    showPopupWithPad(context, builder: (_) => _RecordPopup(sessionId, animalId));

/// Whether this person may record in this session now.
bool mayRecordIn(FarmScope scope, Session session) =>
    scope.can(Act.recordWork) && session.open && session.recorder == scope.book.me.person;

class _RecordPopup extends StatefulWidget {
  const _RecordPopup(this.sessionId, this.animalId);

  final String sessionId, animalId;

  @override
  State<_RecordPopup> createState() => _RecordPopupState();
}

class _RecordPopupState extends State<_RecordPopup> {
  final _typed = ValueNotifier('');

  /// The weights that were typed and looked unusual, in grams. The same one twice is saved.
  final _unusual = <int>[];
  Check? _check;
  String? _problem;

  /// The job that is being saved, until the rest after it is over.
  Job? _saving;

  @override
  void initState() {
    super.initState();
    _typed.addListener(() => setState(() => _problem = null));
  }

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  Session _session() => FarmScope.of(context).farm.session(widget.sessionId)!;

  Future<void> _save(Job job, int grams) async {
    if (_saving != null) return;
    final scope = FarmScope.of(context);
    final data = {job.partFor(Asks.weight)!: grams};
    final again = checkResult(
      scope.farm,
      session: widget.sessionId,
      animal: widget.animalId,
      job: job,
      data: data,
    ).where((check) => check.typeAgain).firstOrNull;
    if (again != null && _unusual.lastOrNull != grams) {
      _unusual.add(grams);
      _check = again;
      _typed.value = '';
      return;
    }
    setState(() => _saving = job);
    try {
      await scope.book.record(widget.sessionId, widget.animalId, job, data);
    } on FarmProblem catch (problem) {
      // What was typed stays, so nothing has to be weighed twice.
      if (!mounted) return;
      setState(() {
        _saving = null;
        _problem = problemWords(problem);
      });
      return;
    }
    await Future<void>.delayed(quickTapRest);
    if (!mounted) return;
    _saving = null;
    _typed.value = '';
    _closeWhenDone();
  }

  Future<void> _give(Job job, Animal animal) async {
    await openDose(context, sessionId: widget.sessionId, animal: animal, job: job);
    if (mounted) _closeWhenDone();
  }

  void _closeWhenDone() {
    final session = _session();
    if (session.jobs.any((job) => session.toDo(widget.animalId, job))) return;
    if (ModalRoute.of(context)!.isCurrent) Navigator.of(context).pop();
  }

  /// A typed weight never disappears by itself.
  Future<void> _askUnsaved(Job job, int? grams, Animal animal) async {
    final save = await showSheet<bool>(
      context,
      title: 'Not saved for ${tagWords(animal)}',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text('${_typed.value} ${job.unit}', style: Look.plain),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: grams == null ? null : () => Navigator.of(sheet).pop(true),
            child: Text('Save for ${tagWords(animal)}'),
          ),
          TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Keep recording')),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(false),
            style: TextButton.styleFrom(foregroundColor: Look.warning),
            child: const Text('Close without saving'),
          ),
        ],
      ),
    );
    if (!mounted || save == null) return;
    save ? await _save(job, grams!) : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final session = _session(), animal = farm.animal(widget.animalId)!;
    final mayRecord = mayRecordIn(scope, session);
    final weighing =
        _saving ??
        session.jobs
            .where((job) => mayRecord && job.partFor(Asks.weight) != null && session.toDo(animal.id, job))
            .firstOrNull;
    final grams = Weigh.gramsFrom(_typed.value);
    return PopScope(
      canPop: _typed.value.isEmpty && _saving == null,
      onPopInvokedWithResult: (closed, _) {
        if (!closed && _saving == null) _askUnsaved(weighing!, grams, animal);
      },
      child: Popup(
        top: AnimalTop(
          tag: animal.tag,
          colour: animal.colour,
          title: kindWords(animal),
          lines: [
            for (final check in checkTag(farm, animal.tag)) WarningLine(checkWords(check)),
            Text(_progress(session, animal), style: Look.small),
          ],
        ),
        pad: weighing == null
            ? null
            : NumberPad.number(typed: _typed, button: _saveButton(session, weighing, grams, animal)),
        child: Column(
          children: [
            for (final job in session.jobs)
              _JobLine(
                jobResult(job.id),
                lit: job == weighing,
                child: job == weighing
                    ? _typing(farm, session, job, grams)
                    : _notTyping(farm, session, job, animal, mayRecord: mayRecord),
              ),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _saveButton(Session session, Job job, int? grams, Animal animal) {
    final weight = grams == null ? '' : resultWords(job, {job.partFor(Asks.weight)!: grams});
    return FilledButton(
      onPressed: grams == null || _saving != null ? null : () => _save(job, grams),
      child: Text(
        grams == null
            ? 'Save ${jobResult(job.id).toLowerCase()}'
            : session.result(animal.id, job) != null
            ? '$weight saved for ${tagWords(animal)}'
            : 'Save $weight for ${tagWords(animal)}',
        textAlign: TextAlign.center,
      ),
    );
  }

  /// The weight in large numbers, with one line below it.
  Widget _typing(Farm farm, Session session, Job job, int? grams) {
    final typed = _typed.value;
    final large = Look.heading.copyWith(fontSize: 30, height: 1.1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: typed.isEmpty ? '0.0' : typed,
            style: typed.isEmpty ? large.copyWith(color: const Color(0xFF8A927F)) : large,
            children: [
              TextSpan(
                text: ' ${job.unit}',
                style: Look.plain.copyWith(color: Look.quiet),
              ),
            ],
          ),
        ),
        if (_problem != null)
          WarningLine(_problem!)
        else if (typed.isEmpty && _check != null)
          WarningLine(_unusualWords(job))
        else
          Text(_sinceLast(farm, session, job, grams), style: Look.small.copyWith(fontSize: 14)),
      ],
    );
  }

  /// Why the weight must be typed again.
  String _unusualWords(Job job) {
    if (_unusual.length == 1) return checkWords(_check!);
    final [first, last] = _unusual.sublist(_unusual.length - 2);
    return 'First ${numberWords(first / 1000)}, then ${numberWords(last / 1000)} ${job.unit}. '
        'Read the scale once more.';
  }

  Widget _notTyping(Farm farm, Session session, Job job, Animal animal, {required bool mayRecord}) {
    final result = session.result(animal.id, job), skip = session.skip(animal.id, job);
    if (result != null) {
      final words = resultWords(job, result.data);
      return Outcome(
        sign: const DoneSign(),
        title: words.isEmpty ? 'Given' : words,
        line: job.partFor(Asks.weight) == null
            ? ''
            : _sinceLast(farm, session, job, result.data[job.partFor(Asks.weight)] as int),
      );
    }
    if (skip != null) return Outcome(sign: const SkippedSign(), title: 'Skipped', line: skip.reason ?? '');
    if (!mayRecord || job.partFor(Asks.bottle) == null) {
      return Text('Not done', style: Look.plain.copyWith(color: Look.quiet));
    }
    return OutlinedButton(
      onPressed: _saving != null ? null : () => _give(job, animal),
      style: OutlinedButton.styleFrom(
        foregroundColor: Look.text,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
      ),
      child: Row(
        children: [
          const TickBox(false),
          const SizedBox(width: 10),
          Expanded(child: Text('Give to ${tagWords(animal)}')),
        ],
      ),
    );
  }

  /// The last weight from before this session, or what was gained since.
  String _sinceLast(Farm farm, Session session, Job job, int? grams) {
    final part = job.partFor(Asks.weight)!;
    final last = farm
        .results(widget.animalId, job)
        .where((one) => one.latest.session != session.id && !one.latest.on.isAfter(session.day))
        .lastOrNull;
    if (last == null) return 'First ${jobResult(job.id).toLowerCase()}';
    final today = FarmScope.of(context).book.today, on = last.latest.on;
    final words = dayWords(on, today: today);
    final near = on.daysUntil(today) < 2, day = near ? words.toLowerCase() : words;
    if (grams == null) return '${resultWords(job, last.data)} ${near ? '' : 'on '}$day';
    final gain = grams - (last.data[part] as int);
    return '${gain < 0 ? '−' : '+'}${numberWords(gain.abs() / 1000)} ${job.unit} since $day';
  }

  static String _progress(Session session, Animal animal) {
    final all = session.jobs.length;
    final left = session.jobs.where((job) => session.toDo(animal.id, job)).length;
    if (left == 0) return 'All done';
    if (left < all) return '${all - left} of $all jobs done';
    return left == 1 ? '1 job to do' : '$left jobs to do';
  }
}

/// One job of the animal: its name on the left, and what is done or to do beside it.
class _JobLine extends StatelessWidget {
  const _JobLine(this.name, {required this.child, required this.lit});

  final String name;
  final Widget child;

  /// The line that the number pad types in.
  final bool lit;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: lit ? 66 : 56),
    padding: const EdgeInsets.fromLTRB(12, 4, 10, 4),
    decoration: BoxDecoration(
      color: lit ? Look.picked : null,
      border: const Border(top: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(context).scale(76),
          child: Text(name, style: Look.heading.copyWith(fontSize: 15.5)),
        ),
        const SizedBox(width: 6),
        Expanded(child: child),
      ],
    ),
  );
}

extension on Job {
  /// The name under which it saves what is asked, such as a weight. Null when the job does not ask that.
  String? partFor(Asks asks) => parts.where((part) => part.asks == asks).firstOrNull?.name;
}
