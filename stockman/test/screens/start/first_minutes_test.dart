import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/storage/farm_files.dart';

import '../../pictures.dart';
import '../../stand_ins.dart';
import 'open_app.dart';

/// A phone without space.
class _FullPhone extends MemoryFiles {
  bool full = true;

  @override
  Future<RecordStore> open(FarmOnPhone farm) async => MemoryStore()..fails = full;
}

void main() {
  setUpAll(loadFonts);

  testWidgets('the sample farm opens with her name on every record', (tester) async {
    onPhone(tester);
    await openStockMan(tester, files: MemoryFiles(), account: await anna());
    await savePicture(tester, 'sign-in-and-people-first-minutes');
    await tap(tester, 'Try a sample farm');

    final book = openFarm(tester), farm = book.farm;
    expect((farm.farmName, farm.isSample, farm.cattle.length), ('Sample Farm', true, 100));
    expect({for (final record in farm.records) farm.personName(record.person)}, {'Anna'});
    expect(book.profile, Profile.farmer);
  });

  testWidgets('two fast taps make one sample farm', (tester) async {
    final files = MemoryFiles(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tester.tap(find.text('Try a sample farm'));
    await tester.tap(find.text('Try a sample farm'));
    await tester.pumpAndSettle();
    expect(await files.of(account.user!.id), hasLength(1));
  });

  testWidgets('an own farm gets its name and starts empty', (tester) async {
    onPhone(tester);
    await openStockMan(tester, files: MemoryFiles(), account: await anna());
    await tap(tester, 'Start with my own cattle');
    expect(mainButton(tester), ('Name your farm', false));
    await savePicture(tester, 'sign-in-and-people-farm-name');
    await type(tester, 'Name of your farm', ' Doornhoek ');
    await tap(tester, 'Start');

    final farm = openFarm(tester).farm;
    expect((farm.farmName, farm.isSample, farm.cattle.length), ('Doornhoek', false, 0));
    expect(lastRecorder(tester), 'Anna');
    expect(find.text('Add your cattle'), findsOneWidget);
  });

  testWidgets('joining a farm opens its page', (tester) async {
    await openStockMan(tester, files: MemoryFiles(), account: await anna());
    await tap(tester, 'Join a farm');
    expect(find.text('How do you want to start?'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('How do you want to start?'), findsOneWidget);
  });

  testWidgets('a full phone says so and keeps no half farm', (tester) async {
    final files = _FullPhone(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Try a sample farm');
    expect(find.text('Not saved. Try again.'), findsOneWidget);

    await tap(tester, 'Start with my own cattle');
    await type(tester, 'Name of your farm', 'Doornhoek');
    await tap(tester, 'Start');
    expect(find.text('Not saved. Try again.'), findsOneWidget);
    expect(find.text('Doornhoek'), findsOneWidget);
    expect(await files.of(account.user!.id), isEmpty);
    expect(find.byType(FarmPages), findsNothing);
  });

  testWidgets('someone who signed in as the wrong person can go back', (tester) async {
    await openStockMan(tester, files: MemoryFiles(), account: await anna());
    await tap(tester, 'Sign out');
    expect(find.text('Your herd, on your phone.'), findsOneWidget);
  });

  for (final (width, height, text) in phones) {
    testWidgets('it fits at $width wide with text $text times', (tester) async {
      onPhone(tester, width: width, height: height, text: text);
      await openStockMan(tester, files: MemoryFiles(), account: await anna());
      await tap(tester, 'Start with my own cattle');
      expect(find.text('Start a farm'), findsOneWidget);
    });
  }
}
