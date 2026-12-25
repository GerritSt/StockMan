import 'package:flutter/material.dart';

import '../../../farm/list/load_list.dart';
import '../../../farm/list/loads.dart';
import '../../../farm/people.dart';
import '../../../input/read_list.dart';
import '../../../words/words.dart';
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
            child: Text(tr('Choose another file')),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.of(sheet).pop();
              openAddCattle(context);
            },
            child: Text(tr('Type the tags')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), loads = scope.farm.loads;
    return Scaffold(
      appBar: FarmHeader(tr('Choose the file')),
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
                    tr('An Excel or CSV file with one row for each animal. Your file stays as it is.'),
                    style: Look.small,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _busy || !scope.can(Act.changeHerd) ? null : _choose,
                  child: Text(_busy ? tr('One moment') : tr('Choose a file on this phone')),
                ),
              ],
            ),
          ),
          if (loads.isNotEmpty) PartHeading(tr('Loaded')),
          for (final load in loads) _LoadRow(load),
        ],
      ),
    );
  }
}

/// A list that was loaded. It can be taken back until something is recorded for one of its cattle, and its old
/// weights at any time.
class _LoadRow extends StatelessWidget {
  const _LoadRow(this.load);

  final ListLoad load;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), today = scope.book.today;
    final day = dayWords(load.on, today: today);
    final mayTake = scope.can(Act.changeHerd) && (load.canTakeBack || load.weightRecords.isNotEmpty);
    return ListTile(
      contentPadding: const EdgeInsets.fromLTRB(Look.side, 6, Look.boxSide, 6),
      title: Text(load.file),
      subtitle: Text(
        '${broughtWords(load.cattle.length, load.weights)}, '
        '${dayInside(day)}',
      ),
      trailing: mayTake
          ? WordButton(
              tr('Take it back'),
              label: tr('Take {file} back', {'file': load.file}),
              onPressed: () => _takeBack(context),
            )
          : Text(tr('In use'), style: Look.small),
    );
  }

  Future<void> _takeBack(BuildContext context) {
    final book = FarmScope.of(context).book, say = ScaffoldMessenger.of(context);
    final cattle = load.cattle.length, weights = load.weights;
    // With only cattle or only weights there is nothing to choose.
    final isChoice = cattle > 0 && load.weightRecords.isNotEmpty;
    return showSheet(
      context,
      title: tr('Take {file} back?', {'file': load.file}),
      builder: (sheet) {
        Future<void> take(Future<void> Function(String load) work) async {
          await work(load.id);
          say.showSnackBar(SnackBar(content: Text(tr('Taken back'))));
          if (sheet.mounted) Navigator.of(sheet).pop();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(switch (isChoice) {
              true when load.canTakeBack => tr('Your file stays as it is, and you can load it again.'),
              true => tr(
                'Something was recorded for these cattle, so they stay in the herd. Their old weights can go. Your file stays as it is.',
              ),
              _ when cattle > 0 => tr(
                cattle == 1
                    ? '{cattle} leaves the herd again. Your file stays as it is.'
                    : '{cattle} leave the herd again. Your file stays as it is.',
                {'cattle': cattleWords(cattle)},
              ),
              _ => tr(
                weights == 1
                    ? '{weights} goes. The cattle stay. Your file stays as it is.'
                    : '{weights} go. The cattle stay. Your file stays as it is.',
                {'weights': oldWeightsWords(weights)},
              ),
            }),
            if (isChoice)
              SaveButton(
                weights == 0
                    ? tr('Only the old weights')
                    : tr('Only the {oldWeights}', {'oldWeights': oldWeightsWords(weights)}),
                outlined: load.canTakeBack,
                onSave: () => take(book.takeBackWeights),
              ),
            if (load.canTakeBack) ...[
              if (isChoice)
                Text(
                  tr(cattle == 1 ? '{cattle} leaves the herd again.' : '{cattle} leave the herd again.', {
                    'cattle': cattleWords(cattle),
                  }),
                  style: Look.small,
                ),
              SaveButton(
                isChoice ? tr('The cattle and their weights') : tr('Take it back'),
                outlined: isChoice,
                onSave: () => take(book.takeBackLoad),
              ),
            ],
            TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Keep them'))),
          ],
        );
      },
    );
  }
}
