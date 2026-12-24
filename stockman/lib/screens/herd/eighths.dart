import 'package:flutter/foundation.dart';

import '../../farm/breed.dart';

/// The eight parts of an animal while they are filled in: how many each breed has. Null is the part that
/// nobody knows. Either nothing is filled in yet, or all eight are.
class Eighths extends ValueNotifier<Map<String?, int>> {
  Eighths() : super(const {});

  /// Starts with a breed that was picked before, when it fits in eight parts.
  factory Eighths.of(Breed? breed) {
    final eighths = Eighths();
    if (breed == null) return eighths;
    if (breed.isNotSure) return eighths..add(null);
    final fits = breed.parts.length <= most && breed.parts.every((part) => 8 % part.of == 0);
    if (fits) eighths.value = {for (final part in breed.parts) part.name: part.share * 8 ~/ part.of};
    return eighths;
  }

  static const most = 4;

  bool get canAdd => value.length < most;

  /// The first breed gets all parts. Every next one takes half of the largest.
  void add(String? breed) {
    if (value.containsKey(breed) || !canAdd) return;
    if (value.isEmpty) {
      value = {breed: 8};
    } else {
      final from = _largest(value.keys);
      final half = value[from]! ~/ 2;
      value = {...value, from: value[from]! - half, breed: half};
    }
  }

  /// One part more for this breed, from the largest other one.
  void more(String? breed) => _give(_largest(_others(breed)), breed);

  /// One part less for this breed. It goes to the first other one.
  void less(String? breed) => _give(breed, _others(breed).first);

  void clear() => value = const {};

  Iterable<String?> _others(String? breed) => value.keys.where((other) => other != breed);

  String? _largest(Iterable<String?> breeds) => breeds.reduce((a, b) => value[b]! > value[a]! ? b : a);

  void _give(String? from, String? to) {
    value = {...value, from: value[from]! - 1, to: value[to]! + 1}..removeWhere((_, parts) => parts == 0);
  }

  /// Null while nothing is filled in.
  Breed? get breed {
    if (value.isEmpty) return null;
    return value.keys.nonNulls.isEmpty ? Breed.notSure : Breed.eighths(value);
  }
}
