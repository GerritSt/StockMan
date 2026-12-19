import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/herd/herd_repository.dart';
import 'package:stockman/src/herd/herd_workspace.dart';
import 'package:stockman/src/herd/tag_lookup.dart';
import 'package:stockman/src/models/cattle_profile.dart';
import 'package:stockman/src/models/farmer_profile.dart';

Farm farm(String id, {bool empty = false}) => Farm.fromJson(
      {'id': id, 'name': id},
      camps: empty
          ? []
          : [
              Camp.fromJson({'id': 'one', 'name': 'Camp'})
            ],
    );

Cattle animal(String farmId, String tag) => Cattle(
      id: 'cow',
      farmId: farmId,
      campId: 'one',
      tagNumber: tag,
    );

Widget workspace(HerdRepository repository, {String user = 'farmer'}) =>
    MaterialApp(
      theme: ThemeData(splashFactory: NoSplash.splashFactory),
      home: Scaffold(
        body: HerdWorkspace(
          userId: user,
          repository: repository,
          openProfile: () {},
        ),
      ),
    );

void main() {
  const scope = (userId: 'farmer', farmId: 'north', campId: 'one');

  test('tag lookup keeps punctuation, leading zeros and all identities', () {
    final rows = [
      for (final tag in ['A-0017', '17', '0017', 'a-0017', 'A0017'])
        Cattle(id: 'id-$tag', tagNumber: tag),
    ];
    final result = findTags(rows, ' 0017 ');
    expect(result.matches.map((a) => a.tagNumber),
        ['0017', 'A-0017', 'a-0017', 'A0017']);
    expect(result.exactCount, 1);
    expect(findTags(rows, 'A-0017').exactCount, 2);
    expect(findTags(rows, '  ').matches, rows);
    expect(findTags(rows, '017-').matches, isEmpty);
  });

  testWidgets('filter loaded cattle without another read or a hidden selection',
      (tester) async {
    var reads = 0;
    final repository = HerdRepository(
      farmsFor: (_) async => [farm('north')],
      cattleFor: (_) async {
        reads++;
        return [
          animal('north', '0017'),
          Cattle(id: 'two', farmId: 'north', campId: 'one', tagNumber: '17'),
          Cattle(id: 'three', farmId: 'north', campId: 'one', tagNumber: '17'),
        ];
      },
    );
    await tester.pumpWidget(workspace(repository));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('0017'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Find cattle'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsNothing);
    final field = find.byType(TextField);
    await tester.enterText(field, '17');
    await tester.pumpAndSettle();
    expect(find.textContaining('Same tag'), findsOneWidget);
    expect(find.byType(ListTile), findsNWidgets(3));
    await tester.enterText(field, '001');
    await tester.pumpAndSettle();
    expect(find.text('1 of 3 loaded cattle'), findsOneWidget);
    expect(find.text('17'), findsNothing);
    await tester.longPress(find.text('0017'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsOneWidget);
    await tester.enterText(field, 'x');
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.delete), findsNothing);
    expect(find.text('No match in 3 loaded cattle'), findsOneWidget);
    expect(find.text('No cattle found!'), findsNothing);
    await tester.tap(find.byTooltip('Close search'));
    await tester.pumpAndSettle();
    expect(find.text('17'), findsNWidgets(2));
    expect(reads, 1);
  });

  test('rejects mismatched locations and duplicate identities', () async {
    for (final records in [
      [animal('south', '0017')],
      [Cattle(id: 'cow', farmId: 'north', campId: 'other', tagNumber: '0017')],
      [animal('north', '0017'), animal('north', '0018')],
    ]) {
      final repository = HerdRepository(
        farmsFor: (_) async => [],
        cattleFor: (_) async => records,
      );
      await expectLater(repository.herd(scope), throwsFormatException);
    }
  });

  testWidgets('an empty first farm does not hide a usable camp',
      (tester) async {
    final repository = HerdRepository(
      farmsFor: (_) async => [farm('unused', empty: true), farm('north')],
      cattleFor: (request) async {
        expect(request, scope);
        return [animal('north', '0017')];
      },
    );
    await tester.pumpWidget(workspace(repository));
    await tester.pumpAndSettle();
    expect(find.text('0017'), findsOneWidget);
    expect(find.text('north / Camp'), findsOneWidget);
  });

  testWidgets('a farm error is distinct from successful setup with no farms',
      (tester) async {
    var attempts = 0;
    final repository = HerdRepository(
      farmsFor: (_) async {
        if (++attempts == 1) throw StateError('private detail');
        return [];
      },
      cattleFor: (_) async => fail('No location was selected'),
    );
    await tester.pumpWidget(workspace(repository));
    await tester.pumpAndSettle();
    expect(find.text('Could not load farms and camps.'), findsOneWidget);
    expect(find.text('Go to Profile'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Go to Profile'), findsOneWidget);
  });

  testWidgets('a failed herd read can retry without suggesting an empty herd',
      (tester) async {
    var attempts = 0;
    final repository = HerdRepository(
      farmsFor: (_) async => [farm('north')],
      cattleFor: (_) async {
        if (++attempts == 1) throw StateError('private detail');
        return [];
      },
    );
    await tester.pumpWidget(workspace(repository));
    await tester.pumpAndSettle();
    expect(find.text('Could not load this herd.'), findsOneWidget);
    expect(find.textContaining('private detail'), findsNothing);
    expect(find.text('No cattle found!'), findsNothing);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No cattle found!'), findsOneWidget);
  });

  for (final search in [false, true]) {
    testWidgets('camp change clears ${search ? 'search' : 'selection'}',
        (tester) async {
      final calls = <String>[];
      final repository = HerdRepository(
        farmsFor: (_) async => [farm('north'), farm('south')],
        cattleFor: (request) async {
          calls.add(request.farmId);
          return [animal(request.farmId, '0017')];
        },
      );
      await tester.pumpWidget(workspace(repository));
      await tester.pumpAndSettle();
      expect(calls, isEmpty);
      expect(find.text('Add cattle'), findsNothing);
      await tester.tap(find.byType(DropdownButton<HerdScope>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('north / Camp').last);
      await tester.pumpAndSettle();
      await tester.longPress(find.text('0017'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete), findsOneWidget);
      if (search) {
        await tester.tap(find.byTooltip('Find cattle'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'unknown');
        await tester.pumpAndSettle();
        expect(find.text('0017'), findsNothing);
      }
      await tester.tap(find.byType(DropdownButton<HerdScope>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('south / Camp').last);
      await tester.pumpAndSettle();
      expect(calls, ['north', 'south']);
      expect(find.byType(TextField), findsNothing);
      expect(find.byIcon(Icons.delete), findsNothing);
      expect(find.text('0017'), findsOneWidget);
    });
  }

  testWidgets('a late response cannot populate another login', (tester) async {
    final slow = Completer<List<Cattle>>();
    final repository = HerdRepository(
      farmsFor: (_) async => [farm('north')],
      cattleFor: (s) async => s.userId == 'farmer'
          ? await slow.future
          : [animal('north', 'new-account')],
    );
    await tester.pumpWidget(workspace(repository));
    await tester.pump();
    await tester.pumpWidget(workspace(repository, user: 'other'));
    await tester.pumpAndSettle();
    slow.complete([animal('north', 'old-account')]);
    await tester.pumpAndSettle();
    expect(find.text('new-account'), findsOneWidget);
    expect(find.text('old-account'), findsNothing);
  });
}
