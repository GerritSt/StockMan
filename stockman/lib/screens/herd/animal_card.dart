import 'package:flutter/material.dart';

import '../../farm/attention.dart';
import '../../farm/cattle.dart';
import '../../farm/in_and_out.dart';
import '../../farm/list/old_weights.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../photos/animal_photos.dart';
import '../words/problem_words.dart';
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
import 'fix/details_section.dart';
import 'fix/history_section.dart';
import 'in_and_out/birth.dart';
import 'in_and_out/sell.dart';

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

  /// What was just saved while the card stays open, and what takes it back.
  ({String said, Future<void> Function() undo})? _saved;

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
    final said = capital(words);
    if (widget.inSession) {
      _open(null);
      return _stays(said, () => book.undo(record));
    }
    showUndo(ScaffoldMessenger.of(context), said, () => book.undo(record));
    Navigator.of(context).pop();
  }

  /// Says it at the bottom of the card, which stays open.
  void _stays(String said, Future<void> Function() undo) => setState(() {
    _saved = (said: said, undo: undo);
    _problem = null;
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

  /// Something else is opened, so the last message only takes room.
  void _forget() => setState(() => _saved = _problem = null);

  void _answer(OnCard card, Attention waiting) => waiting.waits == Waits.check
      ? _open(AnimalJob.check)
      : openWaiting(context, card, waiting, onTypeTag: () => _open(AnimalJob.newTag));

  Future<void> _putBack(OnCard card) async {
    final record = await FarmScope.of(context).book.returnToHerd(card.animal.id);
    if (mounted) card.onSaved(record, tr('{who} is back in the herd', {'who': card.who}));
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, book = scope.book;
    final animal = farm.animal(widget.animalId);
    // Another phone may have taken back that it was added, while this card is open.
    if (animal == null) return const SizedBox.shrink();
    final card = OnCard(animal, top: CardTop(animal), onBack: () => _open(null), onSaved: _onSaved);
    final inHerd = farm.has(animal.id), mayChange = scope.can(Act.changeHerd);
    // Another phone may also have sold it. Then there is nothing left to fill in.
    if (_job case final job? when inHerd) return _form(job, card);
    return Popup(
      top: card.top,
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_saved case (:final said, :final undo)?)
            SavedBar(
              said,
              onUndo: () => _tryTo(() async {
                await undo();
                _saved = null;
              }),
            ),
          if (mayChange && farm.gone.any((one) => one.id == animal.id))
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: SaveButton(tr('Put back in the herd'), outlined: true, onSave: () => _putBack(card)),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_problem != null) NoticeLine(_problem!),
          CardNotices(animal, onAnswer: (waiting) => _answer(card, waiting)),
          if (inHerd) JobButtons(animal, inSession: widget.inSession, onPicked: _pick),
          PhotosSection(
            animal,
            onSaved: _stays,
            onProblem: (problem) => setState(() {
              _saved = null;
              _problem = problem;
            }),
          ),
          DetailsSection(
            animal,
            onOpen: _forget,
            onFixed: (record, said) => _stays(said, () => book.undo(record)),
          ),
          HistorySection(
            animal,
            inSession: widget.inSession,
            onOpen: _forget,
            onFixed: (record, said) => _stays(said, () => _putRight(record)),
          ),
        ],
      ),
    );
  }

  /// What was taken back a moment ago counts again.
  Future<void> _putRight(Record record) async {
    final book = FarmScope.of(context).book;
    final wrong = book.farm.oldWeightFoundWrong(record, widget.animalId);
    wrong == null ? await book.putBack(record) : await book.undo(wrong);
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
