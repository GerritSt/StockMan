import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../words/words.dart';
import '../look/look.dart';
import '../look/word_button.dart';

/// Something to do with the photo, such as Change photo.
typedef PhotoButton = ({String words, VoidCallback onTap});

/// Opens one photo over the whole phone. The [buttons] stand below it, and each closes the photo first.
Future<void> showLargePhoto(
  BuildContext context,
  ImageProvider photo, {
  required String title,
  String line = '',
  List<PhotoButton> buttons = const [],
}) => showGeneralDialog<void>(
  context: context,
  barrierLabel: tr('Close'),
  barrierDismissible: true,
  barrierColor: Colors.black54,
  transitionDuration: const Duration(milliseconds: 200),
  pageBuilder: (_, _, _) => _LargePhoto(photo, title: title, line: line, buttons: buttons),
  transitionBuilder: (_, shown, _, page) => FadeTransition(
    opacity: shown,
    child: ScaleTransition(
      scale: Tween(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: shown, curve: Curves.easeOutCubic)),
      child: page,
    ),
  ),
);

class _LargePhoto extends StatelessWidget {
  const _LargePhoto(this.photo, {required this.title, required this.line, required this.buttons});

  final ImageProvider photo;
  final String title, line;
  final List<PhotoButton> buttons;

  static const _dark = Color(0xFF10140B);

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: SystemUiOverlayStyle.light,
    child: Material(
      color: _dark,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: Look.side, right: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title, style: Look.heading.copyWith(color: Colors.white)),
                  ),
                  IconButton(
                    tooltip: tr('Close'),
                    color: Colors.white,
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(child: _Zoom(photo, label: title)),
            if (line.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Look.side, 10, Look.side, 0),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: Look.small.copyWith(color: const Color(0xFFC9D1BE)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                children: [
                  for (final button in buttons)
                    WordButton(
                      button.words,
                      colour: Colors.white,
                      onPressed: () {
                        Navigator.of(context).pop();
                        button.onTap();
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Waits until the size of the photo is known, or says that it can't be shown.
class _Zoom extends StatefulWidget {
  const _Zoom(this.photo, {required this.label});

  final ImageProvider photo;
  final String label;

  @override
  State<_Zoom> createState() => _ZoomState();
}

class _ZoomState extends State<_Zoom> {
  late final _listener = ImageStreamListener(
    (image, _) {
      final size = Size(image.image.width.toDouble(), image.image.height.toDouble());
      image.dispose();
      if (mounted) setState(() => _size = size);
    },
    onError: (_, _) {
      if (mounted) setState(() => _broken = true);
    },
  );
  ImageStream? _stream;
  Size? _size;
  bool _broken = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stream ??= widget.photo.resolve(createLocalImageConfiguration(context))..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_broken) {
      return Center(
        child: Text(tr('This photo can\'t be shown'), style: Look.plain.copyWith(color: Colors.white)),
      );
    }
    final size = _size;
    if (size == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (_, box) => _Slides(
        // Starts again when the phone is turned.
        key: ValueKey(box.biggest),
        room: box.biggest,
        whole: applyBoxFit(BoxFit.contain, size, box.biggest).destination,
        child: Image(image: widget.photo, fit: BoxFit.contain, semanticLabel: widget.label),
      ),
    );
  }
}

/// A wide photo would be a narrow strip on a phone that is held upright, so it starts closer and slides
/// sideways. Two fingers go closer or further. Two quick taps change between the whole photo and close by.
class _Slides extends StatefulWidget {
  const _Slides({super.key, required this.room, required this.whole, required this.child});

  /// The place on the phone, and the size of the whole photo in it.
  final Size room, whole;
  final Widget child;

  @override
  State<_Slides> createState() => _SlidesState();
}

class _SlidesState extends State<_Slides> with SingleTickerProviderStateMixin {
  /// How much of the height a wide photo takes at first.
  static const _fills = 0.68;

  late final double _start = max(1, widget.room.height * _fills / widget.whole.height);
  late final _place = TransformationController(_at(_start))..addListener(_stayOnPhoto);
  late final AnimationController _moving;
  var _way = Matrix4Tween();

  @override
  void initState() {
    super.initState();
    _moving = AnimationController(vsync: this, duration: const Duration(milliseconds: 200))
      ..addListener(() => _place.value = _way.transform(Curves.easeOutCubic.transform(_moving.value)));
  }

  @override
  void dispose() {
    _moving.dispose();
    _place.dispose();
    super.dispose();
  }

  /// In the middle, this many times as large as the whole photo.
  Matrix4 _at(double times) =>
      Matrix4.diagonal3Values(times, times, 1)
        ..setTranslationRaw(widget.room.width * (1 - times) / 2, widget.room.height * (1 - times) / 2, 0);

  /// Nobody slides past the edge of the photo into the dark.
  void _stayOnPhoto() {
    final now = _place.value, times = now.getMaxScaleOnAxis(), at = now.getTranslation();
    double keep(double at, double room, double photo) => photo * times <= room
        ? room * (1 - times) / 2
        : at.clamp(room - times * (room + photo) / 2, -times * (room - photo) / 2);
    final x = keep(at.x, widget.room.width, widget.whole.width);
    final y = keep(at.y, widget.room.height, widget.whole.height);
    if ((x - at.x).abs() < 0.01 && (y - at.y).abs() < 0.01) return;
    _place.value = now.clone()..setTranslationRaw(x, y, 0);
  }

  void _twoTaps() {
    final whole = _place.value.getMaxScaleOnAxis() < 1.05;
    _way = Matrix4Tween(begin: _place.value, end: _at(whole ? max(_start, 2) : 1));
    _moving.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onDoubleTap: _twoTaps,
    child: InteractiveViewer(
      transformationController: _place,
      boundaryMargin: const EdgeInsets.all(double.infinity),
      minScale: 1,
      maxScale: 5,
      child: SizedBox.fromSize(size: widget.room, child: widget.child),
    ),
  );
}
