import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/herd/kraal_check.dart';

const Job job = (farmId: 'north', sessionId: 'wean');

Observation row(
  int animal, {
  String? event,
  String? reason,
  Job scope = job,
  Upload upload = Upload.accepted,
}) =>
    (
      job: scope,
      animalId: 'cow-$animal',
      eventId: event ?? 'event-$animal',
      skipReason: reason,
      upload: upload,
    );

void main() {
  final ids = [for (var i = 1; i <= 100; i++) 'cow-$i'];
  final check = KraalCheck(job: job, expectedIds: ids);

  test('100 expected, retries, repeats, skips and a visitor', () {
    final rows = [
      for (var i = 1; i <= 87; i++) row(i),
      for (var i = 88; i <= 92; i++) row(i, upload: Upload.pending),
      for (var i = 93; i <= 95; i++) row(i, reason: 'Scale unavailable'),
      row(92, upload: Upload.pending),
      row(1, event: 'reweigh'),
      row(101),
    ];
    for (final result in [check.reconcile(rows), check.reconcile(rows.reversed)]) {
      expect(result.weighed.length, 92);
      expect(result.skipped.length, 3);
      expect(result.missing, ids.skip(95).toSet());
      expect(result.unexpected, {'cow-101'});
      expect(result.conflicts, isEmpty);
      expect(result.pendingEvents.length, 5);
    }
  });

  test('100 different cattle can still leave one missing', () {
    final result = check.reconcile([for (var i = 2; i <= 101; i++) row(i)]);
    expect(result.weighed.length, 99);
    expect(result.missing, {'cow-1'});
    expect(result.unexpected, {'cow-101'});
  });

  test('no reliable list differs from an explicitly empty roster', () {
    final data = [row(1), row(1), row(2, reason: 'In another camp')];
    final open = KraalCheck(job: job).reconcile(data);
    expect(open.weighed, {'cow-1'});
    expect(open.skipped, {'cow-2'});
    expect(open.missing, isNull);
    expect(open.unexpected, isNull);
    final empty = KraalCheck(job: job, expectedIds: []).reconcile(data);
    expect(empty.missing, isEmpty);
    expect(empty.unexpected, {'cow-1', 'cow-2'});
    expect(empty.weighed, isEmpty);
  });

  test('freeze the list, flag incompatible records and exclude rejections', () {
    final source = ['cow-1', 'cow-2', 'cow-3'];
    final session = KraalCheck(job: job, expectedIds: source);
    source.clear();
    final result = session.reconcile([
      row(1),
      row(1, event: 'skip', reason: 'Could not read tag'),
      row(2, upload: Upload.rejected),
      row(3, upload: Upload.pending),
      row(3, event: 'repeat', upload: Upload.pending),
    ]);
    expect(result.weighed, {'cow-3'});
    expect(result.skipped, isEmpty);
    expect(result.conflicts, {'cow-1'});
    expect(result.rejectedEvents, {'event-2'});
    expect(result.missing, {'cow-2'});
    expect(result.pendingEvents, {'event-3', 'repeat'});
  });

  test('fail closed on mixed jobs, invalid skips and reused event IDs', () {
    for (final bad in [
      row(1, scope: (farmId: 'other', sessionId: 'wean')),
      row(1, scope: (farmId: 'north', sessionId: 'next')),
      row(1, reason: ' '),
      row(1, event: ''),
      row(2, event: 'event-1'),
    ]) {
      expect(() => check.reconcile([row(1), bad]), throwsFormatException);
    }
  });
}
