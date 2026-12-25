import 'package:flutter/material.dart';

import '../../../farm/breed.dart';
import '../../../farm/cattle.dart';
import '../../../farm/details.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';
import '../../words/detail_words.dart';
import '../pick_breed.dart';
import 'find_tag.dart';

/// What stands below a detail while it is put right: the choices, what it was and will be, and one button that
/// says what is saved. Nothing is saved before that button.
class EditDetail extends StatefulWidget {
  const EditDetail(this.animal, this.detail, {super.key, required this.onSave});

  final Animal animal;
  final Detail detail;
  final Future<void> Function(Object? to, String said) onSave;

  @override
  State<EditDetail> createState() => _EditDetailState();
}

class _EditDetailState extends State<EditDetail> {
  late Object? _was = FarmScope.of(context).farm.detail(widget.animal.id, widget.detail);
  late Object? _to = _was;

  void _pick(Object? to) => setState(() => _to = to);

  String get _who => widget.animal.tag.isEmpty ? tr('This animal') : widget.animal.tag;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm, detail = widget.detail;
    // Another phone may have put it right in the meantime.
    final now = farm.detail(widget.animal.id, detail);
    if ('$now' != '$_was') _to = _was = now;
    final changed = '$_to' != '$_was', said = sayDetail(farm, _who, detail, _to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _choices(),
        if (changed) ...[
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              text: tr('Was {detail}, now ', {'detail': detailWords(farm, detail, _was) ?? tr('not known')}),
              children: [
                TextSpan(
                  text: detailWords(farm, detail, _to) ?? tr('not known'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            style: Look.small,
          ),
          for (final odd in oddDetails(farm, widget.animal.id, detail, _to))
            Text(
              tr('{odd}. Is this right?', {'odd': odd}),
              style: Look.small.copyWith(color: Look.warning, fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 10),
          SaveButton(said, onSave: () => widget.onSave(_to, said)),
        ],
      ],
    );
  }

  Widget _choices() {
    final farm = FarmScope.of(context).farm, detail = widget.detail;
    // What is known can turn out to be wrong while nobody knows what is right.
    final known = _was != null && _was != '';
    switch (detail) {
      case Detail.kind:
        return Choices<String>(
          {for (final kind in kindsToPick) kind: detailWords(farm, detail, kind)!},
          inRow: 3,
          picked: _to as String?,
          onPicked: _pick,
        );
      case Detail.breed:
        final breeds = {
          ...farm.breeds.take(5),
          if (farm.breeds.length < 2) ...const ['Bonsmara', 'Nguni', 'Angus', 'Brahman', 'Simbra'],
        }.take(5);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          children: [
            Choices<String>(
              {
                for (final breed in breeds) '${Breed.pure(breed).toData()}': breed,
                '${Breed.notSure.toData()}': tr('Not sure'),
              },
              inRow: 3,
              picked: '$_to',
              onPicked: (picked) => _pick(
                [
                  Breed.notSure,
                  ...breeds.map(Breed.pure),
                ].map((breed) => breed.toData()).firstWhere((data) => '$data' == picked),
              ),
            ),
            OutlinedButton(
              onPressed: () async {
                final breed = await pickBreed(
                  context,
                  now: Breed.fromData(_to),
                  title: tr('Breed of {who}', {'who': _who}),
                );
                if (breed != null && mounted) _pick(breed.toData());
              },
              child: Text(tr('A mix or another breed')),
            ),
          ],
        );
      case Detail.born:
        return _BornPicker(_to as String?, today: FarmScope.of(context).book.today.text, onPicked: _pick);
      case Detail.mother || Detail.father:
        final own = farm.parentsFor(widget.animal.id, detail);
        bool near(Animal one) => one.group == widget.animal.group;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 5,
          children: [
            if (own.isEmpty)
              Text(
                detail == Detail.mother
                    ? tr('There is no cow or heifer in the herd')
                    : tr('There is no bull in the herd'),
                style: Look.small,
              )
            else
              FindTag(
                [...own.where(near), ...own.where((one) => !near(one))],
                picked: _to as String?,
                onPicked: _pick,
              ),
            if (known)
              Choices<bool>({true: tr('Not known')}, picked: _to == null, onPicked: (_) => _pick(null)),
          ],
        );
      case Detail.colour:
        return TagColours(
          {...farm.tagColours, ?_to as String?}.where((one) => one.isNotEmpty).toList(),
          picked: _to as String? ?? '',
          onPicked: _pick,
        );
    }
  }
}

/// The year, then the month and the day for whoever knows them.
class _BornPicker extends StatelessWidget {
  const _BornPicker(this.born, {required this.today, required this.onPicked});

  final String? born;
  final String today;
  final ValueChanged<String?> onPicked;

  static List<String> get _months => [
    tr('January'),
    tr('February'),
    tr('March'),
    tr('April'),
    tr('May'),
    tr('June'),
    tr('July'),
    tr('August'),
    tr('September'),
    tr('October'), //
    tr('November'), tr('December'),
  ];

  @override
  Widget build(BuildContext context) {
    // A list can say something else, such as end of winter. Then it starts empty.
    final parts = RegExp(r'^\d{4}(-\d\d){0,2}$').hasMatch(born ?? '')
        ? [for (final part in born!.split('-')) int.parse(part)]
        : const <int>[];
    final year = parts.elementAtOrNull(0), month = parts.elementAtOrNull(1), day = parts.elementAtOrNull(2);
    final [thisYear, thisMonth, thisDay] = [for (final part in today.split('-')) int.parse(part)];
    String two(int number) => '$number'.padLeft(2, '0');
    void pick(int? year, int? month, int? day) {
      if (year == null) return onPicked(null);
      final last = month == null ? null : DateTime.utc(year, month + 1, 0).day;
      final text = [
        '$year',
        if (month != null) two(month),
        if (month != null && day != null) two(day > last! ? last : day),
      ].join('-');
      // The rest of this year has not come yet.
      onPicked(text.compareTo(today) > 0 ? '$year' : text);
    }

    final months = year == thisYear ? thisMonth : 12;
    final days = year == null || month == null
        ? 0
        : (year == thisYear && month == thisMonth ? thisDay : DateTime.utc(year, month + 1, 0).day);
    final large = MediaQuery.textScalerOf(context).scale(10) > 11;
    final fields = [
      _field(tr('Year'), year, {for (var one = thisYear; one > thisYear - 30; one--) one: '$one'}, (one) {
        pick(one, month, day);
      }),
      _field(tr('Month'), month, {
        for (var one = 1; one <= months; one++) one: _months[one - 1],
      }, year == null ? null : (one) => pick(year, one, day)),
      _field(tr('Day'), day, {
        for (var one = 1; one <= days; one++) one: '$one',
      }, month == null ? null : (one) => pick(year, month, one)),
    ];
    if (large) return Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 6, children: fields);
    return Row(
      spacing: 6,
      children: [
        for (final (index, flex) in const [10, 14, 9].indexed) Expanded(flex: flex, child: fields[index]),
      ],
    );
  }

  Widget _field(String title, int? value, Map<int, String> options, ValueChanged<int?>? onChanged) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Look.small),
      DropdownButtonFormField<int?>(
        key: ValueKey((title, value)),
        value: options.containsKey(value) ? value : null,
        isExpanded: true,
        menuMaxHeight: 320,
        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.fromLTRB(10, 12, 2, 12)),
        style: Look.plain,
        items: [
          const DropdownMenuItem(child: Text('–')),
          for (final MapEntry(key: one, value: words) in options.entries)
            DropdownMenuItem(
              value: one,
              child: Text(words, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
      ),
    ],
  );
}
