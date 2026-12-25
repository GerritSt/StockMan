import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/breed.dart';
import '../../farm/cattle.dart';
import '../../farm/in_and_out.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../words/animal_words.dart';
import '../words/day_words.dart';
import '../words/problem_words.dart';
import 'animal_facts.dart';
import '../work/vet/visit_sheet.dart';
import 'animal_history.dart';
import 'animal_jobs/change_group.dart';
import 'animal_jobs/check.dart';
import 'animal_jobs/death.dart';
import 'animal_jobs/job_buttons.dart';
import 'animal_jobs/job_form.dart';
import 'animal_jobs/missing.dart';
import 'animal_jobs/new_tag.dart';
import 'animal_jobs/remind.dart';
import 'animal_jobs/treat.dart';
import 'animal_jobs/waiting_sheet.dart';
import 'animal_top.dart';
import 'card_notices.dart';
import 'in_and_out/birth.dart';
import 'in_and_out/sell.dart';
import 'pick_breed.dart';

export 'card_notices.dart' show animalNotices;

/// One animal with its history, as a popup over the page.
Future<void> openAnimal(BuildContext context, String animalId) {
  final seen = FarmScope.of(context).seen;
  seen.value = {...seen.value, animalId};
  final overPopup = ModalRoute.of(context) is PopupRoute;
  return showPopupWithPad(context, builder: (_) => _AnimalCard(animalId, inSession: overPopup));
}

class _AnimalCard extends StatefulWidget {
  const _AnimalCard(this.animalId, {required this.inSession});

  final String animalId;

  /// Opened over the popup that weighs or vaccinates. That popup would cover an Undo at the bottom of the
  /// page, so the card then stays open after saving, with Undo at its top.
  final bool inSession;

  @override
  State<_AnimalCard> createState() => _AnimalCardState();
}

class _AnimalCardState extends State<_AnimalCard> {
  /// The job whose form is open. Null shows the card itself.
  AnimalJob? _job;
  String? _problem;

  /// What was just saved while the card stays open.
  ({Record record, String said})? _saved;

  void _open(AnimalJob? job) => setState(() {
    _job = job;
    _saved = null;
    _problem = null;
  });

  /// Birth and Sell have a page of their own. It takes the place of the card.
  void _pick(AnimalJob job) {
    final pages = Navigator.of(context), id = widget.animalId;
    switch (job) {
      case AnimalJob.birth:
        pages.pop();
        openBirth(pages.context, id);
      case AnimalJob.sell:
        pages.pop();
        openSell(pages.context, [id]);
      default:
        _open(job);
    }
  }

  void _onSaved(Record record, String words) {
    final book = FarmScope.of(context).book;
    final said = '${words[0].toUpperCase()}${words.substring(1)}';
    if (widget.inSession) {
      _open(null);
      return setState(() => _saved = (record: record, said: said));
    }
    showUndo(ScaffoldMessenger.of(context), said, () => book.undo(record));
    Navigator.of(context).pop();
  }

  Future<void> _undo(Record record) => _tryTo(() async {
    await FarmScope.of(context).book.undo(record);
    _saved = null;
  });

  /// Does it, and says at the top of the card when that fails.
  Future<void> _tryTo(Future<void> Function() save) async {
    String? problem;
    try {
      await save();
    } catch (error) {
      problem = problemWords(error);
    }
    if (mounted) setState(() => _problem = problem);
  }

  void _answer(OnCard card, Attention waiting) => waiting.waits == Waits.check
      ? _open(AnimalJob.check)
      : openWaiting(context, card, waiting, onTypeTag: () => _open(AnimalJob.newTag));

  Future<void> _addBreed(Animal animal) async {
    final book = FarmScope.of(context).book;
    final breed = await pickBreed(
      context,
      now: animal.breed,
      title: animal.tag.isEmpty ? 'Breed' : 'Breed of ${animal.tag}',
    );
    if (breed == null) return;
    await _tryTo(() => book.addBreed(animal.id, breed));
  }

  Future<void> _putBack(OnCard card) async {
    final record = await FarmScope.of(context).book.returnToHerd(card.animal.id);
    if (mounted) card.onSaved(record, '${card.who} is back in the herd');
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final animal = farm.animal(widget.animalId);
    // Another phone may have taken back that it was added, while this card is open.
    if (animal == null) return const SizedBox.shrink();
    final card = OnCard(animal, top: CardTop(animal), onBack: () => _open(null), onSaved: _onSaved);
    final inHerd = farm.has(animal.id), mayChange = scope.can(Act.changeHerd);
    // Another phone may also have sold it. Then there is nothing left to fill in.
    if (_job case final job? when inHerd) return _form(job, card);
    return Popup(
      top: card.top,
      bottom: mayChange && farm.gone.any((one) => one.id == animal.id)
          ? Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: SaveButton('Put back in the herd', outlined: true, onSave: () => _putBack(card)),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_problem != null) NoticeLine(_problem!),
          if (_saved case (:final record, :final said)?)
            NoticeLine(
              said,
              good: true,
              button: OutlinedButton(onPressed: () => _undo(record), child: const Text('Undo')),
            ),
          CardNotices(animal, onAnswer: (waiting) => _answer(card, waiting)),
          if (inHerd) JobButtons(animal, inSession: widget.inSession, onPicked: _pick),
          _BreedLine(
            animal.breed,
            // Once it is known it stays.
            onAdd: inHerd && mayChange && (animal.breed?.isNotSure ?? true) ? () => _addBreed(animal) : null,
          ),
          AnimalFacts(animal.id),
          for (final event in historyOf(farm, animal.id, today).reversed) _EventLine(event),
        ],
      ),
    );
  }

  Widget _form(AnimalJob job, OnCard card) => switch (job) {
    AnimalJob.treat => TreatForm(card),
    AnimalJob.newTag => NewTagForm(card),
    AnimalJob.changeGroup => ChangeGroupForm(card),
    AnimalJob.remind => RemindForm(card),
    AnimalJob.missing => MissingForm(card),
    AnimalJob.death => DeathForm(card),
    AnimalJob.check => CheckForm(card),
    AnimalJob.birth || AnimalJob.sell => throw StateError('${job.name} has a page of its own'),
  };
}

class _BreedLine extends StatelessWidget {
  const _BreedLine(this.breed, {this.onAdd});

  final Breed? breed;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => CardLine(
    child: Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'Breed  ',
              style: Look.plain.copyWith(color: Look.quiet),
              children: [
                TextSpan(text: breed == null ? 'Not known' : breedWords(breed!), style: Look.strong),
              ],
            ),
          ),
        ),
        if (onAdd != null) OutlinedButton(onPressed: onAdd, child: const Text('Add')),
      ],
    ),
  );
}

class _EventLine extends StatelessWidget {
  const _EventLine(this.event);

  final AnimalEvent event;

  @override
  Widget build(BuildContext context) => CardLine(
    child: MergeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 98,
            child: Text(
              dayWords(event.on, today: FarmScope.of(context).book.today),
              style: Look.plain.copyWith(color: Look.quiet),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(event.title, style: Look.strong),
                for (final line in event.lines) Text(line, style: Look.small),
                if (event.visit case final visit?) VisitButton(visit),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
