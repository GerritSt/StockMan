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
      cattle = [
        for (final animal in farm.cattle)
          if (animal.group == id) animal,
      ];

  final String id, name;
  final String? camp;
  final List<Animal> cattle;
}

extension Groups on Farm {
  List<Group> get groups => worked(
    'groups',
    () => [for (final id in all(Type.group)) Group(this, id)]..sort((a, b) => a.name.compareTo(b.name)),
  );

  Group? group(String id) => groups.where((group) => group.id == id).firstOrNull;

  Iterable<String> get camps => all(Type.camp);
  String campName(String? camp) => camp == null ? '' : now(camp, What.name) as String? ?? '';
}

extension GroupActions on FarmBook {
  /// Gives the ID of the new camp.
  Future<String> addCamp(String name) async => (await _add(Type.camp, name)).about.single;

  /// Gives the ID of the new group.
  Future<String> addGroup(String name, {String? camp}) async =>
      (await _add(Type.group, name, camp: camp)).about.single;

  Future<Record> _add(String type, String name, {String? camp}) => save(Act.changeHerd, (farm) {
    if (name.trim().isEmpty) throw FarmProblem.empty;
    final id = newId();
    return Entry(
      '$type-added',
      about: [id],
      changes: [
        Change(id, What.type, type),
        Change(id, What.name, name.trim()),
        if (camp != null) Change(id, What.camp, camp),
      ],
    );
  });
}
