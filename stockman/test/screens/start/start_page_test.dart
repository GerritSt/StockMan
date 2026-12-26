import 'package:stockman/sharing/farm_service.dart';
import '../../sharing/stand_in_service.dart';
import 'package:stockman/farm/cattle.dart';
import '../people/two_phones.dart';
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
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tap(tester, 'Another farm');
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

  group('after signing in on another phone', () {
    /// Anna shares her sample farm and her own farm. Then she takes a new phone.
    Future<Someone> newPhone(WidgetTester tester) async {
      final anna = await Someone.withPhone('Anna', Online());
      await anna.pickUp(tester);
      await tap(tester, 'Try a sample farm');
      await makeCode(tester, 'Worker');
      await backToFarm(tester);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tap(tester, 'Another farm');
      await tap(tester, 'Go to my own farm');
      await type(tester, 'Name of your farm', 'Doornhoek');
      await tap(tester, 'Start');
      await makeCode(tester, 'Worker');
      await anna.account.signOut();
      anna.files = MemoryFiles();
      await anna.pickUp(tester);
      return anna;
    }

    Future<void> signIn(WidgetTester tester) async {
      await tap(tester, 'Sign in');
      await type(tester, 'Email', 'anna@example.com');
      await type(tester, 'Password', 'sample-pass');
      await tap(tester, 'Sign in');
    }

    testWidgets('all her shared farms come back, and she is the same person', (tester) async {
      final anna = await newPhone(tester);
      await signIn(tester);
      final book = openFarm(tester);
      expect((book.farm.farmName, book.profile, book.farm.people.length), ('Doornhoek', Profile.farmer, 1));
      expect(await anna.files.of(anna.account.user!.id), hasLength(2));

      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tap(tester, 'Another farm');
      await tap(tester, 'Go to the sample farm');
      expect(openFarm(tester).farm.cattle, hasLength(100));
    });

    testWidgets('when they can not be fetched it says so, and she can go on or try again', (tester) async {
      final anna = await newPhone(tester);
      anna.service.problems['fetch'] = ServiceProblem.noSignal;
      await signIn(tester);
      expect(find.text('Are you on a farm already?'), findsOneWidget);
      expect(find.text('This needs signal. Try again.'), findsOneWidget);
      await tap(tester, 'Go on without');
      expect(find.text('How do you want to start?'), findsOneWidget);

      await anna.pickUp(tester);
      anna.service.problems.clear();
      await tap(tester, 'Try again');
      expect(openFarm(tester).farm.farmName, 'Doornhoek');
    });

    testWidgets('a farm she joined elsewhere comes too, and the one she had open stays open', (tester) async {
      final anna = await newPhone(tester);
      await signIn(tester);
      final account = anna.account.user!.id, own = await anna.files.of(account);
      // Ben invites her to his farm, and she joins it on her other phone.
      final ben = await Someone.withPhone('Ben', anna.online);
      await ben.pickUp(tester);
      await tap(tester, 'Try a sample farm');
      final code = (await makeCode(tester, 'Worker')).replaceAll(' ', '');
      final joined = await anna.service.joinFarm(code, person: 'anna-on-bens-farm');

      await anna.account.signOut();
      await anna.pickUp(tester);
      await signIn(tester);
      expect(openFarm(tester).farm.farmName, 'Doornhoek');
      final now = {for (final farm in await anna.files.of(account)) farm.farm: farm.device};
      expect(now, hasLength(3));
      expect(now, contains(joined.farm));
      // The farms that were here already were not fetched again.
      for (final farm in own) {
        expect(now[farm.farm], farm.device);
      }
    });

    testWidgets('a farm that is on the phone opens, also when the others can not be fetched', (tester) async {
      final anna = await newPhone(tester);
      anna.service.noSignal = true;
      await signIn(tester);
      await tap(tester, 'Go on without');
      await tap(tester, 'Start with my own cattle');
      await type(tester, 'Name of your farm', 'Rietvlei');
      await tap(tester, 'Start');
      await anna.account.signOut();
      await anna.pickUp(tester);
      await signIn(tester);
      expect(openFarm(tester).farm.farmName, 'Rietvlei');
    });
  });
}
