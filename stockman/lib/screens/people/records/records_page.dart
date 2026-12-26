import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../farm/farm.dart';
import '../../../farm/people.dart';
import '../../../output/farm_file.dart';
import '../../../output/file_choice.dart';
import '../../../storage/farm_files.dart';
import '../../../words/words.dart';
import '../../farm_scope.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/save_button.dart';
import '../../look/word_button.dart';
import '../../words/file_words.dart';
import 'columns_page.dart';
import 'farm_sheets.dart';
import 'sheet_view.dart';

/// The Excel file with everything on the farm, to look at, change, save and send. Only a farmer gets here.
Future<void> openRecordsOut(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecordsPage()));

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  final _choice = ValueNotifier(FileChoice.whole);
  late final FarmFiles _files = AppScope.of(context).phone.files;
  late final FarmOnPhone _me = switch (FarmScope.of(context).book.me) {
    final me => FarmOnPhone(farm: me.farm, person: me.person, device: me.device),
  };
  late final Future<void> _reading = _read();

  /// The last writing, so that two never happen at once.
  Future<void> _writing = Future.value();
  Farm? _farm;
  int _records = 0;
  List<FileSheet> _sheets = const [];
  int _tab = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reading.ignore();
    // Another phone can send work while this page is open.
    final farm = FarmScope.of(context).farm;
    if (farm == _farm && farm.records.length == _records) return;
    _farm = farm;
    _records = farm.records.length;
    _sheets = farmSheets(farm);
  }

  @override
  void dispose() {
    _choice.dispose();
    super.dispose();
  }

  Future<void> _read() async {
    try {
      final kept = await _files.fileChoice(_me);
      if (kept != null && mounted) _choice.value = FileChoice.fromData(kept);
    } catch (_) {
      // Then the file has everything in it again, and that is said on the page.
    }
  }

  /// Every change is kept at once, so that the file is the same next time.
  void _change(FileChoice choice) {
    _choice.value = choice;
    // A phone that can't keep it still makes this file as it is shown.
    _writing = _writing.then((_) => _files.keepFileChoice(_me, choice.toData())).catchError((_) {});
  }

  void _say(String words) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(words)));

  void _switchSheet(FileSheet sheet) {
    final isIn = _choice.value.hasSheet(sheet);
    if (isIn && _sheets.where(_choice.value.hasSheet).length == 1) return _say(tr('One sheet has to stay'));
    _change(_choice.value.withSheet(sheet, isIn: !isIn));
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _choice,
    builder: (context, choice, _) {
      final farm = FarmScope.of(context).farm, book = FarmScope.of(context).book;
      final name = fileName(farm.farmName, book.today), sheet = _sheets[_tab];
      final isIn = choice.hasSheet(sheet), shown = choice.shown(sheet);
      return Scaffold(
        appBar: FarmHeader(tr('Get my records in Excel')),
        body: ListView(
          padding: const EdgeInsets.only(bottom: 12),
          children: [
            _FileLine(
              name: '$name.xlsx',
              says: fileSays(choice, _sheets),
              onPutBack: choice.isWhole(_sheets) ? null : () => _change(FileChoice.whole),
            ),
            Opacity(
              opacity: isIn ? 1 : 0.4,
              child: SheetView(key: ValueKey(_tab), shown),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(Look.boxSide, 10, Look.boxSide, 0),
              child: Text(
                !isIn
                    ? tr('This sheet is not in the file.')
                    : sheet.rows.length > SheetView.rows
                    ? tr('{says}. The first ones stand here.', {'says': sheet.says})
                    : '${sheet.says}.',
                style: Look.small,
              ),
            ),
            if (isIn) NoTagLine(choice, sheet),
            _actions(sheet, isIn: isIn),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _Tabs(
                [for (final sheet in _sheets) (sheet.name, choice.hasSheet(sheet))],
                picked: _tab,
                onPicked: (tab) => setState(() => _tab = tab),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Look.boxSide, 10, Look.boxSide, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SaveButton(tr('Save the Excel file'), onSave: () => _give(name, send: false)),
                    SaveButton(tr('Send it to someone'), quiet: true, onSave: () => _give(name, send: true)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  /// Both stand level with each other below the sheet. Large letters on a small phone get two lines.
  Widget _actions(FileSheet sheet, {required bool isIn}) => Padding(
    padding: const EdgeInsets.fromLTRB(Look.boxSide - 8, 2, Look.boxSide - 8, 0),
    child: SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (isIn)
            WordButton(
              tr('Change the columns'),
              onPressed: () => openColumns(context, sheet: sheet, choice: _choice, onChange: _change),
            )
          else
            // The other button stays where it is.
            const SizedBox.shrink(),
          WordButton(
            isIn ? tr('Leave this sheet out') : tr('Put this sheet back'),
            onPressed: () => _switchSheet(sheet),
          ),
        ],
      ),
    ),
  );

  Future<void> _give(String name, {required bool send}) async {
    final phone = AppScope.of(context).phone;
    final Uint8List file = farmExcel(_choice.value.apply(_sheets));
    final done = await (send ? phone.sendFile : phone.saveFile)('$name.xlsx', file);
    if (!mounted) return;
    if (send) {
      // The phone doesn't tell for sure whether someone got it.
      if (!done) _say(tr('Not sent'));
    } else {
      _say(done ? tr('Excel file saved') : tr('Excel file not saved'));
    }
  }
}

/// The name of the file, what is in it, and the way back to the whole file when something was changed.
class _FileLine extends StatelessWidget {
  const _FileLine({required this.name, required this.says, required this.onPutBack});

  final String name, says;
  final VoidCallback? onPutBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Look.boxSide, 8, Look.boxSide - 8, 8),
    child: Row(
      children: [
        const Icon(Icons.description_outlined, color: Look.main),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Look.strong.copyWith(color: Look.main)),
              Semantics(liveRegion: true, child: Text(says, style: Look.small)),
            ],
          ),
        ),
        if (onPutBack != null)
          WordButton(tr('Put all back'), onPressed: onPutBack!)
        else
          const SizedBox(width: 8),
      ],
    ),
  );
}

/// The sheets at the bottom, as in Excel. One that is not in the file is crossed out.
class _Tabs extends StatelessWidget {
  const _Tabs(this.sheets, {required this.picked, required this.onPicked});

  final List<(String name, bool isIn)> sheets;
  final int picked;
  final ValueChanged<int> onPicked;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: Look.tint,
      border: Border.symmetric(horizontal: BorderSide(color: Look.line)),
    ),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (at, (name, isIn)) in sheets.indexed)
            Semantics(
              selected: at == picked,
              button: true,
              label: isIn ? name : tr('{name}, not in the file', {'name': name}),
              excludeSemantics: true,
              onTap: () => onPicked(at),
              child: Material(
                color: at == picked ? Look.background : Look.tint,
                child: InkWell(
                  onTap: () => onPicked(at),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: at == picked ? Look.main : Colors.transparent, width: 3),
                        right: const BorderSide(color: Look.line),
                      ),
                    ),
                    child: Text(
                      name,
                      style: (at == picked ? Look.heading : Look.strong).copyWith(
                        color: at == picked ? Look.main : Look.quiet,
                        decoration: isIn ? null : TextDecoration.lineThrough,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
