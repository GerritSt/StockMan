import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/record.dart';

/// Which records count, and in what order. Everything else on the farm rests on this.
void main() {
  Record record(
    int n,
    List<Change> changes, {
    String kind = 'x',
    List<String> about = const ['g'],
    String device = 'a',
    Map<String, int> seen = const {},
    String? corrects,
    String? answers,
  }) => Record(
    id: device == 'a' ? '$n' : '$device-$n',
    farm: 'farm',
    person: 'anna',
    device: device,
    n: n,
    seen: seen,
    on: const Day('2027-01-04'),
    at: DateTime.utc(2027, 1, 4),
    kind: kind,
    v: 1,
    about: about,
    changes: changes,
    corrects: corrects,
    answers: answers,
  );
  const group = Change('g', What.type, Type.group);

  test('a kind of record that this app does not know still changes the farm', () {
    final farm = Farm([
      record(1, [group, const Change('g', What.camp, 'hill')], kind: 'from-next-year'),
    ]);
    expect(farm.now('g', What.camp), 'hill');
    expect(farm.history('g'), hasLength(1));
  });

  test('a correction takes the place of the old record, not of a later one', () {
    final farm = Farm([
      record(1, [group, const Change('g', What.camp, 'hill')]),
      record(2, [const Change('g', What.camp, 'valley')]),
      record(3, [group, const Change('g', What.camp, 'river')], corrects: '1'),
    ]);
    expect(farm.changes('g', What.camp).map((one) => one.to), ['river', 'valley']);
    expect(farm.history('g'), hasLength(3), reason: 'the old one stays in the history');
  });

  test('a record that is taken back changes nothing any more', () {
    final farm = Farm([
      record(1, [group]),
      record(2, const [], corrects: '1'),
    ]);
    expect(farm.has('g'), isFalse);
    expect(farm.all(Type.group), isEmpty);
  });

  test('the first answer counts', () {
    final farm = Farm([
      record(1, [group]),
      record(2, [const Change('g', What.camp, 'hill')], answers: 'q'),
      record(3, [const Change('g', What.camp, 'river')], answers: 'q'),
    ]);
    expect(farm.now('g', What.camp), 'hill');
    expect(farm.answer('q')!.id, '2');
  });

  test('a weight belongs to the camp of its own moment', () {
    final farm = Farm([
      record(1, [group, const Change('g', What.camp, 'hill')]),
      record(2, const [], kind: 'weigh'),
      record(3, [const Change('g', What.camp, 'valley')]),
      record(4, const [], kind: 'weigh'),
      record(5, const [], corrects: '2', kind: 'weigh'),
    ]);
    Object? campAt(String id) => farm.then(farm.record(id)!, 'g', What.camp);
    expect(['1', '2', '3', '4'].map(campAt), ['hill', 'hill', 'valley', 'valley']);
    expect(campAt('5'), 'hill', reason: 'a correction belongs to the day of the work');
  });

  test('a weight stays in the camp that its phone knew, also when a move arrived first', () {
    final farm = Farm([
      record(1, [group, const Change('g', What.camp, 'hill')]),
      record(2, [const Change('g', What.camp, 'valley')]),
      record(1, const [], device: 'b', seen: {'a': 1}, kind: 'weigh'),
    ]);
    expect(farm.now('g', What.camp), 'valley');
    expect(farm.then(farm.records.last, 'g', What.camp), 'hill');
  });

  test('a record that came twice counts once', () {
    final one = record(1, [group]);
    final farm = Farm([one, one])..take(one);
    expect(farm.records, hasLength(1));
    expect(farm.all(Type.group), ['g']);
  });

  test('an animal that two phones added has one history', () {
    final same = [const Change('b', What.sameAs, 'g'), const Change('b', What.left, 'same')];
    final farm = Farm([
      record(1, [group]),
      record(2, const [Change('b', What.type, Type.group)], about: ['b']),
      record(3, const []),
      record(4, const [], about: ['b']),
      record(5, same, about: ['g', 'b']),
    ]);
    expect(farm.history('g').map((one) => one.id), ['1', '2', '3', '4', '5']);
    expect(farm.all(Type.group), ['g']);
    expect(farm.history('b'), hasLength(3));
  });

  test('a thing that left is not on the farm, and its history stays', () {
    final farm = Farm([
      record(1, [group]),
      record(2, [const Change('g', What.left, 'removed')]),
    ]);
    expect(farm.has('g'), isFalse);
    expect(farm.history('g'), hasLength(2));
  });
}
