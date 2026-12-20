import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../features/activities/activity_book.dart';
import '../features/activities/journal.dart';
import '../models/cattle_document.dart';
import '../models/cattle_profile.dart';
import '../models/farmer_profile.dart';
import '../models/treatment_log.dart';
import '../models/weight_log.dart';
import '../providers/stock_data.dart';

enum DemoUser {
  owner(
    'stockman-sample-only',
    'Johan',
    'Farm owner',
    'Full access, including farm setup',
  ),
  manager(
    'demo-manager',
    'Pieter',
    'Farm manager',
    'Manage camps, cattle and activities',
  ),
  worker(
    'demo-worker',
    'Thabo',
    'Farm worker',
    'View cattle and record activities',
  );

  const DemoUser(this.id, this.name, this.role, this.access);
  final String id, name, role, access;
}

typedef _Row = Map<String, dynamic>;

_Row _seed() {
  final camps = ['Ridge', 'Valley', 'River'];
  final cattle = <_Row>[];
  for (final camp in camps) {
    for (final (i, tag)
        in (camp == 'River' ? ['R-12', 'R-13'] : ['0017', '17', 'B-04', 'A-27'])
            .indexed) {
      cattle.add({
        'id': '$camp-${'abcd'[i]}',
        'farm_id': camp == 'River' ? 'south' : 'north',
        'camp_id': camp,
        'tag_number': tag,
        'tag_colour': ['Blue', 'Yellow', 'Blue', 'Green'][i],
        'sex': ['Cow', 'Heifer', 'Bull', 'Steer'][i],
        'breed': {i.isEven ? 'Bonsmara' : 'Angus': 100.0},
        'group_name': camp == 'Ridge' ? 'Group 1' : 'Group 2',
        'birth_date': '202${i + 1}-03-12',
      });
    }
  }
  return {
    'people': [
      for (final u in DemoUser.values)
        {
          'id': u.id,
          'name': u.name,
          'surname': 'Demo',
          'email': '${u.name.toLowerCase()}@example.invalid',
          'phone': '0000000000',
        },
    ],
    'farms': [
      {
        'id': 'north',
        'name': 'Sample Farm',
        'type': 'Cattle',
        'size': 480,
        'location': '-28.52,27.24',
      },
      {
        'id': 'south',
        'name': 'River Farm',
        'type': 'Cattle',
        'size': 160,
        'location': '-28.57,27.28',
      },
    ],
    'camps': [
      for (final (i, camp) in camps.indexed)
        {
          'id': camp,
          'farm_id': i == 2 ? 'south' : 'north',
          'name': camp,
          'size': [200, 280, 160][i],
          'location': '-28.5$i,27.2$i',
        },
    ],
    'animals': cattle,
    'weights': [
      for (final (i, animal) in cattle.indexed)
        {
          'id': 'w$i',
          'cattle_id': animal['id'],
          'date': '2026-10-01',
          'weight': 320 + i * 9,
        },
    ],
    'treatments': [
      {
        'id': 't1',
        'cattle_id': 'Ridge-a',
        'date': '2026-09-10',
        'treatment_name': 'Routine vaccination',
      },
    ],
    'documents': [],
    'changes': [],
  };
}

/// One fictional business on this device. Shared farm records, separate
/// personal profiles and activity journals. No network client or credentials.
class DemoStore {
  DemoStore._(this._dir, this._state);
  final Directory _dir;
  _Row _state;
  Future<void> _tail = Future.value();

