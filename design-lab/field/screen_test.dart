import 'package:flutter/material.dart' hide Row;
import 'package:flutter_test/flutter_test.dart';
import 'package:weighfield/main.dart' show validOrigin;
import 'package:weighfield/lab.dart';
import 'package:weighfield/scale.dart';

class FakeScale implements Weighing {
  @override
  bool enabled = false;
  int? grams;
  bool assigned = true;
  @override
  final client = Client('operator', '', '', '', '');
  @override
  Never get db => throw UnimplementedError();
  @override
  Future<void> link(bool on) async { enabled = on; }
  @override
  Future<void> record(int value) async {
    if (value <= 0 || value > 3000000) throw ArgumentError();
    grams = value;
  }
  @override
  Future<Row> snapshot() async => {
    'connected': enabled,
    'pending': [if (grams != null) 'event'],
    'review': 0,
    'herd': [if (assigned) {'tag': '0017', 'farm_id': 'west'}],
    'rows': [if (grams != null) {
      'id': 'event', 'grams': grams, 'actor_id': 'operator',
      'observed_utc': '2026-12-18T12:00:00Z',
    }],
  };
}

void main() {
  test('accept only HTTPS lab origins without a path or user info', () {
    bool allowed(String s) => validOrigin(s, ['.supabase.co']);
    expect(allowed('https://example.supabase.co'), isTrue);
    for (final s in ['http://example.supabase.co', 'https://example.supabase.co.bad',
        'https://name@example.supabase.co', 'https://example.supabase.co/path']) {
      expect(allowed(s), isFalse);
    }
  });
  testWidgets('save offline in grams, show queue, reconnect and disable on loss of herd',
      (tester) async {
    final fake = FakeScale();
    addTearDown(() => fake.client.http.close(force: true));
    await tester.pumpWidget(MaterialApp(home: ScalePage(fake)));
    await tester.pumpAndSettle();
    expect(find.text('Tag 0017  ·  west'), findsOneWidget);
    for (final input in ['0', '-1', '2.5678', '3001']) {
      await tester.enterText(find.byType(TextField), input);
      await tester.tap(find.text('Save weight'));
      await tester.pumpAndSettle();
      expect(fake.grams, isNull);
      expect(find.textContaining('Enter a positive'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), '348,5');
    await tester.tap(find.text('Save weight'));
    await tester.pumpAndSettle();
    expect(fake.grams, 348500);
    expect(find.textContaining('1 pending'), findsOneWidget);
    expect(find.text('348.500 kg'), findsOneWidget);
    await tester.tap(find.text('Connect and sync'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Connected'), findsOneWidget);
    fake.assigned = false;
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
