import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/jobs/job.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/session_words.dart';
import 'session_page.dart';
import 'take_over_bar.dart';

/// The open sessions of others, on the Work page. A tap opens one to look at.
class OthersAtWork extends StatelessWidget {
  const OthersAtWork({super.key});

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, farm = book.farm;
    return Column(
      children: [
        for (final session in farm.sessions)
          if (session.open && !book.mayRecordIn(session.id))
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: Look.side),
              shape: const Border(bottom: BorderSide(color: Look.line)),
              leading: const Icon(Icons.assignment_turned_in_outlined, color: Look.main),
              title: Text(_title(book, session), style: Look.strong),
              subtitle: Text(waitingWords(book, session) ?? progressWords(session), style: Look.small),
              trailing: const Icon(Icons.chevron_right, color: Look.main),
              onTap: () => openSession(context, session.id),
            ),
      ],
    );
  }

  String _title(FarmBook book, Session session) {
    final name = sessionName(book.farm, session), recorder = session.recorder;
    final busy = book.farm.has(recorder) && recorder != book.me.person;
    return busy
        ? tr('{person} is busy with {name}', {'person': book.farm.personName(recorder), 'name': name})
        : tr('{name} is not finished', {'name': name});
  }
}

/// Warns before a session starts when someone else already does the same job with some of these cattle.
/// Gives true to start anyway. Without signal the phone may not know.
Future<bool> mayStart(BuildContext context, List<String> animals, List<Job> jobs) async {
  final farm = FarmScope.of(context).farm, me = FarmScope.of(context).book.me.person;
  final busy = farm.alsoBusyWith(animals, jobs, me: me).firstOrNull;
  if (busy == null) return true;
  final (session, both) = busy;
  final same = jobsInLine(session.jobs.where(jobs.contains));
  final start = await showSheet<bool>(
    context,
    title: tr('{person} is already busy with this', {'person': farm.personName(session.recorder)}),
    builder: (sheet) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${sessionName(farm, session)}, $same, ${progressWords(session)}.', style: Look.strong),
        const SizedBox(height: 6),
        Text(
          both == 1
              ? tr('1 of your animals would get the same job twice.')
              : tr('{both} of your cattle would get the same job twice.', {'both': both}),
          style: Look.plain,
        ),
        const SizedBox(height: 14),
        FilledButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Choose something else'))),
        TextButton(onPressed: () => Navigator.of(sheet).pop(true), child: Text(tr('Start anyway'))),
      ],
    ),
  );
  return start ?? false;
}
