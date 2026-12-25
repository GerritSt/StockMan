import 'package:flutter/material.dart' hide FormField;

import '../../../farm/farm.dart';
import '../../../farm/groups.dart';
import '../../../farm/in_and_out.dart';
import '../../../farm/cattle.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../words/words.dart';
import '../../farm/pick_groups.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/ear_tag.dart';
import '../../look/form_rows.dart';
import '../../look/last_look.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/undo_bar.dart';
import '../../look/word_button.dart';
import '../../words/animal_words.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';
import '../../words/event_words.dart';
import '../../words/group_words.dart';
import '../../words/question_words.dart';
import '../animal_details.dart';
import '../typed_tag.dart';
import 'form_page.dart';
import 'price.dart';
import 'tags_in_sheet.dart';

/// Adds cattle that were bought, all from one seller.
Future<void> openBuy(BuildContext context) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _BuyPage()));
}

/// An animal that is on the page and not saved yet.
typedef _Bought = ({String tag, AnimalDetails details});

class _BuyPage extends StatefulWidget {
  const _BuyPage();

  @override
  State<_BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<_BuyPage> {
  final _bought = <_Bought>[];

  /// What the next animal is. It stays for the one after it, because cattle are often bought alike.
  var _details = const AnimalDetails(kind: '');
  late final _typed = _field(), _from = _field(), _price = _field();
  final _tagField = FocusNode();
  String? _group;
  Day? _when;

  TextEditingController _field() => TextEditingController()..addListener(() => setState(() {}));

  @override
  void dispose() {
    for (final field in [_typed, _from, _price]) {
      field.dispose();
    }
    _tagField.dispose();
    super.dispose();
  }

  String get _tag => _typed.text.trim().toUpperCase();
  Iterable<String> get _tags => _bought.map((one) => one.tag);
  Day get _day => _when ?? FarmScope.of(context).book.today;

  /// Why the typed tag can't be added yet.
  String? _notYet(Farm farm) =>
      tagRefused(farm, _tag, others: _tags) ??
      (_details.kind.isEmpty ? tr('Choose the kind for {tag}', {'tag': _tag}) : null);

  String? _missing(FarmScope scope) {
    if (!scope.can(Act.changeHerd)) return notOnThisFarm;
    // A tag that was typed and not added would be forgotten.
    if (_tag.isNotEmpty) return _notYet(scope.farm) ?? tr('Tap Add for {tag}', {'tag': _tag});
    if (_bought.isEmpty) return tr('Add the cattle');
    // Another phone can have used one of these tags since it was added here.
    if (_tags.map((tag) => tagRefused(scope.farm, tag)).nonNulls.firstOrNull case final refused?) {
      return refused;
    }
    if (_from.text.trim().isEmpty) return tr('Enter who you bought from');
    if (_price.text.trim().isNotEmpty && centsOf(_price.text) == null) return tr('Check the price');
    return null;
  }

  void _add() {
    if (_tag.isEmpty || _notYet(FarmScope.of(context).farm) != null) return;
    setState(() => _bought.add((tag: _tag, details: _details)));
    _typed.clear();
    _tagField.requestFocus();
  }

  Future<void> _lastLook() async {
    final messenger = ScaffoldMessenger.of(context), book = FarmScope.of(context).book;
    final group = FarmScope.of(context).farm.group(_group ?? '');
    final into = group == null ? '' : tr(' to {group}', {'group': groupTitle(group.name)});
    final who = _bought.length == 1 ? _bought.single.tag : cattleWords(_bought.length);
    final record = await showSheet<Record>(
      context,
      title: tr('Add {cattle}?', {'cattle': cattleWords(_bought.length)}),
      builder: (sheet) => LastLook(
        top: TagsInSheet([for (final one in _bought) (one.tag, one.details.colour)]),
        facts: _facts(FarmScope.of(sheet)),
        button: _bought.length == 1 ? tr('Yes, add {who}', {'who': who}) : tr('Yes, add them'),
        onSave: () => book.buyCattle(
          [for (final one in _bought) one.details.withTag(one.tag, group: group?.id)],
          from: _from.text,
          cents: centsOf(_price.text),
          on: _day,
        ),
      ),
    );
    if (record == null || !mounted) return;
    showUndo(messenger, tr('{who} added{into}', {'who': who, 'into': into}), () => book.undo(record));
    Navigator.of(context).pop();
  }

  List<(String, String)> _facts(FarmScope scope) {
    final farm = scope.farm, group = farm.group(_group ?? ''), now = farm.cattle.length;
    return [
      (tr('Bought from'), _from.text.trim()),
      if (group != null) (tr('Group'), _standing(farm, group)),
      if (centsOf(_price.text) case final cents?) (tr('Total price'), priceWords(cents)),
      (tr('When'), dayWords(_day, today: scope.book.today)),
      (tr('Cattle in the herd'), tr('{now} to {n}', {'now': now, 'n': now + _bought.length})),
    ];
  }

  /// Group 1, in Ridge.
  String _standing(Farm farm, Group group) {
    final camp = campNow(farm, group), title = groupTitle(group.name);
    return camp.isEmpty ? title : tr('{title}, in {camp}', {'title': title, 'camp': camp});
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, today = scope.book.today;
    final group = farm.group(_group ?? '');
    return FormPage(
      tr('Buy cattle'),
      what: tr('The purchase'),
      unsaved: _bought.isNotEmpty || [_typed, _from, _price].any((field) => field.text.trim().isNotEmpty),
      missing: _missing(scope),
      button: () {
        final who = _bought.length == 1 ? _bought.single.tag : cattleWords(_bought.length);
        return group == null
            ? tr('Add {who}', {'who': who})
            : tr('Add {who} to {group}', {'who': who, 'group': groupTitle(group.name)});
      },
      onSave: _lastLook,
      lines: [
        FormLine(tr('Cattle'), warning: _tagLine(farm), child: _nextAnimal(farm)),
        FormLine(tr('Breed'), child: PickBreedButton(_details, onChanged: _change)),
        FormLine(tr('Tag colour'), child: PickTagColour(_details, onChanged: _change)),
        for (final one in _bought)
          _BoughtRow(one, key: ValueKey(one.tag), onRemove: () => setState(() => _bought.remove(one))),
        FormField(tr('Bought from'), _from),
        if (farm.groups.isNotEmpty)
          FormLine(
            tr('Group'),
            child: Choices(
              {for (final one in farm.groups) one.id: groupTitle(one.name)},
              small: campsUnder(farm),
              inRow: 3,
              picked: group?.id,
              // A second tap takes it off, because an animal can wait for a group.
              onPicked: (id) => setState(() => _group = _group == id ? null : id),
            ),
          ),
        FormField(tr('Total price'), _price, before: 'R', number: true, most: 11, hint: tr('If known')),
        WhenLine(today: today, day: _day, onDay: (day) => setState(() => _when = day)),
      ],
    );
  }

  void _change(AnimalDetails details) => setState(() => _details = details);

  /// What is wrong with the typed tag, or what to look at twice.
  String? _tagLine(Farm farm) {
    if (_tag.isEmpty) return null;
    final similar = tagWarning(farm, _tag);
    return tagRefused(farm, _tag, others: _tags) ?? (similar.isEmpty ? null : similar);
  }

  Widget _nextAnimal(Farm farm) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Row(
        spacing: 6,
        children: [
          Expanded(
            child: TextField(
              controller: _typed,
              focusNode: _tagField,
              maxLength: 8,
              autocorrect: false,
              textCapitalization: TextCapitalization.characters,
              onSubmitted: (_) => _add(),
              decoration: InputDecoration(isDense: true, counterText: '', hintText: tr('Tag number')),
            ),
          ),
          OutlinedButton(
            onPressed: _tag.isEmpty || _notYet(farm) != null ? null : _add,
            child: Text(tr('Add')),
          ),
        ],
      ),
      PickKind(_details, onChanged: _change),
    ],
  );
}

/// An animal on the page, with a button to take it off.
class _BoughtRow extends StatelessWidget {
  const _BoughtRow(this.bought, {super.key, required this.onRemove});

  final _Bought bought;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final (:tag, :details) = bought;
    return ListTile(
      contentPadding: const EdgeInsets.only(left: Look.boxSide, right: 6),
      horizontalTitleGap: 14,
      leading: EarTag(tag: tag, colour: details.colour, width: 46),
      title: Text(animalWords(details.kind, details.breed?.name ?? '')),
      trailing: WordButton(tr('Remove'), label: tr('Remove {tag}', {'tag': tag}), onPressed: onRemove),
    );
  }
}