  static Future<DemoStore> open(Directory support) async {
    final dir = Directory('${support.path}/stockman-demo-v1');
    final file = File('${dir.path}/farm.json');
    if (await file.exists()) {
      final state = jsonDecode(await file.readAsString()) as _Row;
      for (final table in _seed().keys) {
        if (state[table] is! List) {
          throw const FormatException('Invalid demo data');
        }
      }
      return DemoStore._(dir, state);
    }
    await dir.create(recursive: true);
    final store = DemoStore._(dir, _seed());
    // Preserve the original Activities-only Demo as Johan's history.
    final prior = PhoneJournal.fileFor(support, DemoUser.owner.id);
    if (await prior.exists()) {
      await prior.copy(PhoneJournal.fileFor(dir, DemoUser.owner.id).path);
    }
    await store._save(store._state);
    return store;
  }

  Future<void> _save(_Row state) async {
    final pending = File('${_dir.path}/farm.tmp');
    await pending.writeAsString(jsonEncode(state), flush: true);
    await pending.rename('${_dir.path}/farm.json');
    _state = state;
  }

  Future<void> _write(void Function(_Row) edit) {
    final result = _tail.then((_) async {
      final next = jsonDecode(jsonEncode(_state)) as _Row;
      edit(next);
      await _save(next);
    });
    _tail = result.catchError((Object _) {});
    return result;
  }

  // Only available from the signed-out chooser, after confirmation.
  Future<void> reset() async {
    await _tail;
    await _save(_seed());
    await for (final entry in _dir.list(followLinks: false)) {
      if (entry is File && entry.uri.pathSegments.last != 'farm.json') {
        await entry.delete();
      }
    }
  }
}

List<_Row> _rows(_Row state, String table) =>
    (state[table] as List).cast<_Row>();
_Row _one(_Row state, String table, String id) =>
    _rows(state, table).singleWhere((r) => r['id'] == id);

class DemoData implements StockData {
  DemoData(this.store, this.user);
  final DemoStore store;
  final DemoUser user;
  _Row get _state => store._state;

  Future<ActivityBook> openBook() => ActivityBook.open(
    user.id,
    PhoneJournal(PhoneJournal.fileFor(store._dir, user.id)),
  );

  @override
  bool get canManageFarms => user == DemoUser.owner;
  @override
  bool get canManageCamps => user != DemoUser.worker;
  @override
  bool get canManageHerd => user != DemoUser.worker;

  void _require(bool allowed) {
    if (!allowed) throw StateError('Unavailable for this demo user.');
  }

  List<Map<String, dynamic>> get changes =>
      _rows(_state, 'changes').reversed.toList();
  Future<void> _edit(
    bool allowed,
    String label,
    void Function(_Row) change,
  ) async {
    _require(allowed);
    await store._write((next) {
      change(next);
      _rows(next, 'changes').add({
        'actor': user.name,
        'label': label,
        'time': DateTime.now().toIso8601String(),
      });
    });
  }

  @override
  Future<Farmer> getFarmer(String authUID) async {
    _require(user.id == authUID);
    return Farmer.fromJson(
      _one(_state, 'people', authUID),
      farms: await getFarms(authUID),
    );
  }

  @override
  Future<void> addFarmer(Farmer farmer) async {
    _require(user.id == farmer.id);
    await store._write(
      (next) => _one(
        next,
        'people',
        user.id,
      ).addAll(farmer.toJson()..remove('profile_image_url')),
    );
  }

  Farm _farm(_Row r) => Farm.fromJson(
    r,
    camps: _rows(
      _state,
      'camps',
    ).where((c) => c['farm_id'] == r['id']).map(Camp.fromJson).toList(),
    cattle: _rows(
      _state,
      'animals',
    ).where((a) => a['farm_id'] == r['id']).map(Cattle.fromJson).toList(),
  );

  @override
  Future<List<Farm>> getFarms(String farmerId) async {
    _require(user.id == farmerId);
    return _rows(_state, 'farms').map(_farm).toList();
  }

  @override
  Future<Farm> createFarm(String farmerId, Farm farm) async {
    final row = farm.toJson()..['id'] = const Uuid().v4();
    await _edit(
      canManageFarms && farmerId == user.id,
      'Added farm · ${farm.name}',
      (s) => _rows(s, 'farms').add(row),
    );
    return _farm(row);
  }

