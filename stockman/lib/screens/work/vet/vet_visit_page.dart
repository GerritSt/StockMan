import 'dart:typed_data';

import 'package:flutter/material.dart' hide FormField;

import '../../../farm/cattle.dart';
import '../../../farm/farm.dart';
import '../../../farm/medicine.dart';
import '../../../farm/people.dart';
import '../../../farm/record.dart';
import '../../../farm/undo.dart';
import '../../../farm/vet_visit.dart';
import '../../../words/words.dart';
import '../../farm/pick_cattle.dart';
import '../../farm_scope.dart';
import '../../look/choices.dart';
import '../../look/form_rows.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';
import '../../look/undo_bar.dart';
import '../../look/word_button.dart';
import '../../words/count_words.dart';
import '../../words/vet_words.dart';
import 'confirm_medicine.dart';
import 'report_photo.dart';

/// Writes down a visit of the vet: who came, what was done with which cattle, and the report.
Future<void> openVetVisit(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VetVisitPage()));

class VetVisitPage extends StatefulWidget {
  const VetVisitPage({super.key});

  @override
  State<VetVisitPage> createState() => _VetVisitPageState();
}

/// The choices that are no name of a vet or a medicine.
const _another = 'another', _none = 'none';

class _VetVisitPageState extends State<VetVisitPage> {
  final _newVet = TextEditingController(), _said = TextEditingController();
  final _newMedicine = TextEditingController(), _days = TextEditingController();
  late final _typed = [_newVet, _said, _newMedicine, _days];

  /// What was picked: a name, or one of the words above.
  String? _pickedVet;
  String _pickedMedicine = _none;
  final _done = <VetWork>{};
  List<String> _cattle = const [];
  VetReport? _report;
  Uint8List? _photo;
  Day? _day;

  @override
  void initState() {
    super.initState();
    for (final one in _typed) {
      one.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final one in _typed) {
      one.dispose();
    }
    super.dispose();
  }

  Farm get _farm => FarmScope.of(context).farm;
  Day get _today => FarmScope.of(context).book.today;
  Day get _on => _day ?? _today;

  /// Without a vet to pick from, the name is typed at once.
  bool get _typesVet => _farm.vets.isEmpty || _pickedVet == _another;
  String get _vet => _typesVet ? _newVet.text.trim() : _pickedVet ?? '';

  /// Medicine is given to cattle, so without them there is none.
  bool get _gave => _cattle.isNotEmpty && _pickedMedicine != _none;
  String get _medicine => _pickedMedicine == _another ? _newMedicine.text.trim() : _pickedMedicine;
  int? get _noSlaughter => int.tryParse(_days.text.trim());

  /// What the button asks for, or null when everything is there.
  String? get _missing {
    if (_vet.isEmpty) return tr('Who was the vet?');
    if (_done.isEmpty) return tr('Choose what was done');
    if (_gave && _medicine.isEmpty) return tr('Type the medicine');
    if (_gave && _noSlaughter == null) return tr('Enter the days no slaughter');
    if (_report == null) return tr('Add the report, or say when');
    return null;
  }

  Future<void> _pick() async {
    final picked = await pickCattle(
      context,
      title: tr('Which cattle?'),
      cattle: [
        for (final animal in _farm.cattle)
          if (!animal.isMissing) animal,
      ],
      ticked: _cattle,
      noneIsFine: true,
      button: (ticked) =>
          ticked == 0 ? tr('No cattle, only a visit') : tr('Use {cattle}', {'cattle': cattleWords(ticked)}),
    );
    if (picked != null && mounted) setState(() => _cattle = picked);
  }

  Future<void> _takePhoto() async {
    final photo = await askReportPhoto(context);
    if (photo != null && mounted) {
      setState(() {
        _photo = photo;
        _report = VetReport.photo;
      });
    }
  }

  void _setMedicine(String medicine) => setState(() {
    _pickedMedicine = medicine;
    // The label was typed before. Someone else's bottle has another one.
    final known = _farm.productsTo(Use.treat).where((one) => one.name == medicine).firstOrNull;
    _days.text = known == null ? '' : '${known.label.noSlaughter}';
  });

