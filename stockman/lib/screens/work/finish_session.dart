import 'package:flutter/material.dart';

import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import 'ask_why.dart';
import 'finished_page.dart';
import 'session_summary.dart';

/// Says what is left, skips it with one reason and finishes the session.
///
/// A tap on a tag closes the sheet and gives its animal to [onAnimal]. With many cattle left, [onMore]
/// shows them all.
Future<void> openFinish(
  BuildContext context,
  String sessionId, {
  required ValueChanged<String> onAnimal,
  required VoidCallback onMore,
}) => showSheet(
  context,
  title: tr('Check and finish'),
  builder: (sheet) => _Finish(
    sessionId,
    onAnimal: (animal) {
      Navigator.of(sheet).pop();
      onAnimal(animal);
    },
    onMore: () {
      Navigator.of(sheet).pop();
      onMore();
    },
  ),
);

class _Finish extends StatefulWidget {
  const _Finish(this.sessionId, {required this.onAnimal, required this.onMore});

  final String sessionId;
  final ValueChanged<String> onAnimal;
  final VoidCallback onMore;

  @override
  State<_Finish> createState() => _FinishState();
}

class _FinishState extends State<_Finish> {
  var _reason = const Reason();

  Future<void> _finish() async {
    final book = FarmScope.of(context).book, pages = Navigator.of(context);
    await book.finishSession(widget.sessionId, reason: _reason.words);
    // First the sheet, then the page of the session: going back must not lead to recording again.
    pages.pop();
    showFinished(pages, widget.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final session = FarmScope.of(context).farm.session(widget.sessionId)!;
    final left = session.jobs.fold(0, (sum, job) => sum + session.left(job));
    final needsReason = left > 0 && _reason.words.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SessionSummary(session, onAnimal: widget.onAnimal, onMore: widget.onMore),
        const SizedBox(height: 14),
        if (left > 0) ...[
          Text(
            left == 1 ? tr('Skip the job not done') : tr('Skip the {left} jobs not done', {'left': left}),
            style: Look.heading,
          ),
          ReasonPicker(
            const [Reason.absent, Reason.needsReview],
            _reason,
            onChanged: (reason) => setState(() => _reason = reason),
          ),
        ],
        Text(tr('You cannot change results after finishing.'), style: Look.small),
        const SizedBox(height: 10),
        SaveButton(switch (left) {
          0 => tr('Finish session'),
          _ when needsReason => tr('Choose a reason to skip'),
          _ => tr('Skip {left} and finish', {'left': left}),
        }, onSave: needsReason ? null : _finish),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Keep recording'))),
      ],
    );
  }
}