  @override
  Future<Farm> updateFarm(Farm farm) async {
    await _edit(
      canManageFarms,
      'Edited farm · ${farm.name}',
      (s) => _one(s, 'farms', farm.id).addAll(farm.toJson()),
    );
    return _farm(farm.toJson());
  }

  @override
  Future<void> deleteFarm(String farmId) async {
    final name = _one(_state, 'farms', farmId)['name'];
    await _edit(canManageFarms, 'Removed farm · $name', (s) {
      _rows(s, 'farms').remove(_one(s, 'farms', farmId));
      _rows(s, 'camps').removeWhere((c) => c['farm_id'] == farmId);
      _removeAnimals(s, (a) => a['farm_id'] == farmId);
    });
  }

  @override
  Future<List<Camp>> getCamps(String farmId) async =>
      _farm(_one(_state, 'farms', farmId)).camps;
  @override
  Future<Camp> createCamp(String farmId, Camp camp) async {
    final row = {...camp.toJson(), 'id': const Uuid().v4(), 'farm_id': farmId};
    await _edit(canManageCamps, 'Added camp · ${camp.name}', (s) {
      _one(s, 'farms', farmId);
      _rows(s, 'camps').add(row);
    });
    return Camp.fromJson(row);
  }

  @override
  Future<Camp> updateCamp(Camp camp) async {
    await _edit(
      canManageCamps,
      'Edited camp · ${camp.name}',
      (s) => _one(s, 'camps', camp.id).addAll(camp.toJson()),
    );
    return camp;
  }

  @override
  Future<void> deleteCamp(String campId) async {
    final name = _one(_state, 'camps', campId)['name'];
    await _edit(canManageCamps, 'Removed camp · $name', (s) {
      if (_rows(s, 'animals').any((a) => a['camp_id'] == campId)) {
        throw StateError('Only empty demo camps can be removed.');
      }
      _rows(s, 'camps').remove(_one(s, 'camps', campId));
    });
  }

  void _checkCamp(_Row s, String farmId, String campId) =>
      _require(_one(s, 'camps', campId)['farm_id'] == farmId);

  @override
  Future<List<Cattle>> getCattle({
    required String farmId,
    required String campId,
  }) async {
    _checkCamp(_state, farmId, campId);
    return _rows(_state, 'animals')
        .where((a) => a['camp_id'] == campId && a['farm_id'] == farmId)
        .map(Cattle.fromJson)
        .toList();
  }

  @override
  Future<String> addCattle({
    required String farmId,
    required String campId,
    required Cattle cattle,
  }) async {
    final id = const Uuid().v4();
    await _edit(canManageHerd, 'Added animal · ${cattle.tagNumber}', (s) {
      _checkCamp(s, farmId, campId);
      _rows(s, 'animals').add({
        ...cattle.toJson(),
        'id': id,
        'farm_id': farmId,
        'camp_id': campId,
      });
    });
    return id;
  }

  @override
  Future<void> updateCattle({
    required String cattleId,
    required Cattle cattle,
  }) => _edit(
    canManageHerd && cattle.id == cattleId,
    'Edited animal · ${cattle.tagNumber}',
    (s) {
      final row = _one(s, 'animals', cattleId);
      _require(
        row['farm_id'] == cattle.farmId && row['camp_id'] == cattle.campId,
      );
      row
        ..clear()
        ..addAll({
          ...cattle.toJson(),
          'id': cattleId,
          'farm_id': cattle.farmId,
          'camp_id': cattle.campId,
        });
    },
  );

  void _removeAnimals(_Row s, bool Function(_Row) match) {
    final ids = _rows(s, 'animals').where(match).map((a) => a['id']).toSet();
    for (final table in ['weights', 'treatments', 'documents']) {
      _rows(s, table).removeWhere((r) => ids.contains(r['cattle_id']));
    }
    _rows(s, 'animals').removeWhere(match);
  }

