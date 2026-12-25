import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../farm/group_page.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/page_bar.dart';
import '../look/popup.dart';
import 'add_cattle.dart';
import 'from_list/choose_file.dart';
import 'herd_filter.dart';
import 'herd_list.dart';
import 'in_and_out/birth.dart';
import 'in_and_out/buy.dart';
import 'sort_cattle.dart';

/// Looks for a tag in the whole herd, from any page.
Future<void> openFindTag(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FindTagPage()));

/// The herd with only the cattle of one group. The farmer can take that filter off again.
Future<void> openHerdOfGroup(BuildContext context, String groupId) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => HerdPage(groupId: groupId)));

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
class HerdPage extends StatefulWidget {
  const HerdPage({super.key, this.groupId, this.scroll});

  /// Starts with only this group.
  final String? groupId;

  /// Given by the main pages, which float [AddCattleButton] over this one themselves. Only there does what was
  /// just saved, with its Undo, come to stand above that button.
  final ScrollController? scroll;

  @override
  State<HerdPage> createState() => _HerdPageState();
}

class _HerdPageState extends State<HerdPage> {
  late final _view = HerdView(groupId: widget.groupId)..addListener(_toTop);
  late final _scroll = widget.scroll ?? ScrollController();

  /// Another order or filter starts at the first animal again.
  void _toTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  void dispose() {
    _view.dispose();
    if (widget.scroll == null) _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mayChange = FarmScope.of(context).can(Act.changeHerd);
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
      body: ListenableBuilder(listenable: _view, builder: (context, _) => _list(context, mayChange)),
      floatingActionButton: widget.scroll == null ? AddCattleButton(_scroll) : null,
      // Opened for one group, it lies on top of the pages below and needs their buttons itself.
      bottomNavigationBar: widget.groupId == null ? null : const PageBar(at: MainPage.herd),
    );
  }

  Widget _list(BuildContext context, bool mayChange) {
    final scope = FarmScope.of(context), farm = scope.farm;
    final cattle = _view.cattleOf(farm, scope.book.today), alone = farm.withoutGroup.length;
    return Column(
      children: [
        _Count(_view, shown: cattle.length),
        if (_view.filtered) FilterLabels(_view),
        Expanded(
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              if (alone > 0 && mayChange && !_view.filtered) SliverToBoxAdapter(child: _WithoutGroup(alone)),
              PinnedHeaderSliver(
                child: HerdHeadings(sortedBy: _view.column, turned: _view.turned, onSort: _view.sortBy),
              ),
              if (cattle.isEmpty)
                const SliverToBoxAdapter(child: _Nothing('No cattle here'))
              else
                SliverList.builder(
                  itemCount: cattle.length,
                  itemBuilder: (context, index) => HerdRow(cattle[index]),
                ),
              // The last row can come out from behind the button.
              const SliverToBoxAdapter(child: SizedBox(height: 84)),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _openGroupsAndCamps(BuildContext context) => _openChoice(context, 'Groups and camps', [
    ('New group', Icons.grid_view, openNewGroup),
    ('New camp', Icons.place_outlined, openNewCamp),
    if (FarmScope.of(context).farm.camps.isNotEmpty) ('Change a camp', Icons.edit_outlined, openChangeCamp),
  ]);
}

/// A sheet with a few things to do, each with its sign. A tap closes the sheet and opens that page.
Future<void> _openChoice(
  BuildContext context,
  String title,
  List<(String, IconData, Future<void> Function(BuildContext context))> choices,
) => showSheet(
  context,
  title: title,
  builder: (sheet) => Column(
    children: [
      for (final (name, sign, open) in choices)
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
          final typed = _typed.text.trim();
          // A keyboard starts with small letters, and b-04 must find B-04.
          final found = {...farm.find(typed), ...farm.find(typed.toUpperCase())}.toList();
          if (found.isEmpty) return _Nothing('No $typed here');
          return ListView.builder(
            itemCount: found.length,
            itemBuilder: (context, index) => HerdRow(
              found[index],
              was: farm.foundBy(found[index], typed) ?? farm.foundBy(found[index], typed.toUpperCase()),
            ),
          );
        },
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  const _Nothing(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(20),
    child: Text(words, style: Look.plain.copyWith(color: Look.quiet)),
  );
}

/// Floats over the list. It shrinks to a plus when the farmer scrolls down, so that it covers less.
class AddCattleButton extends StatelessWidget {
  const AddCattleButton(this.scroll, {super.key});

  final ScrollController scroll;

  Future<void> _askHow(BuildContext context) => _openChoice(context, 'Add cattle', [
    for (final (name, sign, open) in const [
      ('Type the tags', Icons.keyboard_outlined, openAddCattle),
      ('From an Excel list', Icons.table_chart_outlined, openChooseFile),
      ('Born here', Icons.add_circle_outline, openBirth),
      ('Bought', Icons.download_outlined, openBuy),
    ])
      (name, sign, (context) => _thenToTop(context, open)),
  ]);

  /// Goes to the top of the list once there are more cattle. How many still have no group stands there.
  Future<void> _thenToTop(BuildContext context, Future<void> Function(BuildContext context) open) async {
    final book = FarmScope.of(context).book, before = book.farm.cattle.length;
    await open(context);
    if (book.farm.cattle.length > before && scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => !FarmScope.of(context).can(Act.changeHerd)
      ? const SizedBox.shrink()
      : ListenableBuilder(
          listenable: scroll,
          builder: (context, _) => FloatingActionButton.extended(
            tooltip: 'Add cattle',
            heroTag: null,
            isExtended: !scroll.hasClients || scroll.offset < 40,
            onPressed: () => _askHow(context),
            icon: const Icon(Icons.add),
            label: const Text('Add cattle'),
          ),
        );
}

/// How many cattle the list shows, and the button that opens the filter.
class _Count extends StatelessWidget {
  const _Count(this.view, {required this.shown});

  final HerdView view;
  final int shown;

  /// 7 of 100 cattle. Those that left the herd are no part of it.
  String _ofAll(int herd) {
    if (view.gone) return shown == 1 ? ' animal' : ' cattle';
    return '${view.filtered ? ' of $herd' : ''} ${herd == 1 ? 'animal' : 'cattle'}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.only(left: Look.side, right: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$shown', style: Look.heading),
                  TextSpan(text: _ofAll(FarmScope.of(context).farm.cattle.length)),
                ],
              ),
              style: Look.plain,
            ),
          ),
          FilterButton(view),
        ],
      ),
    );
  }
}

/// The line on top of the list while some cattle still have to be sorted.
class _WithoutGroup extends StatelessWidget {
  const _WithoutGroup(this.cattle);

  final int cattle;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.only(left: Look.side, right: 8),
    title: Text('$cattle without a group', style: Look.heading.copyWith(fontSize: 18)),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Put in a group', style: Look.strong.copyWith(color: Look.main)),
        const SizedBox(width: 6),
        const Icon(Icons.chevron_right),
      ],
    ),
    onTap: () => openSortCattle(context),
  );
}
