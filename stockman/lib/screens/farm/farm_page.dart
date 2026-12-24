import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../farm_scope.dart';
import '../herd/add_cattle.dart';
import '../herd/herd_page.dart';
import '../herd/sort_cattle.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../people/profile_page.dart';
import '../together/question_cards.dart';
import '../together/what_changed.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import 'group_page.dart';

/// The first page: the land, the cattle, and the groups with the camps they stand in.
class FarmPage extends StatelessWidget {
  const FarmPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    return Scaffold(
      appBar: FarmHeader(
        'StockMan',
        line: false,
        actions: [
          const FindTagButton(),
          IconButton(
            tooltip: 'Your profile',
            icon: PersonSign(farm.personName(scope.book.me.person)),
            onPressed: () => openProfile(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          _FarmPhoto(farm),
          if (_is(farm, What.sample) == true) const _SampleStrip(),
          const QuestionCards(),
          const WhatChanged(),
          if (scope.can(Act.changeHerd)) _SetUp(farm),
          if (farm.cattle.isNotEmpty) _Kinds(farm.cattle),
          if (farm.groups.isNotEmpty) _Groups(farm),
        ],
      ),
    );
  }
}

/// What this farm has, such as its name.
Object? _is(Farm farm, String what) => farm.now(farm.all(Type.farm).first, what);

/// The land, with the name of the farm and how many cattle it has.
class _FarmPhoto extends StatelessWidget {
  const _FarmPhoto(this.farm);

  final Farm farm;

  @override
  Widget build(BuildContext context) {
    final cattle = farm.cattle.length, groups = farm.groups.length;
    const white = TextStyle(color: Colors.white);
    return Container(
      height: cattle == 0 ? 230 : 272,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/sample_farm.jpg'),
          fit: BoxFit.cover,
          alignment: Alignment(0, 0.24),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(Look.side, 0, Look.side, 14),
        // Darker at the bottom, so that the name can be read on any photo.
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment(0, -0.2),
            end: Alignment.bottomCenter,
            colors: [Color(0x00141A0D), Color(0xCC141A0D)],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              _is(farm, What.name) as String? ?? '',
              style: Look.sheetTitle.merge(white).copyWith(fontSize: 25, height: 1.1),
            ),
            Text(
              [
                cattle == 0 ? 'No cattle yet' : cattleWords(cattle),
                if (groups > 0) groupWords(groups),
              ].join(', '),
              style: Look.plain.merge(white),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleStrip extends StatelessWidget {
  const _SampleStrip();

  @override
  Widget build(BuildContext context) => Container(
    color: Look.tint,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 9),
    child: Text(
      'Sample farm, nothing here is real',
      textAlign: TextAlign.center,
      style: Look.strong.copyWith(fontSize: 15.5, color: Look.main),
    ),
  );
}

/// The next step on a farm without cattle, or with cattle but no groups yet.
class _SetUp extends StatelessWidget {
  const _SetUp(this.farm);

  final Farm farm;

  /// An open circle: this step is still to do.
  static const _toDo = Icon(Icons.circle_outlined, color: Look.quiet, size: 27);

  @override
  Widget build(BuildContext context) {
    if (farm.cattle.isNotEmpty && farm.groups.isNotEmpty) return const SizedBox.shrink();
    final empty = farm.cattle.isEmpty;
    return Column(
      children: [
        const PartHeading('Set up the farm'),
        ListTile(
          leading: _toDo,
          title: Text(empty ? 'Add your cattle' : 'Add more cattle'),
          subtitle: Text(empty ? 'Type the tags' : '${farm.cattle.length} in the herd'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openAddCattle(context),
        ),
        if (!empty)
          ListTile(
            leading: _toDo,
            title: const Text('Put them in groups'),
            subtitle: const Text('If you work with groups'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openSortCattle(context),
          ),
      ],
    );
  }
}

/// How many cows, heifers, bulls, steers and calves there are.
class _Kinds extends StatelessWidget {
  const _Kinds(this.cattle);

  final List<Animal> cattle;

  static const _names = {
    'cow': 'Cows',
    'heifer': 'Heifers',
    'bull': 'Bulls',
    'steer': 'Steers',
    'calf': 'Calves',
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(6, 12, 6, 0),
    child: Row(
      children: [
        for (final MapEntry(key: kind, value: name) in _names.entries)
          Expanded(
            child: Column(
              children: [
                Text(
                  '${cattle.where((animal) => animal.kind == kind).length}',
                  style: Look.heading.copyWith(fontSize: 22, height: 1.2),
                ),
                // Five names beside each other, so on a small phone they are made a little smaller.
                FittedBox(child: Text(name, style: Look.small.copyWith(fontSize: 14))),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Groups extends StatelessWidget {
  const _Groups(this.farm);

  final Farm farm;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const PartHeading('Groups and camps'),
      Padding(
        padding: const EdgeInsets.fromLTRB(Look.boxSide, 12, Look.boxSide, 0),
        child: BoxGrid(
          inRow: 2,
          children: [
            for (final group in farm.groups)
              BoxButton(
                groupTitle(group.name),
                lines: [
                  Text(cattleWords(group.cattle.length), style: Look.small),
                  CampName(farm.campName(group.camp)),
                ],
                onTap: () => openGroup(context, group.id),
              ),
          ],
        ),
      ),
    ],
  );
}
