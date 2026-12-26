import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../people/ask_name.dart';
import '../people/medicine_page.dart';
import '../people/people_page.dart';
import '../photos/farm_photo.dart';
import '../words/photo_words.dart';
import '../words/profile_words.dart';

/// What belongs to the farm and not to one person. Who can't change its name and photo doesn't see those lines.
Future<void> openFarmSettings(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _FarmSettings()));

class _FarmSettings extends StatelessWidget {
  const _FarmSettings();

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    return Scaffold(
      appBar: FarmHeader(farm.farmName),
      body: ListView(
        children: [
          if (scope.can(Act.changeHerd)) ...[
            _Row(
              tr('Name of the farm'),
              value: farm.farmName,
              onTap: () => askName(
                context,
                title: tr('Name of the farm'),
                now: farm.farmName,
                save: scope.book.renameFarm,
              ),
            ),
            _Row(
              photoOfFarmWords,
              below: farm.farmPhoto == null ? tr('Add your own') : tr('Your own photo'),
              onTap: () => openFarmPhoto(context),
            ),
          ],
          _Row(
            tr('People on the farm'),
            below: youAre(scope.book.profile),
            value: '${farm.people.length}',
            onTap: () => openPeople(context),
          ),
          _Row(
            tr('Medicine we use'),
            below: switch (medicineOf(farm).values.fold(0, (sum, products) => sum + products.length)) {
              0 => tr('None yet'),
              1 => tr('1 product you used before'),
              final products => tr('{products} products you used before', {'products': products}),
            },
            onTap: () => openMedicine(context),
          ),
        ],
      ),
    );
  }
}

/// One line: what it is, with a small line [below] or a short [value] at the end.
class _Row extends StatelessWidget {
  const _Row(this.title, {this.below, this.value, required this.onTap});

  final String title;
  final String? below, value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.fromLTRB(Look.side, 6, 8, 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Look.heading.copyWith(fontSize: 18)),
                if (below != null) Text(below!, style: Look.small),
              ],
            ),
          ),
          if (value != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Text(
                value!,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Look.plain.copyWith(color: Look.quiet),
              ),
            ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Look.quiet),
        ],
      ),
    ),
  );
}
