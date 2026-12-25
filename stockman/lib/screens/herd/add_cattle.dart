import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/groups.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm/pick_groups.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../look/ear_tag.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../look/number_pad.dart';
import '../look/popup.dart';
import '../words/group_words.dart';
import 'animal_details.dart';
import 'tag_list.dart';
import 'typed_tag.dart';

export 'unknown_tag.dart';

/// Adds cattle, tag after tag. With a [groupId] they go into that group, and so does an animal of the
/// herd whose tag is typed.
Future<void> openAddCattle(BuildContext context, {String? groupId}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AddCattlePage(groupId: groupId)));

class AddCattlePage extends StatefulWidget {
  const AddCattlePage({super.key, this.groupId});

  final String? groupId;

  @override
  State<AddCattlePage> createState() => _AddCattlePageState();
}

class _AddCattlePageState extends State<AddCattlePage> {
  final _typed = ValueNotifier('');
  final _scroll = ScrollController();
  final _hint = GlobalKey();
  late final TagList _list = TagList(FarmScope.of(context).book)..addListener(() => setState(() {}));
  late String? _group = widget.groupId;
  var _details = const AnimalDetails();

  /// The row whose tag was typed wrong, while the right one is typed.
  TagRow? _again;

  @override
  void initState() {
    super.initState();
    // The big tag comes back into view as soon as someone types.
    _typed.addListener(() {
      if (_scroll.hasClients && _scroll.offset > 0) _scroll.jumpTo(0);
      WidgetsBinding.instance.addPostFrameCallback((_) => _showWarning());
    });
  }

  @override
  void dispose() {
    _list.dispose();
    _typed.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// On a small phone the line below the tag can be behind the keys. A warning must be seen.
  void _showWarning() {
    final line = _hint.currentContext;
    if (line == null || !_read().warns) return;
    Scrollable.ensureVisible(line, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
  }

  TypedTag _read() {
    final farm = FarmScope.of(context).farm;
    return TypedTag.read(
      farm,
      _typed.value,
      kind: _details.kind,
      group: _group,
      again: _again == null ? null : farm.animal(_again!.animal!),
      waiting: _list.unsaved.map((row) => row.tag),
    );
  }

  /// Takes what is on the pad at this moment and empties the pad, so that the next number can come at once.
  void _take() {
    // Read again here. Another key may have come after the button was drawn.
    final tag = _typed.value, read = _read(), again = _again;
    if (!read.isFine) return;
    _again = null;
    if (again != null) {
      _list.change(again, tag);
    } else {
      _list.add(tag, _details, group: _group, known: read.known);
    }
    _typed.value = '';
  }

  Future<void> _openRow(TagRow row) async {
    final group = row.group == null ? '' : _groupName(row.group!);
    final act = await showSheet<Future<void>? Function()>(
      context,
      title: row.tag,
      builder: (sheet) {
        void close(Future<void>? Function() act) => Navigator.of(sheet).pop(act);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            row.isSaved
                ? FilledButton(
                    onPressed: () => close(() => _typeAgain(row)),
                    child: Text(tr('Type the tag again')),
                  )
                : FilledButton(onPressed: () => close(() => _list.save(row)), child: Text(tr('Try again'))),
            TextButton(
              onPressed: () => close(() => _list.remove(row)),
              style: TextButton.styleFrom(foregroundColor: Look.warning),
              child: Text(row.isNew ? tr('Remove it') : tr('Take it out of {group}', {'group': group})),
            ),
            TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Close'))),
          ],
        );
      },
    );
    await act?.call();
  }

  Future<void>? _typeAgain(TagRow row) {
    _typed.value = row.tag;
    if (row.isNew) {
      setState(() => _again = row);
      return null;
    }
    // This animal is in the herd with the right tag. Only the wrong one was put in the group.
    return _list.remove(row);
  }

