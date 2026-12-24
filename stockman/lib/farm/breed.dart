/// What an animal is made of: parts that make exactly one whole, such as 5/8 Bonsmara and 3/8 Angus.
///
/// No breed at all, which is null, means that nobody filled it in. That is not the same as [notSure].
class Breed {
  const Breed._(this.parts);

  /// All of one breed.
  Breed.pure(String name) : this._([BreedPart(name, 1, 1)]);

  /// Somebody looked and can't say.
  static const notSure = Breed._([]);

  /// The largest part first. Empty when nobody can say.
  final List<BreedPart> parts;

  /// The same breed twice becomes one part. The parts must make exactly one whole.
  factory Breed(List<BreedPart> parts) {
    final byName = <String?, BreedPart>{};
    for (final part in parts) {
      byName[part.name] = switch (byName[part.name]) {
        null => part,
        final other => part._plus(other),
      };
    }
    final whole = parts.reduce((a, b) => a._plus(b));
    if (whole.share != whole.of || byName.values.any((part) => part.share <= 0)) {
      throw ArgumentError('These parts of a breed do not make one whole.');
    }
    return Breed._(byName.values.toList()..sort(_largestFirst));
  }

  /// As it was picked on the bar of eight parts. The name of a part that is not known is null.
  factory Breed.eighths(Map<String?, int> eighths) =>
      Breed([for (final MapEntry(key: name, value: n) in eighths.entries) BreedPart(name, n, 8)]);

  /// A calf gets half of each parent. Null when neither parent says anything.
  static Breed? ofCalf(Breed? mother, Breed? father) {
    final parents = [mother, father];
    if (parents.every((parent) => parent == null || parent.isNotSure)) return null;
    return Breed([
      for (final parent in parents)
        if (parent == null || parent.isNotSure)
          BreedPart(null, 1, 2)
        else
          for (final part in parent.parts) BreedPart(part.name, part.share, part.of * 2),
    ]);
  }

  bool get isNotSure => parts.isEmpty;

  /// One short name for lists and files: Bonsmara, Bonsmara × Angus, Bonsmara cross or Mixed.
  String get name => switch (parts) {
    [] || [BreedPart(name: null)] => 'Mixed',
    [final one] => one.name!,
    [final one, final two] => '${one.name ?? 'not known'} × ${two.name ?? 'not known'}',
    _ => '${parts.firstWhere((part) => part.name != null).name} cross',
  };

  /// As it stands in a record. An empty list means not sure.
  List<Object?> toData() => [
    for (final part in parts) {'breed': part.name, 'share': part.share, 'of': part.of},
  ];

  static Breed? fromData(Object? data) => data == null
      ? null
      : Breed._([
          for (final part in (data as List).cast<Map<String, Object?>>())
            BreedPart(part['breed'] as String?, part['share'] as int, part['of'] as int),
        ]);

  static int _largestFirst(BreedPart a, BreedPart b) {
    final bySize = (b.share * a.of).compareTo(a.share * b.of);
    return bySize != 0 ? bySize : (a.name ?? '~').compareTo(b.name ?? '~');
  }
}

/// [share] of every [of] parts. Two whole numbers, so that a third or a sixteenth stays exact.
class BreedPart {
  factory BreedPart(String? name, int share, int of) {
    final common = share.gcd(of);
    return BreedPart._(name, share ~/ common, of ~/ common);
  }

  const BreedPart._(this.name, this.share, this.of);

  /// Null when this part is not known.
  final String? name;
  final int share, of;

  BreedPart _plus(BreedPart other) => BreedPart(name, share * other.of + other.share * of, of * other.of);
}
