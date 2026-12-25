import 'package:flutter/material.dart';

import '../../farm/farm.dart';
import '../../farm/farm_book.dart';
import '../../farm/groups.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/choices.dart';
import '../words/group_words.dart';

/// The longest name of a group or camp that fits on its button.
const longestName = 16;

/// The camp that someone taps, or the name of a new one that they type. Never both.
class PickedCamp extends ChangeNotifier {
  PickedCamp() {
    typed.addListener(_typing);
  }

  final typed = TextEditingController();
  String? _tapped;

  void _typing() {
    if (typed.text.isNotEmpty) _tapped = null;
    notifyListeners();
  }

  /// Null stands for no camp.
  void tap(String? camp) {
    typed.clear();
    _tapped = camp;
    notifyListeners();
  }

  /// The ID of a camp that is already on the farm, also when its name was typed. Null for a new camp.
  String? knownIn(Farm farm) => typed.text.trim().isEmpty ? _tapped : campCalled(farm, typed.text);

  /// Empty when there is no camp yet.
  String nameIn(Farm farm) => switch (knownIn(farm)) {
    final camp? => farm.campName(camp),
    null => typed.text.trim(),
  };

  /// Gives the ID of the camp, and adds it first when it is new. Null without a camp.
  Future<String?> saveIn(FarmBook book) async =>
      nameIn(book.farm).isEmpty ? null : knownIn(book.farm) ?? await book.addCamp(typed.text);

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }
}

/// The camp with this name, whether it is typed as Dam or dam.
String? campCalled(Farm farm, String name) =>
    farm.camps.where((camp) => farm.campName(camp).toLowerCase() == name.trim().toLowerCase()).firstOrNull;

/// The groups that stand in a camp, or Empty.
String groupsIn(Farm farm, String camp) {
  final names = [
    for (final group in farm.groups)
      if (group.camp == camp) groupTitle(group.name),
  ];
  return names.isEmpty ? tr('Empty') : names.join(', ');
}

/// The camps to choose from, each with the groups that stand there, and a field for a new one.
class CampPicker extends StatelessWidget {
  const CampPicker(this.picked, {super.key, this.without, this.orNone = false, this.fieldFirst = false});

  final PickedCamp picked;

  /// Left out, because the group stands there already.
  final String? without;

  /// Whether No camp is a choice too.
  final bool orNone;
  final bool fieldFirst;

  @override
  Widget build(BuildContext context) {
    final farm = FarmScope.of(context).farm;
    final camps = farm.camps.where((camp) => camp != without).toList();
    final field = TextField(
      controller: picked.typed,
      maxLength: longestName,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        hintText: camps.isEmpty
            ? (orNone ? tr('Name of the camp, if any') : tr('Name of the camp'))
            : (fieldFirst ? tr('A new camp, or choose') : tr('Or a new camp')),
        counterText: '',
      ),
    );
    return ListenableBuilder(
      listenable: picked,
      builder: (context, _) => Column(
        spacing: 6,
        children: [
          if (fieldFirst) field,
          if (camps.isNotEmpty)
            Choices<String?>(
              {for (final camp in camps) camp: farm.campName(camp), if (orNone) null: tr('No camp')},
              small: {for (final camp in camps) camp: groupsIn(farm, camp)},
              inRow: 3,
              // While a new name is typed, not one of them is picked.
              picked: picked.nameIn(farm).isNotEmpty && picked.knownIn(farm) == null
                  ? picked.typed.text
                  : picked.knownIn(farm),
              onPicked: picked.tap,
            ),
          if (!fieldFirst) field,
        ],
      ),
    );
  }
}
