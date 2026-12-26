import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/people.dart';
import '../../farm/photos.dart';
import '../../farm/undo.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../herd/fix/fix_heading.dart';
import '../words/photo_words.dart';
import '../words/problem_words.dart';
import 'ask_photo.dart';
import 'one_photo.dart';
import 'photo_box.dart';

/// The photos on the card of an animal, the newest first. A tap shows one large.
class PhotosSection extends StatefulWidget {
  const PhotosSection(this.animal, {super.key, required this.onSaved, required this.onProblem});

  final Animal animal;

  /// Gives what was done in words, and what undoes it.
  final void Function(String said, Future<void> Function() undo) onSaved;
  final ValueChanged<String> onProblem;

  @override
  State<PhotosSection> createState() => _PhotosSectionState();
}

class _PhotosSectionState extends State<PhotosSection> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    _busy = true;
    final book = FarmScope.of(context).book, animal = widget.animal;
    try {
      final photo = await askPhoto(context, title: photoOfAnimalWords(animal.tag), size: PhotoSize.animal);
      if (photo == null) return;
      final record = await book.addPhoto(animal.id, photo);
      if (mounted) widget.onSaved(tr('The photo is saved'), () => book.undo(record));
    } catch (problem) {
      if (mounted) widget.onProblem(problemWords(problem));
    } finally {
      _busy = false;
    }
  }

  Future<void> _remove(FarmPhoto photo) async {
    final book = FarmScope.of(context).book, record = photo.record;
    try {
      await book.takeBackLater(record, reason: 'Photo removed');
      if (mounted) widget.onSaved(tr('The photo is removed'), () => book.putBack(record));
    } catch (problem) {
      if (mounted) widget.onProblem(problemWords(problem));
    }
  }

  void _show(FarmPhoto photo) => openPhoto(
    context,
    photo,
    title: photoOfAnimalWords(widget.animal.tag),
    onRemove: FarmScope.of(context).book.mayTakeBack(photo.record) ? () => _remove(photo) : null,
  );

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), animal = widget.animal;
    final photos = scope.farm.photosOf(animal.id);
    final mayAdd = scope.farm.has(animal.id) && scope.can(Act.recordWork);
    if (photos.isEmpty && !mayAdd) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FixHeading(
          tr('Photos'),
          button: tr('Add photo'),
          sign: Icons.photo_camera_outlined,
          fixing: false,
          onTap: mayAdd ? _add : null,
        ),
        if (photos.isNotEmpty)
          SizedBox(
            height: 138,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 12),
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) => Semantics(
                button: true,
                child: GestureDetector(
                  onTap: () => _show(photos[index]),
                  child: PhotoBox(
                    photos[index].bytes,
                    label: photoOfAnimalWords(animal.tag),
                    width: 165,
                    height: 124,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
