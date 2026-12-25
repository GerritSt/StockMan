import 'dart:async';

import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm_book.dart';
import '../../farm/jobs/brand.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/problems.dart';
import '../../farm/record.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/animal_card.dart';
import '../look/last_look.dart' show quickTapRest;
import '../look/look.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import '../words/check_words.dart';
import '../words/job_words.dart';
import '../words/problem_words.dart';
import 'ask_why.dart';
import 'dose_sheet.dart';
import 'entered.dart';
import 'job_choices.dart';
import 'job_line.dart';
import 'job_state.dart';
import 'save_entered.dart';
import 'signs.dart';
import 'take_over_bar.dart';
import 'typed_twice.dart';
import 'unsaved_sheet.dart';
import 'weight_line.dart';

/// Records the jobs of a session for one animal, over the table. It only shows them to someone who may
/// not record in this session. With [first] it opens for that job, so the number pad only stands in the way
/// when that is the weight.
Future<void> openRecord(
  BuildContext context, {
  required String sessionId,
  required String animalId,
  Job? first,
}) => showPopupWithPad(context, builder: (_) => _RecordPopup(sessionId, animalId, first));

/// Whether this person may record in this session now.
bool mayRecordIn(FarmScope scope, Session session) => scope.book.mayRecordIn(session.id);

class _RecordPopup extends StatefulWidget {
  const _RecordPopup(this.sessionId, this.animalId, this.first);

  final String sessionId, animalId;
  final Job? first;

  @override
  State<_RecordPopup> createState() => _RecordPopupState();
}

class _RecordPopupState extends State<_RecordPopup> {
  late final _entered = Entered(() => _session, widget.animalId);
  final _twice = TypedTwice();
  String? _problem;

  /// Whether the number pad is open for the weight.
  bool _pad = false;

  /// The job whose result is typed or picked again, after a tap on Change.
  Job? _changing;

  /// What was just saved. It stays on the button until a second quick tap can't do harm any more.
  String? _saved;

  /// The question why, which stands in the place of the jobs.
  _Asking? _asking;

  /// Whether a sheet or card over this popup is open.
  bool _elsewhere = false, _opened = false;

  /// Something was saved with one tap. The next tap would land on the job below it.
  bool _rests = false;

  /// Keeps the session on this phone while something is half done here.
  late final _phone = GivesUp(_book);

