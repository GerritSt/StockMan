import 'package:flutter/material.dart' hide FormField;

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/medicine.dart';
import '../../farm/record.dart';
import '../../farm/undo.dart';
import '../../farm/whole_group.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/form_rows.dart';
import '../look/header.dart';
import '../look/leave_page.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/undo_bar.dart';
import '../words/count_words.dart';
import '../words/day_words.dart';
import '../words/group_words.dart';
import 'pick_cattle.dart';
import 'pick_groups.dart';

const dipSign = Icons.water_drop_outlined;

/// Writes down that whole groups were dipped. [groupId] is picked already when it is given.
Future<void> openDip(BuildContext context, [String? groupId]) {
  // A message from the page before would cover the button.
  ScaffoldMessenger.of(context).clearSnackBars();
  return Navigator.of(context).push(MaterialPageRoute(builder: (_) => _DipPage(groupId)));
}

class _DipPage extends StatefulWidget {
  const _DipPage(this.groupId);

  final String? groupId;

  @override
  State<_DipPage> createState() => _DipPageState();
}

class _DipPageState extends State<_DipPage> {
  /// Stands for a product that is not in the list yet.
  static const _other = '';

  late final _groups = {?widget.groupId};
  String? _product;
  final _name = TextEditingController(), _days = TextEditingController();

  /// Those that were ticked, also when their group is not picked any more.
  var _left = <String>[];
  Day? _earlier;

  @override
  void initState() {
    super.initState();
    for (final field in [_name, _days]) {
      field.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _days.dispose();
    super.dispose();
  }

  void _pickProduct(String id, Farm farm) => setState(() {
    if (_product == id) return;
    _product = id;
    _days.text = id == _other ? '' : '${farm.product(id)!.label.noSlaughter}';
  });

  Future<void> _pickLeft(List<Animal> cattle) async {
    final left = await pickCattle(
      context,
      title: 'Not dipped',
      cattle: cattle,
      ticked: _left,
      noneIsFine: true,
      button: (n) => n == 0 ? 'All were dipped' : '${cattleWords(n)} not dipped',
    );
    if (left != null && mounted) setState(() => _left = left);
  }

  /// What is filled in now, as far as it is still on the farm. Another phone can have changed something.
  _Dip _read(Farm farm) {
    final groups = [
      for (final group in farm.groups)
        if (_groups.contains(group.id)) group,
    ];
    final here = farm.cattleIn([for (final group in groups) group.id]);
    final products = farm.productsTo(Use.dip);
    final known = products.where((product) => product.id == _product).firstOrNull;
    return _Dip(
      groups: groups,
      here: here,
      left: [
        for (final animal in here)
          if (_left.contains(animal.id)) animal,
      ],
      missing: [
        for (final group in groups)
          for (final animal in group.cattle)
            if (animal.isMissing) animal,
      ],
      // Without a list there is nothing to choose, so the name is typed right away.
      types: _product == _other || products.isEmpty,
      medicine: known?.name ?? _name.text.trim(),
      noSlaughter: int.tryParse(_days.text),
      on: _earlier ?? FarmScope.of(context).book.today,
    );
  }

  Future<void> _save(_Dip dip) async {
    final book = FarmScope.of(context).book, page = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final record = await showSheet<Record>(
      context,
      title: '${cattleWords(dip.dipped)} dipped?',
      builder: (_) => _LastLook(dip),
    );
    if (record == null || !page.mounted) return;
    page.pop();
    showUndo(messenger, '${cattleWords(dip.dipped)} dipped', () => book.undo(record));
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, dip = _read(farm), missing = dip.stillMissing;
    return LeavePage(
      what: 'The dip',
      unsaved: _groups.length > (widget.groupId == null ? 0 : 1) || _product != null || _name.text.isNotEmpty,
      child: Scaffold(
        appBar: const FarmHeader('Dip cattle'),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    FormLine('Groups', child: _groupsLine(dip)),
                    FormLine('Product', child: _products(farm)),
                    if (dip.types) FormField('Name', _name, hint: 'Name on the container'),
                    FormField(
                      'No slaughter',
                      _days,
                      number: true,
                      most: 3,
                      unit: 'days',
                      note: dip.types ? 'From the label' : 'As last time. Check the label.',
                    ),
                    if (dip.groups.isNotEmpty) FormLine('Not dipped', child: _leftLine(dip)),
                    WhenLine(
                      today: scope.book.today,
                      day: dip.on,
                      onDay: (day) => setState(() => _earlier = day),
                    ),
                  ],
                ),
              ),
              const DoubleLine(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
                child: FilledButton(
                  onPressed: missing == null ? () => _save(dip) : null,
                  child: Text(missing ?? 'Dip ${cattleWords(dip.dipped)}'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _groupsLine(_Dip dip) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 6,
    children: [
      PickGroups.many(
        picked: _groups,
        onPicked: (group) =>
            setState(() => _groups.contains(group) ? _groups.remove(group) : _groups.add(group)),
      ),
      if (dip.missing.isNotEmpty) ...[TagsOf(dip.missing), Text('Missing, so left out', style: Look.small)],
    ],
  );

  Widget _products(Farm farm) {
    final products = farm.productsTo(Use.dip);
    if (products.isEmpty) return Text('The first one', style: Look.plain.copyWith(color: Look.quiet));
    return Choices(
      {for (final product in products) product.id: product.name, _other: 'Other'},
      inRow: 2,
      picked: _product,
      onPicked: (id) => _pickProduct(id, farm),
    );
  }

  Widget _leftLine(_Dip dip) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      if (dip.left.isNotEmpty) TagsOf(dip.left),
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
        ),
        onPressed: () => _pickLeft(dip.here),
        child: Text(dip.left.isEmpty ? 'Nobody' : 'Change'),
      ),
    ],
  );
}

