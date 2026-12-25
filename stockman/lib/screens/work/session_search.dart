import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/jobs/job.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/word_button.dart';
import '../words/animal_words.dart';
import 'dose_sheet.dart';
import 'session_table.dart';
import 'sliding_columns.dart';

/// What a search finds: first in this session, then in the rest of the herd.
class FoundInSession extends StatelessWidget {
  const FoundInSession(
    this.session,
    this.typed, {
    super.key,
    required this.onTap,
    required this.onAdd,
    required this.onAddNew,
  });

  final Session session;
  final String typed;
  final void Function(String animal, [Job? job]) onTap;

  /// Null for someone who only looks.
  final ValueChanged<Animal>? onAdd;

  /// Gives the tag that was typed, when no animal has exactly this one.
  final ValueChanged<String>? onAddNew;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final found = farm.find(typed);
    final here = [
      for (final animal in found)
        if (session.animals.contains(animal.id)) animal.id,
    ];
    final others = [
      for (final animal in found)
        if (typed.isNotEmpty && !session.animals.contains(animal.id)) animal,
    ];
    return ListView(
      children: [
        if (here.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              tr('{typed} is not in this session', {'typed': typed}),
              style: Look.plain.copyWith(color: Look.quiet),
            ),
          )
        else ...[
          SlidingColumns(
            columns: session.jobs.length,
            child: Column(
              children: [
                SessionColumnNames(session),
                for (final animal in here)
                  SessionRow(
                    session,
                    animal,
                    was: farm.foundBy(farm.animal(animal)!, typed),
                    mayRecord: onAdd != null,
                    onTap: (job) => onTap(animal, job),
                  ),
              ],
            ),
          ),
        ],
        if (others.isNotEmpty && onAdd != null) ...[
          PartHeading(tr('In other groups')),
          for (final animal in others)
            ListTile(
              leading: EarTag(tag: animal.tag, colour: animal.colour),
              title: Text(kindOf(animal)),
              subtitle: switch (farm.foundBy(animal, typed)) {
                final was? => Text(tr('Was {was}', {'was': was})),
                null => null,
              },
              trailing: WordButton(
                tr('Add'),
                label: tr('Add {tag}', {'tag': tagWords(animal)}),
                onPressed: () => onAdd!(animal),
              ),
              onTap: () => onAdd!(animal),
            ),
        ],
        if (typed.isNotEmpty && onAddNew != null && !found.any((animal) => animal.tag == typed))
          Align(
            alignment: Alignment.centerLeft,
            child: WordButton(
              tr('Add {typed} as a new animal', {'typed': typed}),
              sign: Icons.add,
              onPressed: () => onAddNew!(typed),
            ),
          ),
      ],
    );
  }
}

/// Asks whether an animal of another group joins the session today. Gives true when it did.
Future<bool?> askToAdd(BuildContext context, String sessionId, Animal animal) => showSheet(
  context,
  title: tr('Add {tag} to this session?', {'tag': tagWords(animal)}),
  builder: (sheet) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        animal.isMissing
            ? tr('It is marked as missing. This marks it as found, and it stays in its own group.')
            : tr('It stays in its own group.'),
        style: Look.plain,
      ),
      const SizedBox(height: 12),
      SaveButton(
        tr('Add {tag}', {'tag': tagWords(animal)}),
        onSave: () async {
          await FarmScope.of(context).book.addToSession(sessionId, animal.id);
          if (sheet.mounted) Navigator.of(sheet).pop(true);
        },
      ),
      TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Not now'))),
    ],
  ),
);
