import 'package:flutter/material.dart';

import '../words/problem_words.dart';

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
      label: 'Undo',
      onPressed: () async {
        try {
          await undo();
          say('Undone');
        } catch (problem) {
          say(problemWords(problem));
        }
      },
    ),
  );
}
