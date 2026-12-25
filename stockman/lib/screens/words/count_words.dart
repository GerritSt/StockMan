String cattleWords(int n) => n == 1 ? '1 animal' : '$n cattle';
String calvesWords(int n) => n == 1 ? '1 calf' : '$n calves';
String groupWords(int n) => n == 1 ? '1 group' : '$n groups';
String campWords(int n) => n == 1 ? '1 camp' : '$n camps';
String weightsWords(int n) => n == 1 ? '1 weight' : '$n weights';
String oldWeightsWords(int n) => n == 1 ? '1 old weight' : '$n old weights';

/// What a list brings: 92 cattle, 214 old weights, or both.
String broughtWords(int cattle, int weights) => [
  if (cattle > 0 || weights == 0) cattleWords(cattle),
  if (weights > 0) oldWeightsWords(weights),
].join(' and ');
