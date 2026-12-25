import 'package:flutter/material.dart';

import '../../words/words.dart';
import '../words/problem_words.dart';
import 'look.dart';

/// Says at the bottom of the page what was saved, with Undo beside it for a slip of the thumb.
///
/// Take the [messenger] before the page or sheet closes. Then this shows on the page below it.
void showUndo(ScaffoldMessengerState messenger, String words, Future<void> Function() undo) {
  void say(String words, {SnackBarAction? action}) => messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(words),
        duration: Duration(seconds: action == null ? 4 : 10),
        action: action,
      ),
    );

  say(
    words,
    action: SnackBarAction(
      label: tr('Undo'),
      onPressed: () async {
        try {
          await undo();
          say(tr('Undone'));
        } catch (problem) {
          say(problemWords(problem));
        }
      },
    ),
  );
}

/// The same inside a box that stays open, where a message of the page would lie behind it.
class SavedBar extends StatelessWidget {
  const SavedBar(this.words, {super.key, required this.onUndo});

  final String words;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
    child: Semantics(
      liveRegion: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.fromLTRB(16, 2, 4, 2),
        decoration: BoxDecoration(color: Look.text, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Expanded(
              child: Text(words, style: Look.plain.copyWith(color: Colors.white)),
            ),
            TextButton(
              onPressed: onUndo,
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFC5DBA4)),
              child: Text(tr('Undo')),
            ),
          ],
        ),
      ),
    ),
  );
}