  @override
  void initState() {
    super.initState();
    _entered.typed.addListener(() {
      setState(() => _problem = null);
      _keepSession();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_opened) return;
    _opened = true;
    _pad = (widget.first == null || widget.first == _entered.weightJob) && _toWeigh;
    _keepSession();
  }

  @override
  void dispose() {
    _phone.done(this);
    _entered.typed.dispose();
    super.dispose();
  }

  void _keepSession() => _phone.busy(
    this,
    typing:
        _entered.typed.value.isNotEmpty ||
        !_entered.isEmpty ||
        _asking != null ||
        _saved != null ||
        _rests ||
        _elsewhere,
  );

  FarmBook get _book => FarmScope.of(context).book;
  Session get _session => _book.farm.session(widget.sessionId)!;
  Animal get _animal => _book.farm.animal(widget.animalId)!;
  bool get _mayRecord => mayRecordIn(FarmScope.of(context), _session);
  bool _toDo(Job job) => _session.toDo(widget.animalId, job);
  bool get _toWeigh => _entered.weightJob != null && _toDo(_entered.weightJob!);

  /// The job that the number pad types for, or null while the pad is away.
  Job? get _weighing {
    final job = _entered.weightJob;
    return _pad && (_saved != null || _mayRecord && (_changing == job || _toWeigh)) ? job : null;
  }

  /// Saves everything that was typed and picked in one go. What was saved before is asked about instead,
  /// one after the other.
  Future<void> _save() async {
    if (_saved != null) return;
    final all = _entered.unsaved, weight = all[_entered.weightJob];
    if (weight != null && _asksAgain(weight)) {
      _entered.typed.value = '';
      return;
    }
    bool isNew(Job job) => _session.result(widget.animalId, job) == null;
    final results = {
      for (final MapEntry(key: job, value: data) in all.entries)
        if (isNew(job)) job: data,
    };
    if (results.isEmpty) return _askChange(all.entries.first);

    setState(() => _saved = _entered.sum(results));
    try {
      await _book.recordAll(widget.sessionId, widget.animalId, results);
    } on FarmProblem catch (problem) {
      // What was entered stays, so nothing has to be weighed twice.
      if (!mounted) return;
      setState(() {
        _saved = null;
        _problem = problemWords(problem);
      });
      return;
    }
    await Future<void>.delayed(quickTapRest);
    if (!mounted) return;
    setState(() {
      _saved = null;
      results.keys.forEach(_forget);
    });
    _keepSession();
    _closeWhenDone();
    if (_entered.unsaved.entries.firstOrNull case final change?) _askChange(change);
  }

  bool _asksAgain(Data weight) => _twice.asksAgain(
    checkResult(
      _book.farm,
      session: widget.sessionId,
      animal: widget.animalId,
      job: _entered.weightJob!,
      data: weight,
    ),
    _entered.grams!,
  );

  /// This job is over for now, so its line shows what was saved.
  void _forget(Job job) {
    _entered.forget(job);
    if (_changing == job) _changing = null;
    if (job == _entered.weightJob) _pad = false;
  }

  /// Saves something like branding at once, because its button names the job and the tag.
  Future<void> _doOnce(OnceJob job) async {
    if (_rests) return;
    setState(() {
      _rests = true;
      _problem = null;
    });
    _keepSession();
    try {
      await _book.record(widget.sessionId, widget.animalId, job, switch (job) {
        Brand() => _session.mark!.toData(),
        _ => OnceJob.done,
      });
      if (_changing == job) _changing = null;
    } on FarmProblem catch (problem) {
      _problem = problemWords(problem);
    }
    if (mounted) setState(() {});
    await Future<void>.delayed(quickTapRest);
    if (!mounted) return;
    setState(() => _rests = false);
    _keepSession();
    if (_problem == null) _closeWhenDone();
  }

  Future<void> _give(Job job) async {
    await _over(() => openDose(context, sessionId: widget.sessionId, animal: _animal, job: job));
    if (mounted) _closeWhenDone();
  }

  /// The card of the animal, for something that is no job of this session. What was entered here stays.
  Future<void> _somethingElse() async {
    await _over(() => openAnimal(context, widget.animalId));
    if (mounted && !_book.farm.has(widget.animalId)) Navigator.of(context).pop();
  }

  Future<void> _over(Future<void> Function() open) async {
    _elsewhere = true;
    _keepSession();
    await open();
    if (!mounted) return;
    setState(() => _elsewhere = false);
    _keepSession();
  }

  void _skip(Job job) => _ask(
    job,
    WhyQuestion.skip(job, tagWords(_animal)),
    (reason) => _book.skip(widget.sessionId, widget.animalId, [job], reason: reason.words),
  );

  void _askChange(MapEntry<Job, Data> change) {
    final MapEntry(key: job, value: to) = change;
    final from = _session.result(widget.animalId, job)!.data;
    _ask(
      job,
      WhyQuestion.change(job, tagWords(_animal), from: from, to: to),
      (reason) => _book.correct(widget.sessionId, widget.animalId, job, to, reason: reason.words),
    );
  }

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
    final asked = _asking!;
    await asked.save(reason);
    if (!mounted) return;
    setState(() => asked.saved = true);
    await Future<void>.delayed(quickTapRest);
    if (!mounted) return;
    _show(null);
    // What was entered for another job stays.
    _forget(asked.job);
    // A weight that was removed is to do again.
    if (asked.job == _entered.weightJob) setState(() => _pad = _toWeigh);
    _closeWhenDone();
  }

  void _change(Job job) => setState(() {
    _twice.forget();
    _changing = job;
    _pad = !job.isPicked;
    if (job.isPicked) _entered.pick(job, _session.result(widget.animalId, job)?.data ?? const {});
  });

  void _pick(Job job, Data data) {
    setState(() {
      _entered.pick(job, data);
      _problem = null;
      // It would cover the choices. What was typed stays.
      if (_twice.words == null) _pad = false;
    });
    _keepSession();
  }

  void _closeWhenDone() {
    if (_session.jobs.any(_toDo) || !_entered.isEmpty) return;
    if (ModalRoute.of(context)!.isCurrent) Navigator.of(context).pop();
  }

