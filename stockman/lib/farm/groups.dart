import 'cattle.dart';
import 'farm.dart';
import 'farm_book.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// A lasting set of cattle. The whole group stands in one camp, or in none that is known.
class Group {
  Group(Farm farm, this.id)
    : name = farm.now(id, What.name) as String? ?? '',
      camp = farm.now(id, What.camp) as String?,
      since = farm.changes(id, What.camp).lastOrNull?.record.on,
      cattle = [
        for (final animal in farm.cattle)
          if (animal.group == id) animal,
      ];

  /// The name is only a number for most groups: 1, 2 and so on.
  final String id, name;
  final String? camp;

  /// The day it came to this camp.
  final Day? since;
  final List<Animal> cattle;
}

extension Groups on Farm {
  /// In the order of their numbers, so 2 comes before 10.
  List<Group> get groups => worked(
    'groups',
    () => [for (final id in all(Type.group)) Group(this, id)]..sort((a, b) => compareTags(a.name, b.name)),
  );

  Group? group(String id) => groups.where((group) => group.id == id).firstOrNull;

  /// The first number that no group has yet.
  String get nextGroupName {
    var number = 1;
    while (_nameInUse(Type.group, '$number')) {
      number++;
    }
    return '$number';
  }

  /// The IDs of the camps, in the order of their names.
  List<String> get camps => all(Type.camp).toList()..sort((a, b) => campName(a).compareTo(campName(b)));

  String campName(String? camp) => camp == null ? '' : now(camp, What.name) as String? ?? '';

  /// The group and the camp an animal was in when [record] was saved.
  ({String? group, String? camp}) placeThen(Record record, String animal) {
    final group = then(record, animal, What.group) as String?;
    return (group: group, camp: group == null ? null : then(record, group, What.camp) as String?);
  }

  bool _nameInUse(String type, String name, {String? except}) =>
      all(type).any((id) => id != except && now(id, What.name) == name);
}

extension GroupActions on FarmBook {
  /// Gives the ID of the new camp.
  Future<String> addCamp(String name) async => (await _add(Type.camp, name)).about.single;

  /// Gives the ID of the new group.
  Future<String> addGroup(String name, {String? camp}) async =>
      (await _add(Type.group, name, camp: camp)).about.single;

  Future<Record> _add(String type, String name, {String? camp}) => save(Act.changeHerd, (farm) {
    final id = newId();
    return Entry('$type-added', about: [id], changes: _new(farm, id, type, name, camp));
  });

  List<Change> _new(Farm farm, String id, String type, String name, String? camp) {
    _checkName(farm, type, name);
    if (camp != null && !farm.has(camp)) throw FarmProblem.gone;
    return [
      Change(id, What.type, type),
      Change(id, What.name, name.trim()),
      if (camp != null) Change(id, What.camp, camp),
    ];
  }

  void _checkName(Farm farm, String type, String name, {String? except}) {
    if (name.trim().isEmpty) throw FarmProblem.empty;
    if (farm._nameInUse(type, name.trim(), except: except)) throw FarmProblem.nameInUse;
  }

  Future<void> renameCamp(String camp, String name) => _rename(Type.camp, camp, name);
  Future<void> renameGroup(String group, String name) => _rename(Type.group, group, name);

  Future<void> _rename(String type, String id, String name) => save(Act.changeHerd, (farm) {
    if (!farm.has(id)) throw FarmProblem.gone;
    _checkName(farm, type, name, except: id);
    return Entry('$type-renamed', about: [id], changes: [Change(id, What.name, name.trim())]);
  });

  /// Moves a whole group. Its cattle come along, because only a group has a camp.
  ///
  /// Those that [stay] behind go to another group in the same go: the existing group [stayIn], or a new
  /// one called [stayInNew], which stands in the camp that the others leave.
  Future<Record> moveGroup(
    String group, {
    required String camp,
    List<String> stay = const [],
    String? stayIn,
    String? stayInNew,
    Day? on,
  }) => save(Act.changeHerd, (farm) {
    if (![group, camp, ...stay, ?stayIn].every(farm.has)) throw FarmProblem.gone;
    if (stay.isNotEmpty && (stayIn == null) == (stayInNew == null)) throw FarmProblem.empty;
    final added = stay.isEmpty || stayInNew == null ? null : newId();
    final other = stayIn ?? added;
    return Entry(
      'group-moved',
      on: on,
      about: [
        group,
        camp,
        if (stay.isNotEmpty) ...[other!, ...stay],
      ],
      changes: [
        if (added != null) ..._new(farm, added, Type.group, stayInNew!, farm.group(group)!.camp),
        for (final animal in stay) Change(animal, What.group, other),
        Change(group, What.camp, camp),
      ],
    );
  });

  /// Only a group without cattle can go. Its name stays in the history.
  Future<void> removeGroup(String group) =>
      _remove(Type.group, group, (farm) => farm.group(group)!.cattle.isEmpty);

  /// Only a camp without groups can go.
  Future<void> removeCamp(String camp) =>
      _remove(Type.camp, camp, (farm) => farm.groups.every((group) => group.camp != camp));

  Future<void> _remove(String type, String id, bool Function(Farm farm) empty) =>
      save(Act.changeHerd, (farm) {
        if (!farm.has(id)) throw FarmProblem.gone;
        if (!empty(farm)) throw FarmProblem.notEmpty;
        return Entry('$type-removed', about: [id], changes: [Change(id, What.left, 'removed')]);
      });
}