  /// Another group, or other details for new animals.
  Future<void> _change() => showSheet(
    context,
    title: tr('Into which group?'),
    builder: (sheet) => StatefulBuilder(
      builder: (_, redraw) {
        void change(VoidCallback what) {
          setState(what);
          redraw(() {});
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Choices(
              {for (final group in FarmScope.of(context).farm.groups) group.id: groupTitle(group.name)},
              small: campsUnder(FarmScope.of(context).farm),
              inRow: 3,
              picked: _group,
              onPicked: (group) => change(() => _group = group),
            ),
            const SizedBox(height: 14),
            Text(tr('A new number becomes'), style: Look.small),
            const SizedBox(height: 8),
            DetailsForm(_details, onChanged: (details) => change(() => _details = details)),
            FilledButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Done'))),
          ],
        );
      },
    ),
  );

  /// Nothing that was typed is lost by going back. First it is saved, or the farmer decides.
  Future<void> _back() async {
    if (_again != null) {
      _typed.value = '';
      return setState(() => _again = null);
    }
    await _list.finished;
    if (!mounted) return;
    if (_list.unsaved.isEmpty) return Navigator.of(context).pop();
    final tags = _list.unsaved.map((row) => row.tag).join(', ');
    final leave = await showSheet<bool>(
      context,
      title: tr(_list.unsaved.length == 1 ? '{tags} is not saved' : '{tags} are not saved', {'tags': tags}),
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          FilledButton(onPressed: () => Navigator.of(sheet).pop(false), child: Text(tr('Keep recording'))),
          TextButton(
            onPressed: () => Navigator.of(sheet).pop(true),
            style: TextButton.styleFrom(foregroundColor: Look.warning),
            child: Text(tr('Close without saving')),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  String _groupName(String id) => groupTitle(FarmScope.of(context).farm.group(id)?.name ?? '');

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), group = _group, again = _again;
    final count = group == null
        ? tr('{n} added', {'n': _list.rows.length})
        : tr('{n} left', {'n': scope.farm.withoutGroup.length});
    return PopScope(
      canPop: again == null && _list.unsaved.isEmpty,
      onPopInvokedWithResult: (popped, _) => popped ? null : _back(),
      child: Scaffold(
        appBar: FarmHeader(
          again != null
              ? tr('Not {tag}', {'tag': again.tag})
              : (group == null ? tr('Add cattle') : _groupName(group)),
          actions: [
            Center(child: Text(count, style: Look.small)),
            const SizedBox(width: 10),
          ],
        ),
        body: ListenableBuilder(
          listenable: _typed,
          builder: (context, _) {
            final read = _read(), mayAdd = scope.can(Act.changeHerd);
            return Column(
              children: [
                Expanded(child: _page(read)),
                const DoubleLine(),
                NumberPad.tag(
                  typed: _typed,
                  button: FilledButton(
                    onPressed: read.isFine && mayAdd ? _take : null,
                    child: Text(
                      mayAdd ? read.button : tr('You can\'t add cattle on this farm'),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The tag as it is typed with what goes with it, and below that everything that was typed before.
  Widget _page(TypedTag read) {
    final rows = _list.rows, again = _again;
    final colour = read.known?.colour ?? again?.details.colour ?? _details.colour;
    final alone = again == null && _group == null;
    return ListView(
      controller: _scroll,
      padding: EdgeInsets.zero,
      children: [
        if (again != null)
          _Strip(again.details.words)
        else if (_group != null)
          _Strip(
            tr('Into {group}', {'group': _groupName(_group!)}),
            small: tr('New ones: {words}', {'words': _details.words}),
            onChange: _change,
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Look.boxSide, 14, Look.boxSide, 6),
          child: alone ? _tagWithDetails(colour) : Center(child: _bigTag(colour)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Look.side),
          child: Text(
            key: _hint,
            read.hint,
            textAlign: TextAlign.center,
            style: read.warns ? Look.strong.copyWith(color: Look.warning) : Look.small,
          ),
        ),
        const SizedBox(height: 10),
        if (rows.isNotEmpty) TagRowsHeading(_group == null ? tr('Added') : tr('Put in'), rows.length),
        for (final row in rows) TagRowTile(row, key: ObjectKey(row), onTap: () => _openRow(row)),
      ],
    );
  }

  Widget _bigTag(String colour) => _typed.value.isEmpty
      ? BlankTag(colour: colour, width: 116)
      // As large as the empty one, also with large letters. Else the page jumps at the first key.
      : MediaQuery.withNoTextScaling(
          child: EarTag(tag: _typed.value, colour: colour, width: 116),
        );

  Widget _tagWithDetails(String colour) {
    void change(AnimalDetails details) => setState(() => _details = details);
    return Column(
      children: [
        Row(
          children: [
            _bigTag(colour),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PickBreedButton(_details, title: tr('Breed'), onChanged: change),
                  const SizedBox(height: 8),
                  PickTagColour(_details, onChanged: change),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PickKind(_details, onChanged: change),
      ],
    );
  }
}

/// The green line under the header that says what the typed tags are for.
class _Strip extends StatelessWidget {
  const _Strip(this.words, {this.small, this.onChange});

  final String words;
  final String? small;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) => Material(
    color: Look.tint,
    child: InkWell(
      onTap: onChange,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: Look.side, vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(words, style: Look.strong),
                  if (small != null) Text(small!, style: Look.small),
                ],
              ),
            ),
            if (onChange != null)
              Text(tr('Change'), style: Look.strong.copyWith(decoration: TextDecoration.underline)),
          ],
        ),
      ),
    ),
  );
}
