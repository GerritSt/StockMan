import '../../farm/farm.dart';
import '../../farm/record.dart';
import '../../farm/vet_visit.dart';
import 'count_words.dart';
import 'day_words.dart';

/// The words around a visit of the vet.

/// What was done, as it stands on its button.
String vetWorkWords(VetWork work) => switch (work) {
  VetWork.pregnancy => 'Pregnancy check',
  VetWork.sick => 'Sick animal',
  VetWork.blood => 'Blood test',
  VetWork.vaccination => 'Vaccination',
  VetWork.bull => 'Bull test',
  VetWork.advice => 'Advice',
};

/// Such as "Blood test, advice".
String vetDoneWords(VetVisit visit) {
  final words = visit.done.map(vetWorkWords).join(', ').toLowerCase();
  return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
}

/// The last day without slaughter after [days], such as "until 18 Jan".
String untilWords(int days, {required Day on, required Day today}) =>
    days == 0 ? '0 days' : 'until ${dayWords(on.plus(days), today: today)}';

/// What a record of a visit or of its report says, as a title and small lines. The history of an [animal]
/// tells everything. The Work page and the news also say how many cattle it was about.
(String, List<String>) visitWords(Farm farm, Record record, {String? animal, required Day today}) {
  final about = record.kind == 'vet-visited' ? record.id : record.data['visit']! as String;
  final visit = farm.vetVisit(about) ?? VetVisit(record);
  if (record.kind != 'vet-visited') {
    return switch (record.data['report']) {
      'photo' => ('Report from ${visit.vet} added', const []),
      _ => ('No report from ${visit.vet}', const []),
    };
  }
  final done = vetDoneWords(visit), medicine = visit.medicine;
  if (animal == null) {
    return (
      'Vet\'s visit, ${visit.vet}',
      ['$done${visit.cattle == 0 ? '' : ', ${cattleWords(visit.cattle)}'}'],
    );
  }
  return (
    'Vet\'s visit',
    [
      '${visit.vet}, ${done.toLowerCase()}',
      visit.said,
      if (medicine.isNotEmpty) '$medicine given',
      if (medicine.isNotEmpty && visit.noSlaughter > 0)
        'No slaughter ${untilWords(visit.noSlaughter, on: visit.on, today: today)}',
    ],
  );
}
