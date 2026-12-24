final _number = RegExp(r'^\d+$');

/// Group 1 for a group that only has a number. A name such as Weaners stays as it is.
String groupTitle(String name) => _number.hasMatch(name) ? 'Group $name' : name;
