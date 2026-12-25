import 'package:flutter/material.dart';

import '../../farm/news.dart';
import '../../farm/people.dart';
import '../../sharing/farm_service.dart';
import '../../sharing/farm_sharing.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../words/day_words.dart';
import '../words/news_words.dart';

/// Draws again each time this phone could or could not reach the others.
class SharingNow extends StatelessWidget {
  const SharingNow(this.builder, {super.key});

  final Widget Function(BuildContext context, SharingState state) builder;

  @override
  Widget build(BuildContext context) {
    final sharing = FarmScope.of(context).sharing;
    return StreamBuilder(stream: sharing.changes, builder: (context, _) => builder(context, sharing.state));
  }
}

/// A small cloud with the number of records waiting, only while there is no signal. In every header.
class SignalSign extends StatelessWidget {
  const SignalSign({super.key});

  @override
  Widget build(BuildContext context) {
    // A page before a farm is open has a header too.
    if (context.dependOnInheritedWidgetOfExactType<FarmScope>() == null) return const SizedBox.shrink();
    return SharingNow((context, state) {
      if (!isCutOff(state)) return const SizedBox.shrink();
      final waiting = FarmScope.of(context).book.waiting.length;
      return IconButton(
        tooltip: waiting == 0 ? 'No signal' : 'No signal, $waiting saved on this phone',
        color: Look.warning,
        icon: Badge(
          isLabelVisible: waiting > 0,
          backgroundColor: Look.warning,
          label: ExcludeSemantics(child: Text('$waiting')),
          child: const Icon(Icons.cloud_off_outlined),
        ),
        onPressed: () => showSheet(
          context,
          title: waiting == 0 ? _reason(state) : '$waiting saved on this phone',
          builder: (_) => SharingNow((_, state) => _Waiting(state)),
        ),
      );
    });
  }
}

/// Whether this phone can't reach the others now. A farm that is only on this phone never misses anyone.
bool isCutOff(SharingState state) => state.shared && !state.removed && state.problem != null;

String _reason(SharingState state) => state.problem == ServiceProblem.noSignal ? 'No signal' : 'Not sent';

class _Waiting extends StatelessWidget {
  const _Waiting(this.state);

  final SharingState state;

  /// The last ones say enough to know what is still here.
  static const _lines = 6;

  @override
  Widget build(BuildContext context) {
    final book = FarmScope.of(context).book, farm = book.farm;
    final waiting = book.waiting.length, done = farm.summed(book.waiting), last = state.lastContact;
    final others = farm.people.where((person) => person != book.me.person).toList();
    final who = others.length == 1 ? farm.personName(others.single) : 'The others';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          !isCutOff(state)
              ? 'Signal is back. Everything is sent.'
              : state.problem != ServiceProblem.noSignal
              ? 'Not sent yet. The app keeps trying.'
              : waiting == 0
              ? 'You can keep working. Everything is saved on this phone.'
              : '$who can\'t see ${waiting == 1 ? 'this' : 'these'} yet. '
                    '${waiting == 1 ? 'It goes out by itself' : 'They go out by themselves'} once there is signal.',
        ),
        const SizedBox(height: 10),
        for (final one in done.take(_lines)) SheetLine(doneWords(farm, one, today: book.today).$1),
        if (done.length > _lines)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('and ${done.length - _lines} more', style: Look.small),
          ),
        if (last != null) SheetLine('Last news from the farm', right: momentWords(last, today: book.today)),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
      ],
    );
  }
}

/// One line in a sheet, with a thin line below it.
class SheetLine extends StatelessWidget {
  const SheetLine(this.words, {super.key, this.right});

  final String words;
  final String? right;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Row(
      children: [
        Expanded(child: Text(words, style: right == null ? Look.strong : Look.plain)),
        if (right != null) Text(right!, style: Look.strong),
      ],
    ),
  );
}
