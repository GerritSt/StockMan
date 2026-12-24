import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../farm/group_page.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/group_words.dart';
import 'add_cattle.dart';
import 'animal_card.dart';
import 'sort_cattle.dart';

/// Looks for a tag in the whole herd, from any page.
Future<void> openFindTag(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FindTagPage()));

/// The sign in a header that opens it.
class FindTagButton extends StatelessWidget {
  const FindTagButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Find a tag number',
    icon: const Icon(Icons.search),
    onPressed: () => openFindTag(context),
  );
}

/// The whole herd in one list.
class HerdPage extends StatelessWidget {
  const HerdPage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final cattle = farm.cattle, mayChange = scope.can(Act.changeHerd);
    final alone = cattle.where((animal) => animal.group == null).length;
    return Scaffold(
      appBar: FarmHeader(
        'Herd',
        actions: [
          const FindTagButton(),
          if (mayChange)
            IconButton(
              tooltip: 'Groups and camps',
              icon: const Icon(Icons.more_vert),
              onPressed: () => _openGroupsAndCamps(context),
            ),
        ],
      ),
      body: Column(
        children: [
          _Count(cattle.length),
          if (alone > 0 && mayChange)
            ListTile(
              contentPadding: const EdgeInsets.only(left: Look.side, right: 8),
              title: Text('$alone without a group', style: Look.heading.copyWith(fontSize: 18)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Put in a group', style: Look.strong.copyWith(color: Look.main)),
                  const SizedBox(width: 6),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: () => openSortCattle(context),
            ),
          const _ColumnNames(),
          Expanded(child: _HerdList(cattle)),
        ],
      ),
      floatingActionButton: mayChange
          ? FloatingActionButton.extended(
              onPressed: () => openAddCattle(context),
              icon: const Icon(Icons.add),
              label: const Text('Add cattle'),
            )
          : null,
    );
  }

  Future<void> _openGroupsAndCamps(BuildContext context) => showSheet(
    context,
    title: 'Groups and camps',
    builder: (sheet) => Column(
      children: [
        for (final (name, sign, open) in [
          ('New group', Icons.grid_view, openNewGroup),
          ('New camp', Icons.place_outlined, openNewCamp),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            horizontalTitleGap: 16,
            leading: Icon(sign),
            title: Text(name, style: Look.strong.copyWith(fontSize: 18)),
            onTap: () {
              Navigator.of(sheet).pop();
              open(context);
            },
          ),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Close')),
      ],
    ),
  );
}

/// The herd while someone types a tag number. The exact tag comes first.
class FindTagPage extends StatefulWidget {
  const FindTagPage({super.key});

  @override
  State<FindTagPage> createState() => _FindTagPageState();
}

class _FindTagPageState extends State<FindTagPage> {
  final _typed = TextEditingController();

  @override
  void dispose() {
    _typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    return Scaffold(
      appBar: FindHeader(typed: _typed, onClose: () => Navigator.of(context).pop()),
      body: ListenableBuilder(
        listenable: _typed,
        builder: (context, _) {
          final found = farm.find(_typed.text);
          if (found.isNotEmpty) return _HerdList(found);
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Text('No ${_typed.text.trim()} here', style: Look.plain.copyWith(color: Look.quiet)),
          );
        },
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.cattle);

  final int cattle;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    constraints: const BoxConstraints(minHeight: 48),
    alignment: Alignment.centerLeft,
    padding: const EdgeInsets.symmetric(horizontal: Look.side),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$cattle', style: Look.heading),
          TextSpan(text: cattle == 1 ? ' animal' : ' cattle'),
        ],
      ),
      style: Look.plain,
    ),
  );
}

class _HerdList extends StatelessWidget {
  const _HerdList(this.cattle);

  final List<Animal> cattle;

  @override
  Widget build(BuildContext context) => ListView.builder(
    // The last row can come out from behind the button.
    padding: const EdgeInsets.only(bottom: 84),
    itemCount: cattle.length,
    itemBuilder: (context, index) => _HerdRow(cattle[index]),
  );
}

class _ColumnNames extends StatelessWidget {
  const _ColumnNames();

  @override
  Widget build(BuildContext context) => _Columns(
    height: 46,
    tag: Text('Tag', style: Look.strong),
    others: [
      for (final name in ['Kind', 'Group'])
        Text(name, style: Look.strong.copyWith(fontSize: 15, color: Look.quiet)),
    ],
  );
}

class _HerdRow extends StatelessWidget {
  const _HerdRow(this.animal);

  final Animal animal;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final group = animal.group == null ? null : farm.group(animal.group!);
    return InkWell(
      onTap: () => openAnimal(context, animal.id),
      child: _Columns(
        height: 58,
        tag: EarTag(tag: animal.tag, colour: animal.colour),
        others: [
          Text(_upper(animal.kind), style: Look.strong),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(group == null ? '–' : groupTitle(group.name), style: Look.strong, maxLines: 1),
              if (group != null) CampName(farm.campName(group.camp)),
            ],
          ),
        ],
      ),
    );
  }

  String _upper(String kind) => kind.isEmpty ? 'Animal' : kind[0].toUpperCase() + kind.substring(1);
}

/// One line of the herd book: the tag, the red line, and the other columns.
class _Columns extends StatelessWidget {
  const _Columns({required this.height, required this.tag, required this.others});

  final double height;
  final Widget tag;
  final List<Widget> others;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: height),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          Container(
            width: Look.tagColumn,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 5),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Look.tagLine)),
            ),
            child: tag,
          ),
          for (final column in others) Expanded(child: Center(child: column)),
        ],
      ),
    ),
  );
}
