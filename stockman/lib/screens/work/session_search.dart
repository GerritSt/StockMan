import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/problem_words.dart';
import 'dose_sheet.dart';
import 'session_table.dart';
import 'signs.dart';

/// What a search finds: first in this session, then in the rest of the herd.
class FoundInSession extends StatelessWidget {
  const FoundInSession(this.session, this.typed, {super.key, required this.onTap, required this.onAdd});

  final Session session;
  final String typed;
  final ValueChanged<String> onTap;

  /// Null for someone who only looks.
  final ValueChanged<Animal>? onAdd;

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
            child: Text('$typed is not in this session', style: Look.plain.copyWith(color: Look.quiet)),
          )
        else ...[
          SessionColumnNames(session),
          for (final animal in here)
            SessionRow(session, animal, mayRecord: onAdd != null, onTap: () => onTap(animal)),
        ],
        if (others.isNotEmpty && onAdd != null) ...[
          const PartHeading('In other groups'),
          for (final animal in others)
            ListTile(
              leading: EarTag(tag: animal.tag, colour: animal.colour),
              title: Text(kindWords(animal)),
              trailing: Text('Add', style: Look.strong.copyWith(color: Look.main)),
              onTap: () => onAdd!(animal),
            ),
        ],
      ],
    );
  }
}

/// Asks whether an animal of another group joins the session today. Gives true when it did.
Future<bool?> askToAdd(BuildContext context, String sessionId, Animal animal) => showSheet(
  context,
  title: 'Add ${tagWords(animal)} to this session?',
  builder: (_) => _AddAnimal(sessionId, animal),
);

class _AddAnimal extends StatefulWidget {
  const _AddAnimal(this.sessionId, this.animal);

  final String sessionId;
  final Animal animal;

  @override
  State<_AddAnimal> createState() => _AddAnimalState();
}

class _AddAnimalState extends State<_AddAnimal> {
  bool _busy = false;
  String? _problem;

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      await FarmScope.of(context).book.addToSession(widget.sessionId, widget.animal.id);
      if (mounted) Navigator.of(context).pop(true);
    } on FarmProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('It stays in its own group.', style: Look.plain),
      const SizedBox(height: 12),
      if (_problem != null) WarningLine(_problem!),
      FilledButton(onPressed: _busy ? null : _add, child: Text('Add ${tagWords(widget.animal)}')),
      TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Not now')),
    ],
  );
}
