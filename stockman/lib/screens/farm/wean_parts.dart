import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../farm/cattle.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../look/count_heading.dart';
import '../look/look.dart';
import 'wean_row.dart';

/// The calves of a group in two parts: those that go and those that stay. Both headings stay in view with
/// their number, however long the list is.
class WeanParts extends StatefulWidget {
  const WeanParts({
    super.key,
    required this.above,
    required this.going,
    required this.staying,
    required this.day,
    required this.sexes,
    required this.weights,
    required this.moved,
    required this.onMove,
    required this.onWeigh,
    required this.onSex,
  });

  /// What stands above the calves. It scrolls away with them.
  final List<Widget> above;
  final List<Animal> going, staying;

  /// The day on which they are weaned.
  final Day day;

  /// What was filled in here, by the ID of the calf: female or male, and grams.
  final Map<String, String> sexes;
  final Map<String, int> weights;

  /// The calf that was moved last.
  final String? moved;
  final ValueChanged<String> onMove;
  final ValueChanged<Animal> onWeigh;
  final void Function(String calf, String sex) onSex;

  @override
  State<WeanParts> createState() => _WeanPartsState();
}

class _WeanPartsState extends State<WeanParts> {
  final _scroll = ScrollController(), _stayingAt = GlobalKey();

  /// The heading of the second part is still below the screen. Then it stands at the bottom.
  final _below = ValueNotifier(false);

  @override
  void dispose() {
    _scroll.dispose();
    _below.dispose();
    super.dispose();
  }

  void _look() {
    final heading = _stayingAt.currentContext?.findRenderObject();
    if (heading is RenderSliver) {
      final shown = heading.geometry!;
      _below.value = shown.paintExtent < shown.maxPaintExtent;
    }
  }

  void _toStaying() => _scroll.animateTo(
    _scroll.position.maxScrollExtent,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _look();
    });
    final staying = CountHeading(tr('Staying'), widget.staying.length);
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _look();
        return false;
      },
      child: ListenableBuilder(
        listenable: _scroll,
        builder: (context, list) {
          _look();
          return list!;
        },
        child: Stack(
          children: [
            CustomScrollView(
              controller: _scroll,
              slivers: [
                SliverList.list(children: widget.above),
                _part(
                  CountHeading(tr('Going'), widget.going.length, end: _weights),
                  widget.going,
                  tr('No calf goes'),
                ),
                _part(staying, widget.staying, tr('No calf stays with its mother'), key: _stayingAt),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ValueListenableBuilder(
                valueListenable: _below,
                builder: (_, below, heading) => below ? heading! : const SizedBox.shrink(),
                child: ExcludeSemantics(
                  child: GestureDetector(onTap: _toStaying, child: staying),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Stands above the weights.
  Widget get _weights => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(tr('Weight, kg'), style: Look.small),
      SizedBox(width: weanMoveWide(context) + 6),
    ],
  );

  Widget _part(CountHeading heading, List<Animal> calves, String none, {Key? key}) => SliverMainAxisGroup(
    slivers: [
      PinnedHeaderSliver(key: key, child: heading),
      if (calves.isEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Look.boxSide, 16, Look.boxSide, 16),
            child: Text(none, style: Look.plain.copyWith(color: Look.quiet)),
          ),
        ),
      SliverList.builder(itemCount: calves.length, itemBuilder: (_, index) => _row(calves[index])),
    ],
  );

  Widget _row(Animal calf) => WeanRow(
    calf,
    stays: widget.staying.contains(calf),
    day: widget.day,
    sex: widget.sexes[calf.id],
    grams: widget.weights[calf.id],
    lit: calf.id == widget.moved,
    onMove: () => widget.onMove(calf.id),
    onWeigh: () => widget.onWeigh(calf),
    onSex: (sex) => widget.onSex(calf.id, sex),
  );
}
