import '../farm.dart';
import '../groups.dart';
import '../record.dart';
import '../sessions.dart';
import 'list_animal.dart';
import 'list_check.dart';
import 'list_weight.dart';
import 'old_weights.dart';
import 'reading_plan.dart';

/// Where the record of a load keeps what it knows of the list. Its other parts are those of any cattle that
/// are added, so an app that doesn't know lists shows them as cattle that were added.
const listPart = 'list';

/// One list that was loaded. Its receipt says what was in it, so the load can be taken back, and questions
/// that were left open can be answered later.
class ListLoad {
  ListLoad._(this._farm, this.id, this.records);

  final Farm _farm;
  final String id;

  /// The first one has the receipt. Later ones come from answers.
  final List<Record> records;

  Record get _first => records.first;
  Data get _receipt => _first.data[listPart]! as Data;

  /// The name of the file.
  String get file => _receipt['file'] as String;
  Day get on => _first.on;
  ReadingPlan get plan => ReadingPlan.fromData(_receipt['plan'] as Data);

  Map<String, String> get answers => {
    for (final record in records) ...((record.data[listPart]! as Data)['answers'] as Map? ?? const {}).cast(),
  };

  /// The records that brought its old weights. These can go without the cattle.
  List<Record> get weightRecords => [
    for (final record in records)
      if (_ofWeights(record)) record,
  ];

  static bool _ofWeights(Record record) => record.kind == weightsLoaded || record.kind == oldWeights;

  Set<String> get _loaded => {
    for (final record in records)
      if (!_ofWeights(record)) ...record.about,
  };

  /// The cattle of this load that are in the herd now.
  List<String> get cattle => _loaded.where(_farm.has).toList();

  /// How many old weights it brought. One that was found wrong later doesn't count.
  int get weights => weightRecords.fold(0, (sum, record) => sum + _farm.oldWeightsIn(record).length);

  /// What still waits. A row whose animal came into the herd in another way asks nothing any more.
  ListCheck get check => ListCheck(_farm, waitingRows, weights: waitingWeights, answers: answers);

  List<ListAnimal> get waitingRows => [
    for (final row in _receipt['waiting'] as List? ?? const []) ListAnimal.fromData(row as Data),
  ];

  List<ListWeight> get waitingWeights => [
    for (final record in records)
      for (final weight in (record.data[listPart]! as Data)['waitingWeights'] as List? ?? const [])
        switch (ListWeight.fromData(weight as Data)) {
          // Its tag can be another one by now.
          final one when one.animal != null => one.of(
            one.animal!,
            tag: _farm.now(one.animal!, What.tag) as String? ?? '',
          ),
          final one => one,
        },
  ];

  /// The groups that this load made.
  Iterable<String> get groupsMade => [
    for (final record in records)
      for (final change in record.changes)
        if (change.what == What.type && change.to == Type.group) change.of,
  ];

  /// Until something is recorded for one of its cattle. Putting them in a group doesn't count, and neither does
  /// an old weight that was taken back.
  bool get canTakeBack {
    final all = _loaded;
    bool isNoWork(Record one) =>
        loadOf(_farm.original(one)) == id ||
        one.kind == 'cattle-sorted' ||
        one.kind == oldWeightWrong ||
        _ofWeights(one) && _farm.wasTakenBack(one);
    return all.every((animal) => _farm.history(animal).every(isNoWork)) &&
        !_farm.sessions.any((session) => session.animals.any(all.contains));
  }

  /// A group stays when someone used it for other cattle, moved it or gave it another name.
  bool isUsedNow(String group) {
    final own = {...cattle};
    return _farm.group(group)!.cattle.any((animal) => !own.contains(animal.id)) ||
        _farm.changes(group, What.camp).isNotEmpty ||
        _farm.changes(group, What.name).length > 1;
  }
}

/// The ID of the load that a record is a part of. Null for any other record.
String? loadOf(Record record) => (record.data[listPart] as Data?)?['load'] as String?;

extension Loads on Farm {
  /// Every list that is loaded and was not taken back, the newest first.
  List<ListLoad> get loads => worked('loads', () {
    final byLoad = <String, List<Record>>{};
    for (final record in records) {
      if (record.data[listPart] case {'load': final String load}) {
        if (record.corrects == null && latest(record) == record) (byLoad[load] ??= []).add(record);
      }
    }
    return [
      for (final MapEntry(key: id, value: records) in byLoad.entries.toList().reversed)
        if ((records.first.data[listPart]! as Data)['file'] != null) ListLoad._(this, id, records),
    ];
  });

  /// The load that a record is a part of. Null for any other record, and after the load was taken back.
  ListLoad? loadWith(Record record) =>
      worked('loads by id', () => {for (final load in loads) load.id: load})[loadOf(record)];

  /// The rows that are in the herd without a tag. Loading the list again must not add them twice.
  List<RowMark> get loadedRows => worked('loaded rows', () {
    return [
      for (final load in loads)
        for (final record in load.records)
          for (final MapEntry(key: animal, value: row) in _rowsOf(record).entries)
            if (has(animal) && row['mark'] != null)
              (id: '${row['sheet']}:${row['row']}', mark: row['mark']! as String, animal: animal),
    ];
  });

  /// The rows that the farmer left out before.
  List<RowMark> get leftOutRows => worked('left out rows', () {
    return [
      for (final load in loads)
        for (final record in load.records)
          for (final row in (record.data[listPart]! as Data)['out'] as List? ?? const [])
            (id: (row as Data)['id']! as String, mark: row['mark']! as String, animal: null),
    ];
  });

  /// Which row of which list an animal came from. Null when it was not loaded.
  ({String file, String sheet, int row})? rowOf(Record record, String animal) {
    final row = _rowsOf(record)[animal];
    return row == null
        ? null
        : (file: fileOf(record)!, sheet: row['sheet'] as String, row: row['row'] as int);
  }

  /// The name of the file that a record came from. Null for any other record.
  String? fileOf(Record record) => _files[loadOf(record)];

  Map<String, String> get _files => worked('files', () {
    return {
      for (final record in records)
        if (record.data[listPart] case {'load': final String load, 'file': final String file}) load: file,
    };
  });

  Map<String, Data> _rowsOf(Record record) =>
      ((record.data[listPart] as Data?)?['rows'] as Map? ?? const {}).cast();

  /// What the app has no place of its own for, by the name the farmer gave it.
  Map<String, String> detailsOf(String animal) => (now(animal, What.details) as Map? ?? const {}).cast();
}
