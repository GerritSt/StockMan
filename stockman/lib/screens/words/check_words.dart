import '../../farm/checks.dart';

/// One short line for each check.
String checkWords(Check check) => switch (check.about) {
  Looks.unusualWeight => 'Unusual weight. Type it again.',
  Looks.doseForAnimal => 'Check the dose.',
  Looks.tooYoung => 'Too young for this product.',
  Looks.givenBefore => 'Given not long ago.',
  Looks.bottleExpired => 'This bottle has expired.',
  Looks.similarTag => 'Another tag looks like this.',
};
