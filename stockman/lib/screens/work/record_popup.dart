import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm_book.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/problems.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../words/check_words.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import 'ask_why.dart';
import 'dose_sheet.dart';
import 'job_state.dart';
import 'signs.dart';
import 'take_over_bar.dart';
import 'typed_twice.dart';
import 'unsaved_sheet.dart';
import 'weight_line.dart';

/// Records the jobs of a session for one animal, over the table. It only shows them to someone who may
/// not record in this session.
Future<void> openRecord(BuildContext context, {required String sessionId, required String animalId}) =>
    showPopupWithPad(context, builder: (_) => _RecordPopup(sessionId, animalId));

/// Whether this person may record in this session now.
bool mayRecordIn(FarmScope scope, Session session) => scope.book.mayRecordIn(session.id);

class _RecordPopup extends StatefulWidget {
  const _RecordPopup(this.sessionId, this.animalId);

  final String sessionId, animalId;

  @override
  State<_RecordPopup> createState() => _RecordPopupState();
}

class _RecordPopupState extends State<_RecordPopup> {
  final _typed = ValueNotifier('');
  final _twice = TypedTwice();
  String? _problem;

  /// The job whose weight is typed again, after a tap on Change.
  Job? _changing;

  /// The job whose weight is being saved. It keeps its place until the rest after it is over.
  Job? _saving;

  /// The question why, which stands in the place of the jobs.
  _Asking? _asking;

  /// Whether the sheet for a dose is open.
  bool _giving = false, _opened = false;

  /// Keeps the session on this phone while something is half done here.
  late final _phone = GivesUp(_book);

