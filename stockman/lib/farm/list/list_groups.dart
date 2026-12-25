import '../farm.dart';
import '../farm_book.dart';
import '../groups.dart';
import '../record.dart';

extension GroupsByName on Farm {
  /// The group that a list means with this name. Group 2, Groep 2 and Trop 2 are the group with the name 2.
  Group? groupNamed(String name) => groups.where((group) => _plain(group.name) == _plain(name)).firstOrNull;
}

/// The name that a group gets, without the word Group before a number.
String groupNameOf(String written) =>
    RegExp(r'^(?:group|groep|trop)\s*(\d+)$', caseSensitive: false).firstMatch(written.trim())?[1] ??
    written.trim();

/// Finds the group with the name that stands in the list, or makes it.
class ListGroups {
  ListGroups(Farm farm, this._newId)
    : _byName = {for (final group in farm.groups) _plain(group.name): group.id};

  final NewId _newId;
  final Map<String, String> _byName;
  final made = <Change>[];

  String? idOf(String name) => name.isEmpty
      ? null
      : _byName.putIfAbsent(_plain(name), () {
          final id = _newId();
          made.addAll([Change(id, What.type, Type.group), Change(id, What.name, groupNameOf(name))]);
          return id;
        });
}

String _plain(String name) => groupNameOf(name).toLowerCase();
