import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/demo/demo_app.dart';
import 'package:stockman/src/demo/demo_data.dart';
import 'package:stockman/src/features/activities/activity_book.dart';
import 'package:stockman/src/features/activities/journal.dart';
import 'package:stockman/src/models/cattle_profile.dart';
import 'package:stockman/src/models/farmer_profile.dart';
import 'package:stockman/src/models/weight_log.dart';

void main() {
  late Directory dir;
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stockman-demo-test-');
    addTearDown(() => dir.delete(recursive: true));
  });

  test('VS Code uses exactly the two main app flavors', () async {
    final file = File('../.vscode/launch.json');
    final configs =
        jsonDecode(await file.readAsString())['configurations'] as List;
    expect(configs.map((c) => c['name']), [
      'StockMan - Development',
      'StockMan - Demo',
    ]);
    for (final (i, c) in configs.indexed) {
      expect(c['program'], endsWith('/stockman/lib/main.dart'));
      expect(c['toolArgs'], [
        '--flavor',
        ['development', 'demo'][i],
      ]);
    }
  });

  test(
    'one shared herd, scoped writes, separate identities and durable reset',
    () async {
      final store = await DemoStore.open(dir);
      final owner = DemoData(store, DemoUser.owner);
      final manager = DemoData(store, DemoUser.manager);
      final worker = DemoData(store, DemoUser.worker);
      final farm = (await owner.getFarms(owner.user.id)).first;
      expect(farm.camps.length, 2);
      expect(farm.cattle.length, 8);
      expect((await worker.getFarmer(worker.user.id)).name, 'Thabo');
      await expectLater(worker.getFarmer(owner.user.id), throwsStateError);
      await expectLater(manager.deleteFarm(farm.id), throwsStateError);
      await expectLater(
        worker.createCamp(farm.id, farm.camps.first),
        throwsStateError,
      );
      await expectLater(
        worker.addCattle(
          farmId: farm.id,
          campId: 'Ridge',
          cattle: farm.cattle.first,
        ),
        throwsStateError,
      );
      await expectLater(
        owner.getCattle(farmId: 'south', campId: 'Ridge'),
        throwsStateError,
      );
      final camp = await manager.createCamp(
        farm.id,
        Camp(id: '', name: 'New camp', location: farm.location, size: 18),
      );
      final id = await manager.addCattle(
        farmId: farm.id,
        campId: camp.id,
        cattle: Cattle(id: '', tagNumber: '0123'),
      );
      await manager.addWeightLog(
        weightLog: WeightLog(
          id: '',
          cattleId: id,
          date: DateTime(2026),
          weight: 300,
        ),
      );
      expect((await worker.getWeightLogs(cattleId: id)).single.weight, 300);
      await expectLater(
        worker.deleteCattle(farmId: farm.id, campId: camp.id, cattleId: id),
        throwsStateError,
      );
      await expectLater(owner.deleteCamp(camp.id), throwsStateError);
      final copy = await DemoStore.open(dir);
      final reopened = DemoData(copy, DemoUser.owner);
      expect(
        (await reopened.getCattle(farmId: farm.id, campId: camp.id)).single.id,
        id,
      );
      expect(reopened.changes.first['actor'], 'Pieter');
      await reopened.deleteCattle(
        farmId: farm.id,
        campId: camp.id,
        cattleId: id,
      );
      expect(await reopened.getWeightLogs(cattleId: id), isEmpty);
      await reopened.deleteCamp(camp.id);
      await reopened.deleteFarm(farm.id);
      expect((await reopened.getFarms(owner.user.id)).length, 1);
      await copy.reset();
      expect((await reopened.getFarms(owner.user.id)).length, 2);
      expect(reopened.changes, isEmpty);
    },
  );

  test(
    'original Demo sessions migrate once and stay private across switch and reset',
    () async {
      final uid = DemoUser.owner.id;
      final file = PhoneJournal.fileFor(dir, uid);
      final prior = await ActivityBook.open(uid, PhoneJournal(file));
      final cow = Cattle(
        id: 'Ridge-a',
        tagNumber: '0017',
        farmId: 'north',
        campId: 'Ridge',
      );
      final CampOption place = (
        farmId: 'north',
        campId: 'Ridge',
        label: 'Sample Farm / Ridge',
        load: () async => [cow],
      );
      final session = await prior.start(
        place,
        [cow],
        [ActivityJob(prior.templates.first)],
      );
      await prior.record(session.id, cow.id, 'weight', raw: '321');
      final store = await DemoStore.open(dir);
      final first = await DemoData(store, DemoUser.owner).openBook();
      expect(first.sessions.single.result(cow.id, 'weight')!.value, 321000);
      expect(
        (await DemoData(store, DemoUser.worker).openBook()).sessions,
        isEmpty,
      );
      await store.reset();
      final again = await DemoStore.open(dir);
      expect(
        (await DemoData(again, DemoUser.owner).openBook()).sessions,
        isEmpty,
      );
      expect(
        (await ActivityBook.open(uid, PhoneJournal(file))).sessions.length,
        1,
      );
    },
  );

  test(
    'attachments and avatars are private local copies scoped to Demo',
    () async {
      final store = await DemoStore.open(dir);
      final owner = DemoData(store, DemoUser.owner);
      final worker = DemoData(store, DemoUser.worker);
      final input = await File(
        '${dir.path}/example.jpg',
      ).writeAsBytes([1, 2, 3]);
      final image = await owner.uploadProfileImage(owner.user.id, input);
      await owner.updateProfileImageUrl(owner.user.id, image);
      expect((await owner.getFarmer(owner.user.id)).profileImageUrl, image);
      expect((await worker.getFarmer(worker.user.id)).profileImageUrl, isNull);
      await expectLater(
        worker.updateProfileImageUrl(owner.user.id, null),
        throwsStateError,
      );
      final attachment = await owner.uploadDocument(
        farmId: 'north',
        cattleId: 'Ridge-a',
        file: input,
        documentType: 'branding',
      );
      final url = await worker.getDocumentUrl(attachment.filePath);
      final copy = File.fromUri(Uri.parse(url));
      expect(copy.path, isNot(input.path));
      expect(await copy.readAsBytes(), [1, 2, 3]);
      expect(
        (await worker.getDocuments(cattleId: 'Ridge-a')).single.id,
        attachment.id,
      );
      await expectLater(
        owner.getDocumentUrl('../example.jpg'),
        throwsStateError,
      );
      await store.reset();
      expect(await copy.exists(), isFalse);
      expect(await input.exists(), isTrue);
      expect((await owner.getFarmer(owner.user.id)).profileImageUrl, isNull);
    },
  );

  testWidgets(
    'phone demo opens real screens without Supabase and switches roles',
    (tester) async {
      tester.view.physicalSize = const Size(390, 820);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final store = (await tester.runAsync(() => DemoStore.open(dir)))!;
      await tester.pumpWidget(DemoApp(store: store));
      await tester.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await tester.tap(f.first);
        await tester.pumpAndSettle();
      }

      await tap(find.textContaining('Johan ·'));
      await tap(find.byIcon(Icons.arrow_drop_down));
      await tap(find.text('Sample Farm / Ridge').last);
      expect(find.text('Add cattle'), findsOneWidget);
      await tap(find.text('Add cattle'));
      expect(find.text('Tag Number'), findsOneWidget);
      await tap(find.text('Cancel'));
      await tap(find.text('0017'));
      expect(find.text('Cattle Information'), findsOneWidget);
      await tap(find.byTooltip('Edit'));
      expect(find.text('Edit Cattle'), findsOneWidget);
      await tap(find.text('Cancel'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.list));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      // Give the real journal file a chance to open outside fake time.
      for (
        var i = 0;
        i < 50 && find.text('Start new session').evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('Start new session'), findsOneWidget);
      await tap(find.byIcon(Icons.list_alt));
      expect(find.textContaining('No changes yet'), findsOneWidget);
      await tap(find.byIcon(Icons.query_stats));
      expect(find.text('10 live cattle'), findsOneWidget);
      await tap(find.byIcon(Icons.account_circle));
      expect(find.text('Johan Demo'), findsOneWidget);
      await tap(find.text('View All'));
      expect(find.text('Add Farm'), findsOneWidget);
      await tap(find.text('Add Farm'));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.text('Sample Farm'));
      expect(find.text('Add Camp'), findsOneWidget);
      await tap(find.text('Add Camp'));
      await tester.ensureVisible(find.text('Choose a sample location'));
      await tester.pumpAndSettle();
      await tap(find.text('Choose a sample location'));
      await tap(find.textContaining('North gate'));
      expect(find.text('North gate'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Switch user'));
      await tap(find.textContaining('Thabo ·'));
      await tap(find.byIcon(Icons.arrow_drop_down));
      await tap(find.text('Sample Farm / Ridge').last);
      expect(find.text('Add cattle'), findsNothing);
      await tap(find.text('0017'));
      expect(find.byTooltip('Edit'), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tap(find.byTooltip('Switch user'));
      await tester.ensureVisible(find.text('Reset demo data'));
      await tester.pumpAndSettle();
      await tap(find.text('Reset demo data'));
      await tap(find.text('Cancel'));
      expect(find.textContaining('Pieter ·'), findsOneWidget);
    },
  );
}
