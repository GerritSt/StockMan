import 'package:flutter/material.dart';

import '../look/look.dart';
import '../words/job_words.dart';
import 'entered.dart';

/// The one button that saves everything that was typed and picked for an animal. It names the weight or the
/// checks and the tag, and below that every choice that is saved with it.
class SaveEntered extends StatelessWidget {
  const SaveEntered(
    this.entered, {
    super.key,
    required this.tag,
    required this.typing,
    required this.saved,
    required this.onSave,
  });

  final Entered entered;
  final String tag;

  /// Whether the number pad is open for the weight.
  final bool typing;

  /// What was just saved. Meanwhile nothing can be tapped.
  final String? saved;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final all = entered.unsaved;
    final more = {...all}..remove(entered.weightJob);
    final canSave = all.isNotEmpty && !entered.misses && saved == null;
    final below = saved == null && all.length > 1 ? Entered.wordsOf(more) : '';
    return FilledButton(
      onPressed: canSave ? onSave : null,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(_words(), textAlign: TextAlign.center),
          if (below.isNotEmpty)
            Text(
              _capital(below),
              textAlign: TextAlign.center,
              // On the grey button the colour of its own words.
              style: Look.small.copyWith(color: canSave ? Colors.white : Look.quiet),
            ),
        ],
      ),
    );
  }

  String _words() {
    final all = entered.unsaved, before = entered.savedGrams;
    if (saved != null) return '${_capital(saved!)} saved for $tag';
    if (entered.misses) return 'Choose what to check again';
    if (all.isNotEmpty) {
      // The button names the weight when there is one, and otherwise all the checks.
      final named = all.containsKey(entered.weightJob) ? [entered.weightJob!] : all.keys;
      final changes = named.every(entered.wasSaved);
      return '${changes ? 'Change to' : 'Save'} ${entered.sum(all)} for $tag';
    }
    if (!typing) return 'Save checks';
    if (before != null && entered.grams == before) return '${numberWords(before / 1000)} kg is already saved';
    return '${before == null ? 'Save' : 'Change'} ${jobInside(entered.weightJob!.id)}';
  }

  static String _capital(String words) => words[0].toUpperCase() + words.substring(1);
}
