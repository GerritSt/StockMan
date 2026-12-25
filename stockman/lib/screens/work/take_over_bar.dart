import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../farm/take_over.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/word_button.dart';
import '../words/problem_words.dart';
import '../words/session_words.dart';

/// On a session that someone else records in: who that is, and asking to take over. Empty otherwise.
class TakeOverBar extends StatelessWidget {
  const TakeOverBar(this.sessionId, {super.key});

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), book = scope.book;
    final session = scope.farm.session(sessionId)!;
    if (!session.open || !scope.can(Act.recordWork) || book.mayRecordIn(sessionId)) {
      return const SizedBox.shrink();
    }
    final waiting = scope.farm.waitingFor(sessionId).contains(book.me.person);
    return Container(
      margin: const EdgeInsets.fromLTRB(Look.boxSide, 0, Look.boxSide, 10),
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      constraints: const BoxConstraints(minHeight: 52),
      decoration: BoxDecoration(color: Look.tint, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              waitingWords(book, session) ??
                  tr('{person} records in this session', {'person': scope.farm.personName(session.recorder)}),
              style: Look.strong,
            ),
          ),
          if (waiting)
            WordButton(tr('Stop waiting'), onPressed: () => _stopWaiting(context))
          else if (session.recorder != book.me.person)
            WordButton(tr('Take over'), onPressed: () => _askTakeOver(context, session)),
        ],
      ),
    );
  }

  Future<void> _stopWaiting(BuildContext context) async {
    final messages = ScaffoldMessenger.of(context);
    try {
      await FarmScope.of(context).book.stopWaiting(sessionId);
    } catch (problem) {
      messages.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    }
  }
}

/// Why nobody goes on with this session yet, or null when someone simply records in it.
String? waitingWords(FarmBook book, Session session) {
  final farm = book.farm, name = farm.personName(session.recorder);
  if (session.recorder == book.me.person) {
    return book.mayRecordIn(session.id) ? null : tr('Waiting for signal');
  }
  if (!farm.has(session.recorder)) return tr('{name} is not on the farm any more', {'name': name});
  return farm.waitingFor(session.id).contains(book.me.person)
      ? tr('Waiting for {name}\'s phone', {'name': name})
      : null;
}

/// For the popup of an animal: who waits for this session, or who has it now. Null when neither matters.
String? othersWords(FarmBook book, Session session) {
  final farm = book.farm, first = farm.waitingFor(session.id).firstOrNull;
  if (!session.open) return null;
  if (!book.mayRecordIn(session.id)) {
    return tr('{person} records in this session', {'person': farm.personName(session.recorder)});
  }
  return first == null ? null : tr('{person} wants to take over', {'person': farm.personName(first)});
}

Future<void> _askTakeOver(BuildContext context, Session session) => showSheet(
  context,
  title: tr('Take over {session}?', {'session': sessionName(FarmScope.of(context).farm, session)}),
  builder: (_) => _TakeOver(session.id),
);

class _TakeOver extends StatelessWidget {
  const _TakeOver(this.sessionId);

  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, farm = book.farm, session = farm.session(sessionId)!;
    final name = farm.personName(session.recorder), mine = _mine(book);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(progressWords(session), style: Look.strong),
        const SizedBox(height: 8),
        Text(
          farm.has(session.recorder)
              ? tr(
                  '{name}\'s phone gives it up once nothing is half typed there. All that {name2} saved comes with it.',
                  {'name': name, 'name2': name},
                )
              : tr(
                  '{name} is not on the farm any more. You go on with everything that arrived from that phone.',
                  {'name': name},
                ),
          style: Look.plain,
        ),
        const SizedBox(height: 14),
        SaveButton(
          mine == null ? tr('Take over') : tr('Finish {session} first', {'session': sessionName(farm, mine)}),
          onSave: mine == null ? () => _save(context, book) : null,
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Not now'))),
      ],
    );
  }

  Session? _mine(FarmBook book) =>
      book.farm.sessions.where((session) => book.mayRecordIn(session.id)).firstOrNull;

  Future<void> _save(BuildContext context, FarmBook book) async {
    final sheet = Navigator.of(context);
    await book.takeOver(sessionId);
    sheet.pop();
  }
}
