import 'package:flutter/material.dart';

import '../../farm/jobs/dehorn.dart';
import '../../farm/jobs/job.dart';
import '../../farm/jobs/once.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/job_words.dart';

/// Why something was skipped, changed or taken back.
class Reason {
  const Reason({this.picked, this.note = ''});

  static const needsReview = 'Needs review', absent = 'Animal absent';

  /// One of the reasons in the list.
  final String? picked;
  final String note;

  /// Both together, as it is saved. Empty when nothing is said yet.
  String get words => [?picked, if (note.trim().isNotEmpty) note.trim()].join(', ');
}

/// A question that must be answered before something is skipped, changed or taken back.
class WhyQuestion {
  const WhyQuestion._(this.title, this.reasons, this.button, {this.line = ''});

  WhyQuestion.skip(Job job, String tag)
    : this._(
        tr(job is OnceJob ? 'Why skip {name} for {tag}?' : 'Why skip the {name} for {tag}?', {
          'name': _name(job),
          'tag': tag,
        }),
        [if (job is Dehorn) 'No horns', if (job is OnceJob) 'Later' else Reason.needsReview, Reason.absent],
        tr('Skip {name} for {tag}', {'name': _name(job), 'tag': tag}),
      );

  WhyQuestion.change(Job job, String tag, {required Data from, required Data to})
    : this._(
        tr('Why change the {name} of {tag}?', {'name': _name(job), 'tag': tag}),
        ['Entered wrong', 'Checked again', 'Wrong animal'],
        tr('Change {tag} to {result}', {'tag': tag, 'result': resultInside(job, to)}),
        line: tr('{result} to {result2}', {
          'result': resultWords(job, from),
          'result2': resultWords(job, to),
        }),
      );

  /// A job that needed its own confirming, such as a dose, was not done after all. Another value is
  /// taken away.
  factory WhyQuestion.takeBack(Job job, String tag) => job is OnceJob
      ? WhyQuestion._(
          tr('Why is {tag} not {job} after all?', {'tag': tag, 'job': onceWords(job, null)}),
          ['Tapped by mistake', 'Wrong animal'],
          tr('Mark {tag} as not {job}', {'tag': tag, 'job': onceWords(job, null)}),
        )
      : job.confirmed
      ? WhyQuestion._(
          tr('Why was the {name} for {tag} not given?', {'name': _name(job), 'tag': tag}),
          ['Tapped by mistake', 'Wrong animal', Reason.needsReview],
          tr('Mark {tag} as not given', {'tag': tag}),
        )
      : WhyQuestion._(
          tr('Why remove the {name} of {tag}?', {'name': _name(job), 'tag': tag}),
          ['Wrong animal', Reason.needsReview],
          tr('Remove {name} of {tag}', {'name': _name(job), 'tag': tag}),
        );

  final String title, button;

  /// The old and the new value.
  final String line;
  final List<String> reasons;

  static String _name(Job job) => jobInside(job.id);
}

/// Shows the question. Nothing is saved without a reason.
class AskWhy extends StatefulWidget {
  const AskWhy(this.question, {super.key, required this.onSave, required this.onBack});

  final WhyQuestion question;
  final Future<void> Function(Reason reason) onSave;
  final VoidCallback onBack;

  @override
  State<AskWhy> createState() => _AskWhyState();
}

class _AskWhyState extends State<AskWhy> {
  var _reason = const Reason();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.question.title, style: Look.heading.copyWith(fontSize: 18)),
        if (widget.question.line.isNotEmpty) Text(widget.question.line, style: Look.strong),
        ReasonPicker(widget.question.reasons, _reason, onChanged: (now) => setState(() => _reason = now)),
        SaveButton(
          widget.question.button,
          onSave: _reason.words.isEmpty ? null : () => widget.onSave(_reason),
        ),
        TextButton(onPressed: widget.onBack, child: Text(tr('Back'))),
      ],
    ),
  );
}

/// Reasons to tap, and a place to write another one or a note.
class ReasonPicker extends StatelessWidget {
  const ReasonPicker(this.reasons, this.reason, {super.key, required this.onChanged});

  final List<String> reasons;
  final Reason reason;
  final ValueChanged<Reason> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Wrap(spacing: 8, runSpacing: 8, children: [for (final one in reasons) _button(context, one)]),
        TextField(
          maxLength: 120,
          scrollPadding: roomForButton,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: tr('Other reason or note'), counterText: ''),
          onChanged: (note) => onChanged(Reason(picked: reason.picked, note: note)),
        ),
      ],
    ),
  );

  void _pick(BuildContext context, String? one) {
    onChanged(Reason(picked: one, note: reason.note));
    // The button that is on now stands last. On a small phone it can be out of sight.
    final scroll = Scrollable.maybeOf(context)?.position;
    if (one == null || scroll == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted || scroll.maxScrollExtent == 0) return;
      scroll.animateTo(
        scroll.maxScrollExtent,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  Widget _button(BuildContext context, String one) {
    final picked = one == reason.picked;
    return Semantics(
      selected: picked,
      child: OutlinedButton(
        // A second tap takes it away again.
        onPressed: () => _pick(context, picked ? null : one),
        style: OutlinedButton.styleFrom(
          foregroundColor: picked ? Colors.white : Look.text,
          backgroundColor: picked ? Look.main : Look.background,
          padding: const EdgeInsets.symmetric(horizontal: 13),
        ),
        child: Text(said(one)),
      ),
    );
  }
}
