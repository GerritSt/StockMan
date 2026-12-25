import 'package:flutter/material.dart' hide FormField;
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/screens/herd/animal_card.dart';
import 'package:stockman/screens/look/form_rows.dart';

import '../on_farm.dart';

export '../on_farm.dart';

/// Also finds an animal that left the herd.
Animal animal(FarmBook book, String tag) =>
    [...book.farm.cattle, ...book.farm.gone].firstWhere((one) => one.tag == tag);

/// Opens the card of an animal over an empty page.
Future<void> openCard(
  WidgetTester tester,
  FarmBook book,
  String tag, {
  double width = 360,
  double height = 720,
  double text = 1,
}) {
  final id = animal(book, tag).id;
  return openOnFarm(
    tester,
    book,
    (context) => openAnimal(context, id),
    width: width,
    height: height,
    text: text,
  );
}

/// Fills in the line of a form with this title.
Future<void> fill(WidgetTester tester, String title, String words) async {
  final field = find.descendant(
    of: find.byWidgetPredicate((widget) => widget is FormField && widget.title == title),
    matching: find.byType(TextField),
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, words);
  await tester.pumpAndSettle();
}

/// The kinds of all records about this animal, without how it came in.
List<String> recorded(FarmBook book, String tag) => [
  for (final record in book.farm.history(animal(book, tag).id).skip(1))
    '${record.kind}${record.corrects == null ? '' : ' undone'}',
];

/// Closes the message at the bottom, which would cover the next button.
Future<void> waitForMessage(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 11));
  await tester.pumpAndSettle();
}

const today = Day('2027-01-04');
