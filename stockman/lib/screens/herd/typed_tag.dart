import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../words/animal_words.dart';
import '../words/group_words.dart';

/// What will happen with the tag that stands on the number pad.
class TypedTag {
  const TypedTag._(this.button, {this.hint = '', this.warns = false, this.known, this.isFine = true});

  /// Reads [text] as the farm is now.
  ///
  /// - With a [group], an animal of the herd is put in that group. Any other tag becomes a new [kind].
  /// - With [again], this tag was typed wrong and [text] is the right one.
  /// - [waiting] are tags that were added a moment ago and are not saved yet.
  factory TypedTag.read(
    Farm farm,
    String text, {
    required String kind,
    String? group,
    Animal? again,
    Iterable<String> waiting = const [],
  }) {
    if (text.isEmpty || text == again?.tag) {
      return TypedTag._(
        again == null ? 'Type a tag' : 'Type the right number',
        hint: 'Type the number on the tag',
        isFine: false,
      );
    }
    if (waiting.contains(text)) {
      return TypedTag._('$text is in the list already', hint: 'Not saved yet', warns: true, isFine: false);
    }

    final known = farm.cattle.where((animal) => animal.tag == text).firstOrNull;
    final into = group == null ? '' : groupTitle(farm.group(group)?.name ?? '');
    if (known != null && (group == null || again != null)) {
      return TypedTag._(
        '$text is already in the herd',
        hint: 'Already in the herd',
        warns: true,
        known: known,
        isFine: false,
      );
    }
    if (known != null && known.group == group) {
      return TypedTag._(
        '$text is already in $into',
        hint: 'Already in this group',
        warns: true,
        known: known,
        isFine: false,
      );
    }

    final alike = [...tagsAlike(farm, text)]..remove(again?.tag);
    final warning = alike.isEmpty ? '' : alikeWords(alike);
    if (known != null) {
      final what = animalWords(known.kind, known.breed?.name ?? '');
      final from = known.group == null ? null : farm.group(known.group!)?.name;
      return TypedTag._(
        'Put $text in $into',
        hint: [
          what,
          if (from != null) 'Now in ${groupTitle(from)}',
          if (warning.isNotEmpty) warning,
        ].join('. '),
        warns: from != null || warning.isNotEmpty,
        known: known,
      );
    }
    return TypedTag._(
      again == null ? 'Add $text as a new $kind' : 'Change ${again.tag} to $text',
      hint: warning.isEmpty ? 'New in the herd' : warning,
      warns: warning.isNotEmpty,
    );
  }

  /// The words on the button: what it does, or why it can't.
  final String button;

  /// A line below the tag. It [warns] when the farmer should look twice.
  final String hint;
  final bool warns;

  /// The animal of the herd that has this tag already.
  final Animal? known;

  /// Whether the button does something.
  final bool isFine;
}

/// Tags in the herd that are easy to mix up with [tag]: 17 and 0017, or b-04 and B-04. They are different
/// animals, so this only warns.
List<String> tagsAlike(Farm farm, String tag) {
  String plain(String tag) => tag.toUpperCase().replaceFirst(RegExp('^0+'), '');
  return [
    for (final animal in farm.cattle)
      if (animal.tag != tag && plain(animal.tag) == plain(tag)) animal.tag,
  ];
}

String alikeWords(List<String> tags) =>
    '${tags.join(', ')} ${tags.length == 1 ? 'is' : 'are'} also in the herd';
