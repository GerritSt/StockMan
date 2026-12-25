import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/herd_page.dart';
import '../look/choices.dart';
import '../look/header.dart';
import '../look/land_photo.dart';
import '../look/look.dart';
import '../people/profile_page.dart';
import '../together/camp_of.dart';
import '../together/what_changed.dart';
import '../words/count_words.dart';
import '../words/group_words.dart';
import 'group_page.dart';
import 'set_up.dart';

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
            tooltip: tr('Your profile'),
            icon: PersonSign(farm.personName(scope.book.me.person)),
            onPressed: () => openProfile(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          const WhatChanged(),
          LandPhoto(
            title: farm.farmName,
            line: _count(farm),
            // The farm's own page shows more of the land than a page with a photo on top.
            height: farm.cattle.isEmpty ? 230 : 272,
          ),
          if (farm.isSample) const _SampleStrip(),
          const SetUp(),
          if (farm.cattle.isNotEmpty) _Kinds(farm.cattle),
          if (farm.groups.isNotEmpty) _Groups(farm),
        ],
      ),
    );
  }

  static String _count(Farm farm) => [
    farm.cattle.isEmpty ? tr('No cattle yet') : cattleWords(farm.cattle.length),
    if (farm.groups.isNotEmpty) groupWords(farm.groups.length),
  ].join(', ');
}

class _SampleStrip extends StatelessWidget {
  const _SampleStrip();

  @override
  Widget build(BuildContext context) => Container(
    color: Look.tint,
    alignment: Alignment.center,
    padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 9),
    child: Text(
      tr('Sample farm, nothing here is real'),
      textAlign: TextAlign.center,
      style: Look.strong.copyWith(fontSize: 15.5, color: Look.main),
    ),
  );
}

/// How many cows, heifers, bulls, steers and calves there are.
class _Kinds extends StatelessWidget {
  const _Kinds(this.cattle);

  final List<Animal> cattle;

  static Map<String, String> get _names => {
    'cow': tr('Cows'),
    'heifer': tr('Heifers'),
    'bull': tr('Bulls'),
    'steer': tr('Steers'),
    'calf': tr('Calves'),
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
      PartHeading(tr('Groups and camps')),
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
                  CampOf(group),
                ],
                onTap: () => openGroup(context, group.id),
              ),
          ],
        ),
      ),
    ],
  );
}