  @override
  Future<void> deleteCattle({
    required String farmId,
    required String campId,
    required String cattleId,
  }) async {
    final tag = _one(_state, 'animals', cattleId)['tag_number'];
    await _edit(canManageHerd, 'Removed animal · $tag', (s) {
      final row = _one(s, 'animals', cattleId);
      _require(row['farm_id'] == farmId && row['camp_id'] == campId);
      _removeAnimals(s, (a) => a['id'] == cattleId);
    });
  }

  Iterable<_Row> _history(String table, String id) =>
      _rows(_state, table).where((r) => r['cattle_id'] == id);
  @override
  Future<List<WeightLog>> getWeightLogs({required String cattleId}) async =>
      _history('weights', cattleId).map(WeightLog.fromJson).toList()
        ..sort((a, b) => a.date.compareTo(b.date));
  @override
  Future<String> addWeightLog({required WeightLog weightLog}) async {
    final id = const Uuid().v4();
    await _edit(canManageHerd, 'Recorded weight · ${weightLog.weight} kg', (s) {
      _one(s, 'animals', weightLog.cattleId);
      _rows(s, 'weights').add({...weightLog.toJson(), 'id': id});
    });
    return id;
  }

  @override
  Future<List<TreatmentLog>> getTreatmentLogs({
    required String cattleId,
  }) async =>
      _history('treatments', cattleId).map(TreatmentLog.fromJson).toList();

  File _file(String key) {
    _require(RegExp(r'^[a-f0-9-]+\.(pdf|png|jpg|jpeg|photo)$').hasMatch(key));
    return File('${store._dir.path}/$key');
  }

  @override
  Future<List<CattleDocument>> getDocuments({required String cattleId}) async =>
      _history('documents', cattleId).map(CattleDocument.fromJson).toList();
  @override
  Future<CattleDocument> uploadDocument({
    required String farmId,
    required String cattleId,
    required File file,
    required String documentType,
    String? title,
  }) async {
    _require(
      canManageHerd && _one(_state, 'animals', cattleId)['farm_id'] == farmId,
    );
    final id = const Uuid().v4();
    final key = '$id.${file.path.split('.').last.toLowerCase()}';
    final doc = CattleDocument(
      id: id,
      cattleId: cattleId,
      type: documentType,
      filePath: key,
      title: title,
      uploadedAt: DateTime.now(),
    );
    await file.copy(_file(key).path);
    await _edit(canManageHerd, 'Attached document', (s) {
      _one(s, 'animals', cattleId);
      _rows(s, 'documents').add({
        ...doc.toJson(),
        'id': id,
        'uploaded_at': doc.uploadedAt.toIso8601String(),
      });
    });
    return doc;
  }

  @override
  Future<String> getDocumentUrl(String filePath, {int expiresIn = 3600}) async {
    _require(_rows(_state, 'documents').any((d) => d['file_path'] == filePath));
    return _file(filePath).uri.toString();
  }

  @override
  ImageProvider avatar(String url) => FileImage(_file(url));
  @override
  Future<String> uploadProfileImage(String userId, File imageFile) async {
    _require(user.id == userId);
    final key = '${const Uuid().v4()}.photo';
    await imageFile.copy(_file(key).path);
    return key;
  }

  @override
  Future<void> deleteProfileImage(String imageUrl) async {
    // Keep the previous image until the profile change commits.
  }
  @override
  Future<void> updateProfileImageUrl(String userId, String? imageUrl) async {
    _require(user.id == userId);
    final prior =
        _one(_state, 'people', userId)['profile_image_url'] as String?;
    await store._write(
      (s) => _one(s, 'people', userId)['profile_image_url'] = imageUrl,
    );
    if (prior != null && prior != imageUrl && await _file(prior).exists()) {
      await _file(prior).delete();
    }
  }
}
