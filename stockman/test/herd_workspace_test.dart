import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/herd/herd_repository.dart';
import 'package:stockman/src/herd/herd_workspace.dart';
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

  testWidgets('multiple camps require a choice and reset selected animals',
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
    await tester.tap(find.byType(DropdownButton<HerdScope>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('south / Camp').last);
    await tester.pumpAndSettle();
    expect(calls, ['north', 'south']);
    expect(find.byIcon(Icons.delete), findsNothing);
    expect(find.text('0017'), findsOneWidget);
  });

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
