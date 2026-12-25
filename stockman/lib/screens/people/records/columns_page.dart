import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../output/farm_file.dart';
import '../../../output/file_choice.dart';
import '../../../words/words.dart';
import '../../look/count_heading.dart';
import '../../look/header.dart';
import '../../look/look.dart';
import '../../look/word_button.dart';
import '../../words/job_words.dart';
import 'rename_column.dart';

/// The columns of one sheet in two parts, In the file and Left out, as when weaning calves.
Future<void> openColumns(
  BuildContext context, {
  required FileSheet sheet,
  required ValueListenable<FileChoice> choice,
  required ValueChanged<FileChoice> onChange,
}) => Navigator.of(context).push(
  MaterialPageRoute(
    builder: (_) => _ColumnsPage(sheet: sheet, choice: choice, onChange: onChange),
  ),
);

class _ColumnsPage extends StatelessWidget {
  const _ColumnsPage({required this.sheet, required this.choice, required this.onChange});

  final FileSheet sheet;
  final ValueListenable<FileChoice> choice;
  final ValueChanged<FileChoice> onChange;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: FarmHeader(tr('Columns of {name}', {'name': sheet.name}), line: false),
    body: ValueListenableBuilder(
      valueListenable: choice,
      builder: (context, choice, _) {
        final columns = choice.columnsOf(sheet);
        final inIt = columns.where((one) => one.isIn).toList();
        final leftOut = columns.where((one) => !one.isIn).toList();
        return CustomScrollView(
          slivers: [
            SliverMainAxisGroup(
              slivers: [
                PinnedHeaderSliver(child: CountHeading(tr('In the file'), inIt.length)),
                SliverList.list(
                  children: [
                    for (final (at, one) in inIt.indexed)
                      _InFile(
                        one,
                        example: _exampleOf(one.column),
                        onRename: () => _rename(context, one),
                        onUp: at == 0 ? null : () => onChange(choice.moved(sheet, one.column, -1)),
                        onDown: at == inIt.length - 1
                            ? null
                            : () => onChange(choice.moved(sheet, one.column, 1)),
                        onLeaveOut: inIt.length == 1
                            ? null
                            : () => onChange(choice.withColumn(sheet, one.column, isIn: false)),
                      ),
                    NoTagLine(choice, sheet),
                  ],
                ),
              ],
            ),
            SliverMainAxisGroup(
              slivers: [
                PinnedHeaderSliver(child: CountHeading(tr('Left out'), leftOut.length)),
                SliverList.list(
                  children: [
                    if (leftOut.isEmpty)
                      Padding(
                        padding: const EdgeInsets.all(Look.boxSide),
                        child: Text(tr('Nothing is left out'), style: Look.plain.copyWith(color: Look.quiet)),
                      ),
                    for (final one in leftOut)
                      _Line(
                        one,
                        example: _exampleOf(one.column),
                        buttons: [
                          WordButton(
                            tr('Put in'),
                            label: tr('Put {heading} in', {'heading': one.heading}),
                            onPressed: () => onChange(choice.withColumn(sheet, one.column, isIn: true)),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    ),
    bottomNavigationBar: SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const DoubleLine(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(tr('See the file')),
            ),
          ),
        ],
      ),
    ),
  );

  /// The first thing that stands in this column.
  String _exampleOf(FileColumn column) {
    final at = sheet.columns.indexOf(column);
    final value = sheet.rows.map((row) => row[at]).where((value) => value != '').firstOrNull;
    return switch (value) {
      null => tr('Empty in every line'),
      final num number => tr('Such as {number}', {'number': numberWords(number)}),
      final words => tr('Such as {words}', {'words': words}),
    };
  }

  Future<void> _rename(BuildContext context, ChosenColumn one) async {
    final others = {
      for (final other in choice.value.columnsOf(sheet))
        if (other.column.id != one.column.id) other.heading.toLowerCase(),
    };
    final heading = await askHeading(context, now: one.heading, own: one.column.heading, taken: others);
    if (heading != null) onChange(choice.value.withHeading(sheet, one.column, heading));
  }
}

/// A warning, and no more than that: the farmer decides.
class NoTagLine extends StatelessWidget {
  const NoTagLine(this.choice, this.sheet, {super.key});

  final FileChoice choice;
  final FileSheet sheet;

  @override
  Widget build(BuildContext context) {
    final tag = choice.columnsOf(sheet).firstWhere((one) => one.column.id == 'Tag');
    if (tag.isIn) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(Look.boxSide, 10, Look.boxSide, 6),
      child: Text(
        tr('Without the tag nobody can see which animal a line is about.'),
        style: Look.strong.copyWith(color: Look.warning),
      ),
    );
  }
}

class _InFile extends StatelessWidget {
  const _InFile(
    this.one, {
    required this.example,
    required this.onRename,
    required this.onUp,
    required this.onDown,
    required this.onLeaveOut,
  });

  final ChosenColumn one;
  final String example;
  final VoidCallback onRename;
  final VoidCallback? onUp, onDown, onLeaveOut;

  @override
  Widget build(BuildContext context) => _Line(
    one,
    example: example,
    buttons: [
      WordButton(tr('Rename'), label: tr('Rename {heading}', {'heading': one.heading}), onPressed: onRename),
      _arrow(Icons.keyboard_arrow_up, tr('Move {heading} up', {'heading': one.heading}), onUp),
      _arrow(Icons.keyboard_arrow_down, tr('Move {heading} down', {'heading': one.heading}), onDown),
      if (onLeaveOut != null)
        WordButton(
          tr('Leave out'),
          label: tr('Leave {heading} out', {'heading': one.heading}),
          onPressed: onLeaveOut!,
        ),
    ],
  );

  Widget _arrow(IconData sign, String label, VoidCallback? onPressed) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    // Two beside each other leave room for the heading.
    style: IconButton.styleFrom(
      minimumSize: const Size(40, 48),
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      foregroundColor: Look.main,
    ),
    icon: Icon(sign),
  );
}

/// One column: its heading, an example or its first name, and what can be done with it.
class _Line extends StatelessWidget {
  const _Line(this.one, {required this.example, required this.buttons});

  final ChosenColumn one;
  final String example;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    final room = MediaQuery.sizeOf(context).width / MediaQuery.textScalerOf(context).scale(1);
    final renamed = one.heading != one.column.heading;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(one.heading, style: Look.strong),
        Text(
          renamed ? tr('Was {heading}', {'heading': one.column.heading}) : example,
          style: Look.small,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
    final actions = Row(mainAxisSize: MainAxisSize.min, children: buttons);
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.fromLTRB(Look.boxSide, 6, Look.boxSide - 8, 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      // Large letters on a small phone get two lines.
      child: buttons.length > 1 && room < 350
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                words,
                Transform.translate(offset: const Offset(-8, 0), child: actions),
              ],
            )
          : Row(
              children: [
                Expanded(child: words),
                actions,
              ],
            ),
    );
  }
}
