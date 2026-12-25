import '../../words/words.dart';

String cattleWords(int n) => n == 1 ? tr('1 animal') : tr('{n} cattle', {'n': n});
String calvesWords(int n) => n == 1 ? tr('1 calf') : tr('{n} calves', {'n': n});
String groupWords(int n) => n == 1 ? tr('1 group') : tr('{n} groups', {'n': n});
String campWords(int n) => n == 1 ? tr('1 camp') : tr('{n} camps', {'n': n});
String weightsWords(int n) => n == 1 ? tr('1 weight') : tr('{n} weights', {'n': n});
String oldWeightsWords(int n) => n == 1 ? tr('1 old weight') : tr('{n} old weights', {'n': n});

/// What a list brings: 92 cattle, 214 old weights, or both.
String broughtWords(int cattle, int weights) => listWords([
  if (cattle > 0 || weights == 0) cattleWords(cattle),
  if (weights > 0) oldWeightsWords(weights),
]);
