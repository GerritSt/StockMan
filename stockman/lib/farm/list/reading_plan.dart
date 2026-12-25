import '../record.dart';

/// What a column of a farmer's list can hold.
enum ListField {
  tag,
  colour,
  breed,
  kind,
  born,
  mother,

  /// In kg. The day stands in the heading, in the column [weighedOn] beside it, or the farmer gives it.
  weight,
  weighedOn,

  /// Sold or dead. Those cattle stay out.
  gone,
  group,
  official,
  oldTag,
  note;

  /// Several columns can hold weights, their days or notes. Of the others there is one.
  bool get canRepeat => this == weight || this == weighedOn || this == note;
}

/// What happens with one column: it is a [field], it keeps the farmer's [ownName], or it is left out.
class ColumnUse {
  const ColumnUse(ListField this.field) : ownName = null;
  const ColumnUse.own(String this.ownName) : field = null;
  const ColumnUse._() : field = null, ownName = null;

  static const leftOut = ColumnUse._();

  final ListField? field;
  final String? ownName;

  bool get isLeftOut => field == null && ownName == null;

  Object? toData() => field?.name ?? {'own': ?ownName};
  static ColumnUse fromData(Object? data) => switch (data) {
    {'own': final String name} => ColumnUse.own(name),
    // A field that a newer app knows is left out here.
    final String name when ListField.values.asNameMap()[name] != null => ColumnUse(
      ListField.values.byName(name),
    ),
    _ => leftOut,
  };

  @override
  bool operator ==(Object other) => other is ColumnUse && other.field == field && other.ownName == ownName;
  @override
  int get hashCode => Object.hash(field, ownName);
}

/// How to read a list: what each column holds. It is apart from the loading, so that something else than
/// the rules on this phone can suggest it later. It is kept with the load, and the next list with the same
/// headings then needs no questions.
class ReadingPlan {
  const ReadingPlan(this.columns, {this.monthFirst = false});

  /// By the key of each column.
  final Map<String, ColumnUse> columns;

  /// Whether 03/04/2025 is 4 March and not 3 April.
  final bool monthFirst;

  Data toData() => {
    'columns': {for (final MapEntry(:key, :value) in columns.entries) key: value.toData()},
    if (monthFirst) 'monthFirst': true,
  };

  static ReadingPlan fromData(Data data) => ReadingPlan({
    for (final MapEntry(:key, :value) in (data['columns'] as Data? ?? const {}).entries)
      key: ColumnUse.fromData(value),
  }, monthFirst: data['monthFirst'] == true);
}
