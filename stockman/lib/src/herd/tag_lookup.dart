import '../models/cattle_profile.dart';

/// Run only over the farm/camp rows validated by HerdRepository.
/// A visual tag is a clue, never the persistent identity of an animal.
({List<Cattle> matches, int exactCount}) findTags(
  Iterable<Cattle> loaded,
  String input,
) {
  final query = input.trim().toLowerCase();
  if (query.isEmpty) return (matches: loaded.toList(), exactCount: 0);
  final exact = <Cattle>[];
  final partial = <Cattle>[];
  for (final animal in loaded) {
    final tag = animal.tagNumber.trim().toLowerCase();
    if (tag == query) {
      exact.add(animal);
    } else if (tag.contains(query)) {
      partial.add(animal);
    }
  }
  return (matches: [...exact, ...partial], exactCount: exact.length);
}