  @override
  void initState() {
    super.initState();
    _typed.addListener(() {
      setState(() => _problem = null);
      _keepSession();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    _keepSession();
  }

  @override
  void dispose() {
    _phone.done(this);
    _typed.dispose();
    super.dispose();
  }

  void _keepSession() =>
      _phone.busy(this, typing: _typed.value.isNotEmpty || _asking != null || _saving != null || _giving);

  FarmBook get _book => FarmScope.of(context).book;
  Session get _session => _book.farm.session(widget.sessionId)!;
  Animal get _animal => _book.farm.animal(widget.animalId)!;
  bool get _mayRecord => mayRecordIn(FarmScope.of(context), _session);

  /// The job that the number pad types for, or null when there is nothing to weigh.
  Job? get _weighing {
    if (_saving != null || !_mayRecord) return _saving;
    bool toWeigh(Job job) => job.partFor(Asks.weight) != null && _session.toDo(_animal.id, job);
    return _changing ?? _session.jobs.where(toWeigh).firstOrNull;
  }

  /// Something was typed that is not saved yet.
  bool get _unsaved => _typed.value.isNotEmpty && Weigh.gramsFrom(_typed.value) != _savedGrams(_weighing!);

  int? _savedGrams(Job job) => _session.result(_animal.id, job)?.data[job.partFor(Asks.weight)] as int?;

  Future<void> _save(Job job, int grams) async {
    if (_saving != null) return;
    final data = {job.partFor(Asks.weight)!: grams};
    final checks = checkResult(
      _book.farm,
      session: widget.sessionId,
      animal: widget.animalId,
      job: job,
      data: data,
    );
    if (_twice.asksAgain(checks, grams)) {
      _typed.value = '';
      return;
    }
    if (_session.result(widget.animalId, job) case final before?) return _askChange(job, before.data, data);
    setState(() => _saving = job);
    try {
      await _book.record(widget.sessionId, widget.animalId, job, data);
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
    _saving = _changing = null;
    _typed.value = '';
    _closeWhenDone();
  }

  Future<void> _give(Job job) async {
    _giving = true;
    _keepSession();
    await openDose(context, sessionId: widget.sessionId, animal: _animal, job: job);
    if (!mounted) return;
    _giving = false;
    _keepSession();
    _closeWhenDone();
  }

  void _skip(Job job) => _ask(
    job,
    WhyQuestion.skip(job, tagWords(_animal)),
    (reason) => _book.skip(widget.sessionId, widget.animalId, [job], reason: reason.words),
  );

  void _askChange(Job job, Data from, Data to) => _ask(
    job,
    WhyQuestion.change(job, tagWords(_animal), from: from, to: to),
    (reason) => _book.correct(widget.sessionId, widget.animalId, job, to, reason: reason.words),
  );

  void _takeBack(Job job) => _ask(job, WhyQuestion.takeBack(job, tagWords(_animal)), (reason) async {
    if (reason.picked != Reason.needsReview) {
      return _book.takeBack(widget.sessionId, widget.animalId, job, reason: reason.words);
    }
    // Someone will look at it later, so it does not come back as work to do now.
    await _book.saveTogether((draft) async {
      await draft.takeBack(widget.sessionId, widget.animalId, job, reason: reason.words);
      await draft.skip(widget.sessionId, widget.animalId, [job], reason: reason.words);
    });
  });

  void _ask(Job job, WhyQuestion question, Future<void> Function(Reason reason) save) =>
      _show(_Asking(job, question, save));

  void _show(_Asking? asking) {
    setState(() => _asking = asking);
    _keepSession();
  }

  Future<void> _answer(Reason reason) async {
    final asked = _asking!, typedFor = _weighing;
    await asked.save(reason);
    if (!mounted) return;
    setState(() => asked.saved = true);
    await Future<void>.delayed(quickTapRest);
    if (!mounted) return;
    _show(null);
    // A weight that was typed before another job was skipped stays.
    if (asked.job == typedFor) {
      _changing = null;
      _typed.value = '';
    }
    _closeWhenDone();
  }

  void _change(Job job) {
    _twice.forget();
    setState(() => _changing = job);
  }

  void _closeWhenDone() {
    if (_session.jobs.any((job) => _session.toDo(widget.animalId, job))) return;
    if (_typed.value.isEmpty && ModalRoute.of(context)!.isCurrent) Navigator.of(context).pop();
  }

  /// A typed weight never disappears by itself.
  Future<void> _close() async {
    final job = _weighing!, grams = Weigh.gramsFrom(_typed.value);
    final save = await askUnsaved(
      context,
      tag: tagWords(_animal),
      typed: '${_typed.value} ${job.unit}',
      canSave: grams != null,
    );
    if (!mounted || save == null) return;
    save ? await _save(job, grams!) : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final weighing = _weighing, asking = _asking, resting = _saving != null || (asking?.saved ?? false);
    return PopScope(
      canPop: !_unsaved && !resting,
      onPopInvokedWithResult: (closed, _) {
        if (!closed && !resting) _close();
      },
      child: AbsorbPointer(
        absorbing: resting,
        child: Popup(
          top: AnimalTop(
            tag: _animal.tag,
            colour: _animal.colour,
            title: kindOf(_animal),
            lines: [
              for (final check in checkTag(_book.farm, _animal.tag)) WarningLine(checkWords(check)),
              if (othersWords(_book, _session) case final words?) WarningLine(words),
              Text(_progress(), style: Look.small),
            ],
          ),
          pad: weighing == null || asking != null
              ? null
              : NumberPad.number(typed: _typed, button: _saveButton(weighing)),
          child: asking != null
              ? AskWhy(asking.question, onSave: _answer, onBack: () => _show(null))
              : Column(
                  children: [
                    for (final job in _session.jobs)
                      job == weighing
                          ? _typing(job)
                          : JobState(
                              _session,
                              _animal,
                              job,
                              onDo: _mayRecord ? () => job.confirmed ? _give(job) : _change(job) : null,
                              onSkip: () => _skip(job),
                              onChange: () => job.confirmed ? _takeBack(job) : _change(job),
                            ),
                    const SizedBox(height: 4),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _saveButton(Job job) {
    final grams = Weigh.gramsFrom(_typed.value), tag = tagWords(_animal);
    final before = _savedGrams(job);
    final weight = grams == null ? '' : resultWords(job, {job.partFor(Asks.weight)!: grams});
    return FilledButton(
      onPressed: grams == null || grams == before || _saving != null ? null : () => _save(job, grams),
      child: Text(
        grams == null
            ? '${before == null ? 'Save' : 'Change'} ${jobResult(job.id).toLowerCase()}'
            : _saving != null
            ? '$weight saved for $tag'
            : grams == before
            ? '$weight is already saved'
            : before != null
            ? 'Change to $weight for $tag'
            : 'Save $weight for $tag',
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _typing(Job job) {
    final typed = _typed.value, before = _saving == null ? _session.result(_animal.id, job) : null;
    final skipped = _session.skip(_animal.id, job) != null;
    return WeightLine(
      jobResult(job.id),
      typed: typed,
      unit: job.unit,
      warning: _problem ?? (typed.isEmpty ? _twice.words : null),
      below: before == null
          ? sinceLast(_book, _session, _animal.id, job, Weigh.gramsFrom(typed))
          : 'Was ${resultWords(job, before.data)}',
      action: before != null ? 'Remove' : (skipped ? null : 'Skip'),
      onAction: () => before != null ? _takeBack(job) : _skip(job),
    );
  }

  String _progress() {
    final all = _session.jobs.length;
    final left = _session.jobs.where((job) => _session.toDo(_animal.id, job)).length;
    if (left == 0) return 'All done';
    if (left < all) return '${all - left} of $all jobs done';
    return left == 1 ? '1 job to do' : '$left jobs to do';
  }
}

/// A question that is open, and what its answer saves.
class _Asking {
  _Asking(this.job, this.question, this.save);

  final Job job;
  final WhyQuestion question;
  final Future<void> Function(Reason reason) save;

  /// Nothing can be tapped any more. The question only stays until the rest is over.
  bool saved = false;
}