  Future<void> _save() async {
    final book = FarmScope.of(context).book;
    final page = Navigator.of(context), say = ScaffoldMessenger.of(context), vet = _vet;
    if (_gave) {
      final sure = await confirmVetMedicine(
        context,
        cattle: [for (final id in _cattle) ?_farm.animal(id)],
        medicine: _medicine,
        vet: vet,
        until: untilWords(_noSlaughter!, on: _on, today: _today),
      );
      if (!sure) return;
    }
    final record = await book.saveVisit(
      vet: vet,
      done: _done,
      cattle: _cattle,
      said: _said.text,
      medicine: _gave ? _medicine : '',
      noSlaughter: _gave ? _noSlaughter! : 0,
      report: _report!,
      photo: _photo,
      on: _on,
    );
    page.pop();
    showUndo(say, tr('Visit of {vet} saved', {'vet': vet}), () => book.undo(record));
  }

  String _tag(String animal) => switch (_farm.animal(animal)?.tag) {
    null || '' => tr('an animal without a tag'),
    final tag => tag,
  };

  @override
  Widget build(BuildContext context) {
    final missing = _missing, mayRecord = FarmScope.of(context).can(Act.recordWork);
    return Scaffold(
      appBar: FarmHeader(tr('Vet\'s visit')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                children: [
                  ..._whoAndWhat,
                  _whichCattle,
                  FormField(tr('The vet said'), _said, hint: tr('In a few words'), most: 120),
                  if (_cattle.isNotEmpty) ..._whichMedicine,
                  _whichReport,
                  WhenLine(today: _today, day: _on, onDay: (day) => setState(() => _day = day)),
                ],
              ),
            ),
            const DoubleLine(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 8),
              child: SaveButton(
                missing ??
                    tr('Save the visit{switch}', {
                      'switch': switch (_cattle.length) {
                        0 => '',
                        1 => tr(' for {tag}', {'tag': _tag(_cattle.single)}),
                        final n => tr(' for {cattle}', {'cattle': cattleWords(n)}),
                      },
                    }),
                onSave: missing == null && mayRecord ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> get _whoAndWhat {
    final vets = _farm.vets;
    return [
      if (vets.isNotEmpty)
        FormLine(
          tr('Vet'),
          child: Choices<String>(
            {for (final vet in vets) vet: vet, _another: tr('Another')},
            inRow: 2,
            picked: _pickedVet,
            onPicked: (vet) => setState(() => _pickedVet = vet),
          ),
        ),
      if (_typesVet)
        FormField(
          vets.isEmpty ? tr('Vet') : tr('Name'),
          _newVet,
          hint: tr('Name of the vet'),
          most: 30,
          names: true,
        ),
      FormLine(
        tr('What was done'),
        child: BoxGrid(
          inRow: 2,
          gap: 5,
          children: [
            // More than one can be picked.
            for (final work in VetWork.values)
              Choices<VetWork>(
                {work: vetWorkWords(work)},
                picked: _done.contains(work) ? work : null,
                onPicked: (_) => setState(() => _done.remove(work) || _done.add(work)),
              ),
          ],
        ),
      ),
    ];
  }

  Widget get _whichCattle => FormLine(
    tr('Cattle'),
    child: PickLine.of(
      _cattle.isEmpty ? null : TagsOf([for (final id in _cattle) ?_farm.animal(id)]),
      what: tr('the cattle'),
      onPick: _pick,
    ),
  );

  List<Widget> get _whichMedicine => [
    FormLine(
      tr('Medicine given'),
      child: Choices<String>(
        {
          for (final product in _farm.productsTo(Use.treat).take(4)) product.name: product.name,
          _another: tr('Other'),
          _none: tr('None'),
        },
        inRow: 2,
        picked: _pickedMedicine,
        onPicked: _setMedicine,
      ),
    ),
    if (_pickedMedicine == _another) FormField(tr('Name'), _newMedicine, hint: tr('Name on the bottle')),
    if (_pickedMedicine != _none)
      FormField(tr('No slaughter'), _days, unit: tr('days'), number: true, most: 3, note: tr('Ask the vet')),
  ];

  Widget get _whichReport => FormLine(
    tr('Report'),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        if (_photo case final photo?) ...[
          ReportPhoto(photo, height: 150),
          Align(
            alignment: Alignment.centerRight,
            child: WordButton(
              tr('Remove'),
              label: tr('Remove the photo'),
              onPressed: () => setState(() => _photo = _report = null),
            ),
          ),
        ] else ...[
          OutlinedButton.icon(
            onPressed: _takePhoto,
            icon: const Icon(Icons.photo_camera_outlined),
            label: Text(tr('Take a photo')),
          ),
          Choices<VetReport>(
            {VetReport.later: tr('Comes later'), VetReport.none: tr('No report')},
            picked: _report,
            onPicked: (report) => setState(() => _report = report),
          ),
        ],
      ],
    ),
  );
}
