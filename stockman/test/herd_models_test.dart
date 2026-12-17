import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/src/models/calving.dart';
import 'package:stockman/src/models/cattle_profile.dart';
import 'package:stockman/src/models/weight_log.dart';

void main() {
  test('tag formatting and farm assignment survive a database read', () {
    final cow = Cattle.fromJson({
      'id': 'cow-1',
      'tag_number': '0017',
      'camp_id': 'north',
      'farm_id': 'demo',
    });
    expect(cow.toJson()['tag_number'], '0017');
    expect(cow.campId, 'north');
    expect(cow.farmId, 'demo');
    expect(cow.status, 'alive');
    expect(cow.currentPregnancyStatus, 'unknown');
  });

  test('weight payload preserves kilograms, animal and local calendar day', () {
    final log = WeightLog(
      id: 'sample',
      cattleId: 'cow-1',
      date: DateTime(2026, 12, 17, 0, 5),
      weight: 348.5,
    );
    final data = log.toJson();
    expect(data['date'], '2026-12-17');
    expect(data['cattle_id'], 'cow-1');
    expect(WeightLog.fromJson(data).weight, 348.5);
  });

  test('calving links a cow and calf without requiring a pregnancy record', () {
    final event = Calving.fromJson({
      'cow_id': 'cow-1',
      'calf_id': 'calf-2',
      'calving_date': '2026-12-17',
    });
    expect(event.toJson()['cow_id'], 'cow-1');
    expect(event.toJson()['calf_id'], 'calf-2');
    expect(event.toJson().containsKey('pregnancy_id'), isFalse);
  });
}
