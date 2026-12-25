import 'dart:convert';
import 'dart:typed_data';

import 'farm.dart';
import 'farm_book.dart';
import 'medicine.dart';
import 'people.dart';
import 'problems.dart';
import 'record.dart';

/// What a vet can do on a visit, in the order of the buttons.
enum VetWork { pregnancy, sick, blood, vaccination, bull, advice }

/// Whether the vet's report is there: as a photo, still to come, or not at all.
enum VetReport { photo, later, none }

/// One visit of the vet. Its report can come days later, and then stands in a record of its own.
class VetVisit {
  VetVisit(this.record, [this._report]);

  final Record record;

  /// The record with the report that came later. Null when there is none.
  final Record? _report;

  String get id => record.id;
  String get vet => record.data['vet'] as String;
  Day get on => record.on;
  List<VetWork> get done => [
    for (final work in record.data['done'] as List) VetWork.values.asNameMap()[work] ?? VetWork.advice,
  ];

  /// How many cattle it was about. A visit for advice can be about none.
  int get cattle => record.data['cattle'] as int;

  /// What the vet said, and the medicine that was given. Empty when there was none.
  String get said => record.data['said'] as String? ?? '';
  String get medicine => record.data['name'] as String? ?? '';
  int get noSlaughter => record.data['noSlaughter'] as int? ?? 0;

  VetReport get report => VetReport.values.byName((_report ?? record).data['report'] as String);

  /// The photo of the report, the way the phone made it.
  late final Uint8List? photo = switch ((_report ?? record).data['photo']) {
    final String text => base64Decode(text),
    _ => null,
  };
}

extension VetVisits on Farm {
  /// Every visit, the last one first.
  List<VetVisit> get vetVisits => worked('vet visits', () {
    final reports = <String, Record>{}, visits = <Record>[];
    for (final record in records) {
      if (record.corrects != null || wasTakenBack(record)) continue;
      if (record.kind == 'vet-visited') visits.add(record);
      if (record.kind == 'vet-report-added') {
        // Two phones without signal can both answer. A photo then counts, whoever said there is none.
        final visit = record.data['visit']! as String;
        if (reports[visit]?.data['photo'] == null) reports[visit] = record;
      }
    }
    // A visit of last week that is written down today stands at last week.
    final order = visits.reversed.indexed.toList()
      ..sort((a, b) {
        final byDay = b.$2.on.text.compareTo(a.$2.on.text);
        return byDay != 0 ? byDay : a.$1.compareTo(b.$1);
      });
    return [for (final (_, visit) in order) VetVisit(visit, reports[visit.id])];
  });

  VetVisit? vetVisit(String id) => vetVisits.where((one) => one.id == id).firstOrNull;

  /// The names to pick from, the last one first.
  List<String> get vets => {for (final visit in vetVisits) visit.vet}.take(3).toList();
}

/// As many characters as one photo may have in the diary, so that it can still be sent to another phone.
const _largestPhoto = 900 * 1000;

extension VetVisitActions on FarmBook {
  /// Writes down a visit. Medicine that the vet gave keeps the [cattle] from slaughter in the same way as the
  /// farmer's own.
  Future<Record> saveVisit({
    required String vet,
    required Set<VetWork> done,
    List<String> cattle = const [],
    String said = '',
    String medicine = '',
    int noSlaughter = 0,
    required VetReport report,
    Uint8List? photo,
    Day? on,
  }) => save(Act.recordWork, (farm) {
    if (vet.trim().isEmpty || done.isEmpty) throw FarmProblem.empty;
    if (!cattle.every(farm.has)) throw FarmProblem.gone;
    final given = cattle.isNotEmpty && medicine.trim().isNotEmpty, day = on ?? today;
    final product = given ? productCalled(farm, medicine, use: Use.treat, noSlaughter: noSlaughter) : null;
    return Entry(
      'vet-visited',
      on: day,
      about: [...cattle, ?product?.id],
      data: {
        'vet': vet.trim(),
        'done': [
          for (final work in VetWork.values)
            if (done.contains(work)) work.name,
        ],
        'cattle': cattle.length,
        if (said.trim().isNotEmpty) 'said': said.trim(),
        if (product != null) ...{
          usedProduct: product.id,
          'name': medicine.trim(),
          'noSlaughter': noSlaughter,
        },
        ..._reportOf(report, photo),
      },
      changes: [
        ...?product?.changes,
        if (product != null && noSlaughter > 0)
          for (final animal in cattle) Change(animal, What.noSlaughterUntil, day.plus(noSlaughter).text),
      ],
    );
  });

  /// The report that was still to come: its [photo], or null when there won't be one.
  Future<Record> addReport(String visit, Uint8List? photo) => save(Act.recordWork, (farm) {
    final now = farm.vetVisit(visit);
    if (now == null) throw FarmProblem.gone;
    // Another phone can have added it first.
    if (now.report != VetReport.later) throw FarmProblem.alreadyDone;
    return Entry(
      'vet-report-added',
      data: {'visit': visit, ..._reportOf(photo == null ? VetReport.none : VetReport.photo, photo)},
    );
  });

  Data _reportOf(VetReport report, Uint8List? photo) {
    if ((report == VetReport.photo) != (photo != null)) throw FarmProblem.empty;
    final text = photo == null ? null : base64Encode(photo);
    if (text != null && text.length > _largestPhoto) throw FarmProblem.photoTooLarge;
    return {'report': report.name, 'photo': ?text};
  }
}
