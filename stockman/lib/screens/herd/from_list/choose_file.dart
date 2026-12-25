import 'package:flutter/material.dart';

import '../../../farm/list/load_list.dart';
import '../../../farm/list/loads.dart';
import '../../../farm/people.dart';
import '../../../input/read_list.dart';
import '../../farm_scope.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/popup.dart';
import '../../look/save_button.dart';
import '../../look/word_button.dart';
import '../../words/count_words.dart';
import '../../words/day_words.dart';
import '../../words/list_words.dart';
import '../add_cattle.dart';
import 'check_columns.dart';
import 'list_draft.dart';
import 'pick_sheets.dart';

/// Chooses a list to load, and shows the lists that were loaded before.
Future<void> openChooseFile(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChooseFilePage()));

class ChooseFilePage extends StatefulWidget {
  const ChooseFilePage({super.key});

  @override
  State<ChooseFilePage> createState() => _ChooseFilePageState();
}

class _ChooseFilePageState extends State<ChooseFilePage> {
  bool _busy = false;

  Future<void> _choose() async {
    if (_busy) return;
    final farm = FarmScope.of(context).farm, phone = AppScope.of(context).phone;
    setState(() => _busy = true);
    ListDraft? draft;
    Object? problem;
    try {
      final file = await phone.pickFile();
      if (file != null) {
        draft = ListDraft(readList(file.name, file.bytes), earlier: farm.loads.firstOrNull?.plan);
      }
    } catch (error) {
      problem = error;
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (problem != null) return _sayWhy(problem);
    if (draft == null) return;
    await (draft.list.sheets.length > 1 ? openPickSheets(context, draft) : openCheckColumns(context, draft));
  }

  Future<void> _sayWhy(Object problem) {
    final (title, line) = listProblemWords(problem);
    return showSheet(
      context,
      title: title,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(line),
          const SizedBox(height: 4),
          FilledButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              _choose();
            },
            child: const Text('Choose another file'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              openAddCattle(context);
            },
            child: const Text('Type the tags'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), loads = scope.farm.loads;
    return Scaffold(
      appBar: const FarmHeader('Choose the file'),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 16, Look.boxSide, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'An Excel or CSV file with one row for each animal. Your file stays as it is.',
                    style: Look.small,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _busy || !scope.can(Act.changeHerd) ? null : _choose,
                  child: Text(_busy ? 'One moment' : 'Choose a file on this phone'),
                ),
              ],
            ),
          ),
          if (loads.isNotEmpty) const PartHeading('Loaded'),
          for (final load in loads) _LoadRow(load),
        ],
      ),
    );
  }
}

/// A list that was loaded. It can be taken back until something is recorded for one of its cattle.
class _LoadRow extends StatelessWidget {
  const _LoadRow(this.load);

  final ListLoad load;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), today = scope.book.today;
    final day = dayWords(load.on, today: today), mayTake = scope.can(Act.changeHerd) && load.canTakeBack;
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(Look.side, 6, Look.boxSide, 6),
      title: Text(load.file),
      subtitle: Text(
        '${cattleWords(load.cattle.length)}, ${day == 'Today' || day == 'Yesterday' ? day.toLowerCase() : day}',
      ),
      trailing: mayTake
          ? WordButton('Take it back', label: 'Take ${load.file} back', onPressed: () => _takeBack(context))
          : Text('In use', style: Look.small),
    );
  }

  Future<void> _takeBack(BuildContext context) {
    final book = FarmScope.of(context).book, say = ScaffoldMessenger.of(context);
    return showSheet(
      context,
      title: 'Take ${load.file} back?',
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Text(
            '${cattleWords(load.cattle.length)} ${load.cattle.length == 1 ? 'leaves' : 'leave'} the herd again. '
            'Your file stays as it is.',
          ),
          SaveButton(
            'Take it back',
            onSave: () async {
              await book.takeBackLoad(load.id);
              say.showSnackBar(const SnackBar(content: Text('Taken back')));
              if (sheet.mounted) Navigator.of(sheet).pop();
            },
          ),
          TextButton(onPressed: () => Navigator.of(sheet).pop(), child: const Text('Keep them')),
        ],
      ),
    );
  }
}
