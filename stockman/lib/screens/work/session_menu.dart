import 'package:flutter/material.dart';

import '../../farm/jobs/all_jobs.dart';
import '../../farm/session_report.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../words/session_words.dart';
import 'add_jobs.dart';
import 'ask_why.dart';
import 'mark_field.dart';
import 'record_popup.dart';
import 'session_files.dart';

/// What else can be done with an open session: more jobs, its files as it stands now, and throwing it away.
Future<void> openSessionMenu(BuildContext context, Session session) async {
  final scope = FarmScope.of(context), name = sessionName(scope.farm, session);
  final picked = await showSheet<_Picked>(
    context,
    title: name,
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mayRecordIn(scope, session) && session.jobs.length < allJobs.length)
          OutlinedButton(
            onPressed: () => Navigator.of(sheet).pop(_Picked.addJobs),
            child: Text(tr('Add jobs')),
          ),
        if (session.mark case final mark? when mayRecordIn(scope, session)) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.of(sheet).pop(_Picked.changeMark),
            child: Text(tr('Change the mark {text}', {'text': mark.text})),
          ),
        ],
        const SizedBox(height: 10),
        Text(tr('Export without finishing'), style: Look.small),
        const SizedBox(height: 8),
        SessionFiles(SessionReport.of(scope.farm, session.id)),
        const SizedBox(height: 8),
        if (mayRecordIn(scope, session))
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(_Picked.discard),
            style: _warning,
            child: Text(tr('Discard session')),
          ),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Close'))),
      ],
    ),
  );
  if (picked == null || !context.mounted) return;
  if (picked == _Picked.addJobs) return openAddJobs(context, session.id);
  if (picked == _Picked.changeMark) return openChangeMark(context, session.id);
  final page = Navigator.of(context);
  final gone = await showSheet<bool>(
    context,
    title: tr('Discard {name}?', {'name': name}),
    builder: (_) => _Discard(session.id),
  );
  if (gone == true) page.pop();
}

enum _Picked { addJobs, changeMark, discard }

final _warning = TextButton.styleFrom(foregroundColor: Look.warning);

class _Discard extends StatefulWidget {
  const _Discard(this.sessionId);

  final String sessionId;

  @override
  State<_Discard> createState() => _DiscardState();
}

class _DiscardState extends State<_Discard> {
  var _reason = const Reason();

  @override
  Widget build(BuildContext context) {
    final session = FarmScope.of(context).farm.session(widget.sessionId)!;
    final results = [
      for (final animal in session.animals)
        for (final job in session.jobs) ?session.result(animal, job),
    ].length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(switch (results) {
          0 => tr('Nothing is recorded yet.'),
          1 => tr('1 result will not count any more. It stays in the history.'),
          _ => tr('{results} results will not count any more. They stay in the history.', {
            'results': results,
          }),
        }, style: Look.plain),
        ReasonPicker(
          ['Started by mistake', 'Only trying it out'],
          _reason,
          onChanged: (reason) => setState(() => _reason = reason),
        ),
        FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Keep the session'))),
        const SizedBox(height: 8),
        SaveButton(
          _reason.words.isEmpty ? tr('Choose a reason to discard') : tr('Discard session'),
          warns: true,
          onSave: _reason.words.isEmpty ? null : _discard,
        ),
      ],
    );
  }

  Future<void> _discard() async {
    final sheet = Navigator.of(context);
    await FarmScope.of(context).book.discardSession(widget.sessionId, reason: _reason.words);
    sheet.pop(true);
  }
}
