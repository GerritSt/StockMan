import 'package:flutter/material.dart' hide FormField;

import '../../../farm/breed.dart';
import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/groups.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/look.dart';
import '../../look/undo_bar.dart';
import '../../look/word_button.dart';
import '../../words/animal_words.dart';
import '../../words/event_words.dart';
import '../../words/group_words.dart';
import '../pick_breed.dart';
import 'calf_breed.dart';
import 'calf_lines.dart';
import 'form_page.dart';
import 'pick_parent.dart';

/// Records a birth. From the card of a cow the mother is known already.
Future<void> openBirth(BuildContext context, [String? motherId]) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _BirthPage(motherId)));
}

class _BirthPage extends StatefulWidget {
  const _BirthPage(this.motherId);

  final String? motherId;

  @override
  State<_BirthPage> createState() => _BirthPageState();
}

class _BirthPageState extends State<_BirthPage> {
  static const _mostCalves = 3;

  late String? _mother = widget.motherId;
  late final List<CalfOnPage> _calves = [CalfOnPage(_redraw)];

  /// Null while nobody knows.
  String? _father;

  /// Only when someone says that it is something else than half of each parent.
  Breed? _breedByHand;

  Day? _born;
  late final _note = TextEditingController()..addListener(_redraw);

  void _redraw() => setState(() {});

