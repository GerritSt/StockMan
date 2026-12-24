import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/account/account.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/storage/farm_files.dart';

import '../../stand_ins.dart';
import 'open_app.dart';

/// A phone whose files can't be read at first.
class _DamagedFiles extends MemoryFiles {
  bool damaged = true;

  @override
  Future<RecordStore> open(FarmOnPhone farm) async =>
      damaged ? throw const FormatException('Damaged') : super.open(farm);
}

void main() {
  testWidgets('the app opens in the farm without signal, also when signing in would fail', (tester) async {
    final files = MemoryFiles(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Try a sample farm');
    final farm = openFarm(tester).me.farm;

    for (final problem in AccountProblem.values) {
      account.problem = problem;
      await openStockMan(tester, files: files, account: account);
      expect(openFarm(tester).me.farm, farm);
    }
  });

  testWidgets('the farm that was open last opens again', (tester) async {
    final files = MemoryFiles(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Try a sample farm');
    await tester.tap(find.byTooltip('Your profile'));
    await tester.pumpAndSettle();
    await tap(tester, 'Go to my own farm');
    await type(tester, 'Name of your farm', 'Doornhoek');
    await tap(tester, 'Start');

    await openStockMan(tester, files: files, account: account);
    expect(openFarm(tester).farm.farmName, 'Doornhoek');
  });

  testWidgets('another account does not see the farm, and the first one gets it back', (tester) async {
    final files = MemoryFiles(), account = await anna();
    await openStockMan(tester, files: files, account: account);
    await tap(tester, 'Try a sample farm');
    await openFarm(tester).addGroup('Only of Anna');
    final farm = openFarm(tester).me.farm;

    await account.signOut();
    await account.register(name: 'Ben', email: 'ben@example.com', password: 'sample-pass');
    await openStockMan(tester, files: files, account: account);
    expect(find.text('Welcome, Ben'), findsOneWidget);
    await tap(tester, 'Try a sample farm');
    expect(openFarm(tester).me.farm, isNot(farm));
    expect(openFarm(tester).farm.groups.map((group) => group.name), isNot(contains('Only of Anna')));
    expect(lastRecorder(tester), 'Ben');

    await account.signIn(email: 'anna@example.com', password: 'sample-pass');
    await openStockMan(tester, files: files, account: account);
    expect(openFarm(tester).me.farm, farm);
    expect(openFarm(tester).farm.groups.map((group) => group.name), contains('Only of Anna'));
  });

  testWidgets('a farm that can not be read is not replaced by another one', (tester) async {
    final files = _DamagedFiles(), account = await anna();
    final farm = FarmOnPhone(farm: 'farm', person: 'anna', device: 'phone-a');
    files.damaged = false;
    await smallFarm(await files.open(farm));
    await files.remember(account.user!.id, farm);
    files.damaged = true;

    await openStockMan(tester, files: files, account: account);
    expect(find.text('Your farm did not open'), findsOneWidget);
    await tap(tester, 'Try again');
    expect(find.text('Your farm did not open'), findsOneWidget);
    expect(await files.of(account.user!.id), [farm]);

    files.damaged = false;
    await tap(tester, 'Try again');
    expect(openFarm(tester).farm.farmName, 'Sample farm');
  });
}
