import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/farm_book.dart';
import '../../farm/groups.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/ear_tag.dart';
import '../look/look.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';
import '../words/problem_words.dart';
import 'animal_details.dart';

/// One tag that was typed on this page. It is in the list at once, and says when it could not be saved.
class TagRow {
  TagRow._(this.tag, this.details, {this.group, this.animal, this.groupBefore}) : isNew = animal == null;

  String tag;

  /// What it was typed with. Trying again uses the same.
  final AnimalDetails details;
  final String? group;

  /// False for an animal that was in the herd already and only went to another group.
  final bool isNew;

  /// Its ID in the herd. Null while a new animal is not saved.
  String? animal;
  final String? groupBefore;

  /// The tag that was typed by mistake.
  String? tagBefore;
  bool isSaved = false;
  Object? problem;
}

/// The tags that were typed on this page, the last one first, and everything that is saved for them.
///
/// A tag goes into the list first and is saved right after, one after the other. So the farmer can type
/// the next one at once, and a tag that could not be saved is not lost.
class TagList extends ChangeNotifier {
  TagList(this._book);

  final FarmBook _book;
  final rows = <TagRow>[];
  Future<void> _last = Future.value();
  bool _closed = false;

  Iterable<TagRow> get unsaved => rows.where((row) => !row.isSaved);

  /// Done when everything typed so far was saved or refused.
  Future<void> get finished => _last;

  /// Adds a new animal, or puts the [known] one in the group.
  Future<void> add(String tag, AnimalDetails details, {String? group, Animal? known}) {
    final row = TagRow._(tag, details, group: group, animal: known?.id, groupBefore: known?.group);
    rows.insert(0, row);
    return save(row);
  }

  Future<void> save(TagRow row) => _do(row, () async {
    if (row.isNew) {
      final added = await _book.addCattle([row.details.withTag(row.tag, group: row.group)]);
      row.animal = added.single;
    } else {
      await _book.sortInto(row.group, [row.animal!]);
    }
    row.isSaved = true;
  });

  /// The tag was typed wrong. The animal is taken back and added again, so nothing of the mistake is left.
  Future<void> change(TagRow row, String tag) => _do(row, () async {
    late final List<String> added;
    await _book.saveTogether((draft) async {
      await draft.undoAdding(row.animal!);
      added = await draft.addCattle([row.details.withTag(tag, group: row.group)]);
    });
    row
      ..animal = added.single
      ..tagBefore = row.tag
      ..tag = tag;
  });

  /// Takes a new animal out of the herd again, or puts a known one back where it was.
  Future<void> remove(TagRow row) => _do(row, () async {
    if (row.isSaved) {
      row.isNew ? await _book.undoAdding(row.animal!) : await _book.sortInto(row.groupBefore, [row.animal!]);
    }
    rows.remove(row);
  });

  Future<void> _do(TagRow row, Future<void> Function() work) {
    row.problem = null;
    notifyListeners();
    return _last = _last.then((_) async {
      try {
        await work();
      } catch (problem) {
        row.problem = problem;
      }
      if (!_closed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}

/// Stands above the list, with how many are in it.
class TagRowsHeading extends StatelessWidget {
  const TagRowsHeading(this.title, this.number, {super.key});

  final String title;
  final int number;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(Look.side, 8, Look.side, 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Expanded(child: Text(title, style: Look.heading)),
        Text('$number', style: Look.small),
      ],
    ),
  );
}

/// How a [TagRow] looks in the list.
class TagRowTile extends StatelessWidget {
  const TagRowTile(this.row, {super.key, required this.onTap});

  final TagRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final known = row.animal == null ? null : farm.animal(row.animal!);
    final problem = row.problem;
    return ListTile(
      leading: EarTag(tag: row.tag, colour: known?.colour ?? row.details.colour),
      title: Text(
        animalWords(known?.kind ?? row.details.kind, (known?.breed ?? row.details.breed)?.name ?? ''),
      ),
      subtitle: problem == null
          ? Text(_note(farm))
          : Text(problemWords(problem), style: Look.small.copyWith(color: Look.warning)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  String _note(Farm farm) {
    if (!row.isSaved) return tr('Saving');
    if (row.tagBefore != null) return tr('Changed from {tagBefore}', {'tagBefore': row.tagBefore});
    final group = row.group == null ? '' : groupTitle(farm.group(row.group!)?.name ?? '');
    if (!row.isNew) return tr('Now in {group}', {'group': group});
    return group.isEmpty ? tr('Added') : tr('Added to {group}', {'group': group});
  }
}