  @override
  void dispose() {
    for (final calf in _calves) {
      calf.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  bool get _unsaved =>
      _mother != widget.motherId ||
      _father != null ||
      _breedByHand != null ||
      _calves.length > 1 ||
      !_calves.first.isEmpty ||
      _note.text.trim().isNotEmpty;

  /// Null also when the animal left the herd while this page was open.
  Animal? _inHerd(Farm farm, String? id) => id != null && farm.has(id) ? farm.animal(id) : null;

  String? _missing(FarmScope scope) {
    if (!scope.can(Act.recordWork)) return notOnThisFarm;
    if (_inHerd(scope.farm, _mother) == null) return tr('Choose the mother');
    for (final calf in _calves) {
      final missing = calf.missing(
        scope.farm,
        alone: _calves.length == 1,
        others: [
          for (final other in _calves)
            if (other != calf) other.tag,
        ],
      );
      if (missing != null) return missing;
    }
    return null;
  }

  /// Save heifer calf for 0008, or Save 2 calves for 0008.
  String _button(Farm farm) {
    final mother = _tagOf(_inHerd(farm, _mother)!), only = _calves.first;
    if (_calves.length > 1) {
      return tr('Save {n} calves for {mother}', {'n': _calves.length, 'mother': mother});
    }
    return tr(only.bornDead ? 'Save stillborn {calf} for {mother}' : 'Save {calf} for {mother}', {
      'calf': calfWords(only.sex!),
      'mother': mother,
    });
  }

  static String _tagOf(Animal animal) => animal.tag.isEmpty ? tr('the mother') : animal.tag;

  /// 0451 added to Group 1. A calf without a tag is told by its mother.
  String _saved(Animal mother, String group) {
    final alive = _calves.where((calf) => !calf.bornDead).toList();
    if (alive.isEmpty) return tr('Birth saved for {tagOf}', {'tagOf': _tagOf(mother)});
    final who = switch (alive) {
      [final one] => one.tag.isEmpty ? tr('Calf of {tagOf}', {'tagOf': _tagOf(mother)}) : one.tag,
      _ => tr('{n} calves', {'n': alive.length}),
    };
    return group.isEmpty
        ? tr('{who} added to the herd', {'who': who})
        : tr('{who} added to {group}', {'who': who, 'group': groupTitle(group)});
  }

  Future<void> _save() async {
    final scope = FarmScope.of(context), book = scope.book, farm = scope.farm;
    final messenger = ScaffoldMessenger.of(context), mother = farm.animal(_mother!)!;
    final words = _saved(mother, mother.group == null ? '' : farm.group(mother.group!)?.name ?? '');
    final record = await book.recordBirth(
      mother.id,
      [for (final calf in _calves) calf.toSave],
      father: _inHerd(farm, _father)?.id,
      breed: _breedByHand,
      note: _note.text,
      on: _born,
    );
    showUndo(messenger, words, () => book.undo(record));
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pick(String title, List<Animal> cattle, ValueChanged<String> onPicked) async {
    final picked = await pickParent(context, title: title, cattle: cattle);
    if (picked != null && mounted) _parentsAre(() => onPicked(picked));
  }

  /// With another mother or father the breed is worked out again.
  void _parentsAre(VoidCallback change) => setState(() {
    change();
    _breedByHand = null;
  });

  Future<void> _pickBreed(Breed? now) async {
    final breed = await pickBreed(context, now: now, title: tr('Breed of the calf'));
    if (breed != null && mounted) setState(() => _breedByHand = breed);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final mother = _inHerd(farm, _mother), father = _inHerd(farm, _father);
    return FormPage(
      tr('Birth'),
      what: tr('The birth'),
      unsaved: _unsaved,
      missing: _missing(scope),
      button: () => _button(farm),
      onSave: _save,
      lines: [
        FormLine(tr('Mother'), child: _motherButton(farm, mother)),
        for (final (index, calf) in _calves.indexed)
          CalfLines(
            calf,
            key: ObjectKey(calf),
            number: _calves.length == 1 ? null : index + 1,
            onRemove: index == 0 ? null : () => _remove(calf),
            motherColour: mother?.colour ?? 'blue',
            onChanged: _redraw,
          ),
        if (_calves.length < _mostCalves) _anotherCalf(),
        FormLine(tr('Father'), child: _fatherChoices(farm, father)),
        if (mother != null) FormLine(tr('Breed'), child: _breed(mother, father)),
        WhenLine(
          title: tr('Born'),
          today: today,
          day: _born ?? today,
          onDay: (day) => setState(() => _born = day),
        ),
        FormField(tr('Note'), _note, most: 80, hint: tr('Problems, if any')),
      ],
    );
  }

  Widget _motherButton(Farm farm, Animal? mother) {
    void pick() => _pick(tr('Mother'), mothersOf(farm), (id) => _mother = id);
    return PickLine.of(
      mother == null ? null : ParentRow(mother, boxed: true),
      what: tr('the mother'),
      onPick: pick,
    );
  }

  Widget _anotherCalf() => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
    child: WordButton(
      tr('Another calf'),
      sign: Icons.add,
      onPressed: () => setState(() => _calves.add(CalfOnPage(_redraw))),
    ),
  );

  void _remove(CalfOnPage calf) {
    setState(() => _calves.remove(calf));
    // Its fields are still on the page until it is drawn again.
    WidgetsBinding.instance.addPostFrameCallback((_) => calf.dispose());
  }

  /// The bulls stand on the page itself, as long as there are only a few.
  Widget _fatherChoices(Farm farm, Animal? father) {
    final bulls = fathersOf(farm);
    if (bulls.length <= 6) {
      return Choices<String?>(
        {
          for (final bull in bulls) bull.id: bull.tag.isEmpty ? tr('No tag') : bull.tag,
          null: tr('Not known'),
        },
        small: {
          for (final bull in bulls)
            if (bull.breed != null) bull.id: breedName(bull.breed!.name),
        },
        inRow: 2,
        picked: father?.id,
        onPicked: (id) => _parentsAre(() => _father = id),
      );
    }
    void pick() => _pick(tr('Father'), bulls, (id) => _father = id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PickLine.of(
          father == null ? null : ParentRow(father, boxed: true),
          none: tr('Not known'),
          what: tr('the father'),
          onPick: pick,
        ),
        if (father != null)
          Align(
            alignment: Alignment.centerRight,
            child: WordButton(tr('Not known'), onPressed: () => _parentsAre(() => _father = null)),
          ),
      ],
    );
  }

  Widget _breed(Animal mother, Animal? father) {
    final breed = _breedByHand ?? Breed.ofCalf(mother.breed, father?.breed);
    return CalfBreed(
      breed,
      mother: mother.breed,
      father: father?.breed,
      byHand: _breedByHand != null,
      onChange: () => _pickBreed(breed),
    );
  }
}
