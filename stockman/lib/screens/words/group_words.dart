import '../../words/words.dart';

final _number = RegExp(r'^\d+$');

/// Group 1 for a group that only has a number. A name such as Weaners stays as it is.
String groupTitle(String name) => _number.hasMatch(name) ? tr('Group {name}', {'name': name}) : name;