  /// What was entered never disappears by itself.
  Future<void> _close() async {
    final typed = _entered.words.isEmpty
        ? '${_entered.typed.value} ${_entered.weightJob!.unit}'
        : _entered.words;
    final save = await askUnsaved(
      context,
      tag: tagWords(_animal),
      typed: capital(typed),
      canSave: _entered.unsaved.isNotEmpty && !_entered.misses,
    );
    if (!mounted || save == null) return;
    save ? await _save() : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final asking = _asking, resting = _saved != null || _rests || (asking?.saved ?? false);
    final weighing = _weighing;
    return PopScope(
      canPop: _entered.isEmpty && !resting,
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
              : NumberPad.number(typed: _entered.typed, button: _saveButton()),
          bottom: weighing != null || asking != null || !_hasSave
              ? null
              : Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 10), child: _saveButton()),
          child: asking != null
              ? AskWhy(asking.question, onSave: _answer, onBack: () => _show(null))
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // With the number pad it stands beside the weight.
                    if (_problem case final problem? when weighing == null)
                      Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 8), child: WarningLine(problem)),
                    for (final job in _session.jobsOf(widget.animalId))
                      job == weighing ? _typing(job) : (_isOpen(job) ? _choices(job) : _state(job)),
                    for (final job in _session.jobs)
                      if (_doneBefore(job) case final words?)
                        JobLine(
                          jobResult(job.id),
                          child: Text(words, style: Look.plain.copyWith(color: Look.quiet)),
                        ),
                    if (_mayRecord) _somethingElseButton(),
                    const SizedBox(height: 4),
                  ],
                ),
        ),
      ),
    );
  }

  /// Whether the choices of this job are shown.
  bool _isOpen(Job job) => _mayRecord && job.isPicked && (_changing == job || _toDo(job));

  /// Without the number pad the button to save stands at the bottom, as long as there can be something.
  bool get _hasSave =>
      _mayRecord && (_saved != null || _entered.unsaved.isNotEmpty || _session.jobs.any(_isOpen));

  Widget _state(Job job) => JobState(
    _session,
    _animal,
    job,
    typed: job == _entered.weightJob ? _entered.typed.value : '',
    again: job is OnceJob && _changing == job,
    onDo: _mayRecord ? () => _do(job) : null,
    onSkip: () => _changing == job ? setState(() => _changing = null) : _skip(job),
    onChange: () => job.confirmed || job is OnceJob ? _takeBack(job) : _change(job),
  );

  /// Says why something like branding is not asked for this animal.
  String? _doneBefore(Job job) => _session.isFor(widget.animalId, job)
      ? null
      : doneBefore(job, _book.farm.results(widget.animalId, job).lastOrNull?.data);

  void _do(Job job) {
    if (job.confirmed) return unawaited(_give(job));
    if (job is! OnceJob) return _change(job);
    // One that was skipped shows its button again first.
    final skipped = _session.skip(widget.animalId, job) != null;
    skipped && _changing != job ? setState(() => _changing = job) : unawaited(_doOnce(job));
  }

  Widget _choices(Job job) {
    final changing = _changing == job;
    return JobLine(
      jobResult(job.id),
      action: changing ? tr('Keep') : tr('Skip'),
      onAction: () => changing ? setState(() => _forget(job)) : _skip(job),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JobChoices(job, _entered.picked(job), onPicked: (data) => _pick(job, data)),
            if (changing && _session.result(widget.animalId, job) != null)
              Align(
                alignment: Alignment.centerLeft,
                child: WordButton(
                  tr('Remove {job}', {'job': jobInside(job.id)}),
                  onPressed: () => _takeBack(job),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _somethingElseButton() => DecoratedBox(
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: Look.line)),
    ),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: WordButton(
          tr('Something else for {tag}', {'tag': tagWords(_animal)}),
          sign: Icons.add,
          onPressed: _somethingElse,
        ),
      ),
    ),
  );

  Widget _saveButton() =>
      SaveEntered(_entered, tag: tagWords(_animal), typing: _weighing != null, saved: _saved, onSave: _save);

  Widget _typing(Job job) {
    final typed = _entered.typed.value;
    final before = _saved == null ? _session.result(widget.animalId, job) : null;
    final skipped = _session.skip(widget.animalId, job) != null;
    return WeightLine(
      jobResult(job.id),
      typed: typed,
      unit: job.unit,
      warning: _problem ?? (typed.isEmpty ? _twice.words : null),
      below: before == null
          ? sinceLast(_book, _session, widget.animalId, job, _entered.grams)
          : tr('Was {result}', {'result': resultWords(job, before.data)}),
      action: before != null ? tr('Remove') : (skipped ? null : tr('Skip')),
      onAction: () => before != null ? _takeBack(job) : _skip(job),
    );
  }

  String _progress() {
    final jobs = _session.jobsOf(widget.animalId), all = jobs.length;
    final left = jobs.where(_toDo).length;
    if (left == 0) return tr('All done');
    if (left < all) return tr('{left} of {all} jobs done', {'left': all - left, 'all': all});
    return left == 1 ? tr('1 job to do') : tr('{left} jobs to do', {'left': left});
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
