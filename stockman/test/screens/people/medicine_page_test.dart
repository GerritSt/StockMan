import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/jobs/vaccinate.dart';
import 'package:stockman/farm/medicine.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';
import 'two_phones.dart' show openFarmPart;

void main() {
  setUpAll(loadFonts);
  late MemoryFiles files;
  late FarmBook book;

  /// Anna on her sample farm, with the medicine page open.
  Future<void> open(WidgetTester tester, {Future<void> Function()? first}) async {
    files = MemoryFiles();
    await openStockMan(tester, files: files, account: await anna());
    await tap(tester, 'Try a sample farm');
    book = openFarm(tester);
    await first?.call();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await openFarmPart(tester, 'Medicine we use');
  }

  List<Product> products() => book.farm.productsFor(const Vaccinate());
  List<Product> all() => [for (final use in Use.all) ...book.farm.productsTo(use)];

  testWidgets('it shows what was used, and a new product is typed once', (tester) async {
    onPhone(tester);
    await open(tester);
    final before = all().length;
    await savePicture(tester, 'profile-extras-medicine');

    await tester.tap(find.text('Add a product'));
    await tester.pumpAndSettle();
    await savePicture(tester, 'profile-extras-add-product');
    expect(mainButton(tester), ('Enter the name', false));
    await type(tester, 'Name', products().first.name.toUpperCase());
    expect(mainButton(tester), ('This is already in the list', false));
    await type(tester, 'Name', 'Test Vaccine');
    expect(mainButton(tester), ('Enter the days no slaughter', false));
    await type(tester, 'Days no slaughter', '21');
    // The label is not at hand, so there is no dose yet. But a weight alone means nothing.
    expect(mainButton(tester), ('Save', true));
    await type(tester, 'For every, kg', '50');
    expect(mainButton(tester), ('Check the dose', false));
    await type(tester, 'Dose, ml', '2,5');
    expect(mainButton(tester), ('Save', true));
    await tap(tester, 'Save');

    expect(find.text('Test Vaccine is saved'), findsOneWidget);
    expect(find.text('2.5 ml for every 50 kg, 21 days no slaughter'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('${before + 1} products you used before'), findsOneWidget);
  });

  testWidgets('a changed label counts from now on, and a dose that was given keeps the old one', (
    tester,
  ) async {
    await open(tester);
    final product = products().first;
    final given = book.farm.records.where((one) => one.kind == 'vaccinate').map((one) => one.data).toList();
    expect(given, isNotEmpty);

    await tap(tester, product.name);
    await type(tester, 'Dose, ml', '7');
    await tap(tester, 'Save');
    expect(products().first.label.dose, 7000);
    expect(products().first.id, product.id);
    expect(book.farm.records.where((one) => one.kind == 'vaccinate').map((one) => one.data), given);
  });

  testWidgets('a product goes off the list, and what is not saved stays open', (tester) async {
    await open(tester);
    final product = products().first, store = files.stores.values.single;
    await tap(tester, product.name);
    store.fails = true;
    await tap(tester, 'Take it off the list');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(products().map((one) => one.id), contains(product.id));

    store.fails = false;
    await tap(tester, 'Take it off the list');
    expect(find.text('${product.name} is off the list. Records stay.'), findsOneWidget);
    expect(products().map((one) => one.id), isNot(contains(product.id)));
  });

  testWidgets('a farm without medicine says what the page is for', (tester) async {
    onPhone(tester);
    await open(
      tester,
      first: () async {
        for (final product in all()) {
          await book.removeProduct(product.id);
        }
      },
    );
    expect(find.text('What you use is kept here, so you type it only once.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('None yet'), findsOneWidget);
    await savePicture(tester, 'profile-extras-profile');
  });

  testWidgets('a worker adds a product but takes nothing off the list', (tester) async {
    await open(
      tester,
      first: () => book.save(
        Act.changePeople,
        (_) => Entry('profile-changed', changes: [Change(book.me.person, What.profile, Profile.worker.name)]),
      ),
    );
    await tap(tester, products().first.name);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Take it off the list'), findsNothing);
  });

  for (final (width, height, text) in phones) {
    testWidgets('page and sheet fit at $width by $height with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await open(tester);
      await tap(tester, products().first.name);
      expect(tester.takeException(), isNull);
      if (width == 320 && text > 1) await savePicture(tester, 'profile-extras-product-small');
    });
  }
}