/// A dip before it is saved.
class _Dip {
  const _Dip({
    required this.groups,
    required this.here,
    required this.left,
    required this.missing,
    required this.types,
    required this.medicine,
    required this.noSlaughter,
    required this.on,
  });

  final List<Group> groups;

  /// The cattle of these groups without the missing ones, and those of them that were not dipped.
  final List<Animal> here, left, missing;

  /// The name of the product is typed, not picked.
  final bool types;
  final String medicine;

  /// In days. Null while nothing is filled in, because no days must be typed as 0.
  final int? noSlaughter;
  final Day on;

  int get dipped => here.length - left.length;

  /// What the button asks for, or null when the dip can be saved.
  String? get stillMissing {
    if (groups.isEmpty) return 'Choose the groups';
    if (medicine.isEmpty) return types ? 'Type the product' : 'Choose the product';
    if (noSlaughter == null) return 'Enter the days no slaughter';
    return dipped == 0 ? 'Nobody was dipped' : null;
  }
}

/// Everything once more, because one tap writes in the history of many animals. Gives the saved record.
class _LastLook extends StatelessWidget {
  const _LastLook(this.dip);

  final _Dip dip;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, days = dip.noSlaughter!;
    String day(Day day) => dayWords(day, today: book.today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Line('Groups', [for (final group in dip.groups) groupTitle(group.name)].join(', ')),
        _Line('Product', dip.medicine),
        _Line('No slaughter', days == 0 ? '0 days' : lastDayWords(dip.on.plus(days), today: book.today)),
        _Line('When', day(dip.on)),
        if (dip.left.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Text('Not dipped'),
          const SizedBox(height: 4),
          TagsOf(dip.left),
        ],
        const SizedBox(height: 14),
        SaveButton(
          'Yes, dipped',
          onSave: () async {
            final record = await book.dip(
              [for (final group in dip.groups) group.id],
              medicine: dip.medicine,
              noSlaughter: days,
              notDipped: [for (final animal in dip.left) animal.id],
              on: dip.on,
            );
            if (context.mounted) Navigator.of(context).pop(record);
          },
        ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Not yet')),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.title, this.words);

  final String title, words;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      spacing: 12,
      children: [
        Text(title),
        Expanded(
          child: Text(words, textAlign: TextAlign.end, style: Look.heading),
        ),
      ],
    ),
  );
}
