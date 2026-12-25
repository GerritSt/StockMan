import '../../farm/cattle.dart';
import '../../farm/checks.dart';
import '../../farm/farm.dart';
import '../../farm/groups.dart';
import '../../words/words.dart';
import '../words/animal_words.dart';
import '../words/check_words.dart';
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
        again == null ? tr('Type a tag') : tr('Type the right number'),
        hint: tr('Type the number on the tag'),
        isFine: false,
      );
    }
    if (waiting.contains(text)) {
      return TypedTag._(
        tr('{text} is in the list already', {'text': text}),
        hint: tr('Not saved yet'),
        warns: true,
        isFine: false,
      );
    }

    final known = farm.cattle.where((animal) => animal.tag == text).firstOrNull;
    final into = group == null ? '' : groupTitle(farm.group(group)?.name ?? '');
    if (known == null && farm.tagHasLeft(text)) {
      return TypedTag._(
        tr('{text} left the herd, use another', {'text': text}),
        hint: tr('It was sold or died'),
        warns: true,
        isFine: false,
      );
    }
    if (known != null && (group == null || again != null)) {
      return TypedTag._(
        tr('{text} is already in the herd', {'text': text}),
        hint: tr('Already in the herd'),
        warns: true,
        known: known,
        isFine: false,
      );
    }
    if (known != null && known.group == group) {
      return TypedTag._(
        tr('{text} is already in {into}', {'text': text, 'into': into}),
        hint: tr('Already in this group'),
        warns: true,
        known: known,
        isFine: false,
      );
    }

    final warning = tagWarning(farm, text, except: again?.tag);
    if (known != null) {
      final what = animalWords(known.kind, known.breed?.name ?? '');
      final from = known.group == null ? null : farm.group(known.group!)?.name;
      return TypedTag._(
        tr('Put {text} in {into}', {'text': text, 'into': into}),
        hint: [
          what,
          if (from != null) tr('Now in {group}', {'group': groupTitle(from)}),
          if (warning.isNotEmpty) warning,
        ].join('. '),
        warns: from != null || warning.isNotEmpty,
        known: known,
      );
    }
    return TypedTag._(
      again == null
          ? tr('Add {text} as a new {kind}', {'text': text, 'kind': kind})
          : tr('Change {tag} to {text}', {'tag': again.tag, 'text': text}),
      hint: warning.isEmpty ? tr('New in the herd') : warning,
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

/// Why a new animal can't get this tag, or null when it can. [others] are the tags on the same page.
String? tagRefused(Farm farm, String tag, {Iterable<String> others = const []}) {
  if (tag.isEmpty) return null;
  if (farm.tagInUse(tag)) return tr('{tag} is already in the herd', {'tag': tag});
  if (farm.tagHasLeft(tag)) return tr('{tag} left the herd, use another', {'tag': tag});
  return others.contains(tag) ? tr('{tag} is entered twice', {'tag': tag}) : null;
}

/// What to look at twice before this tag is added: 17 when 0017 is in the herd. They are different animals,
/// so this only warns. [except] is the tag that is being put right. Empty when there is nothing.
String tagWarning(Farm farm, String tag, {String? except}) {
  for (final check in checkTag(farm, tag)) {
    final others = [...check.facts['tags']! as List]..remove(except);
    if (others.isNotEmpty) return checkWords(Check(check.about, facts: {'tags': others}));
  }
  return '';
}
