import '../../farm/breed.dart';

/// Every part of the breed, such as ⅝ Bonsmara, ⅜ Angus.
String breedWords(Breed? breed) {
  if (breed == null) return 'Not known';
  if (breed.isNotSure) return 'Mixed, not sure';
  const signs = {'1/2': '½', '1/4': '¼', '3/4': '¾', '1/8': '⅛', '3/8': '⅜', '5/8': '⅝', '7/8': '⅞'};
  return [
    for (final part in breed.parts)
      if (part.of == 1)
        part.name ?? 'not known'
      else
        '${signs['${part.share}/${part.of}'] ?? '${part.share}/${part.of}'} ${part.name ?? 'not known'}',
  ].join(', ');
}
