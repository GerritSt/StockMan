import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import 'animal_card.dart';

/// The whole herd in one list.
class HerdPage extends StatelessWidget {
  const HerdPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cattle = FarmScope.of(context).farm.cattle;
    return Scaffold(
      appBar: const FarmHeader('Herd'),
      body: ListView.builder(
        itemCount: cattle.length,
        itemBuilder: (context, index) => ListTile(
          title: EarTag(tag: cattle[index].tag, colour: cattle[index].colour),
          trailing: Text(cattle[index].kind),
          onTap: () => openAnimal(context, cattle[index].id),
        ),
      ),
    );
  }
}
