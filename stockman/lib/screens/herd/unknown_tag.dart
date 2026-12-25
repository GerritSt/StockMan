import 'package:flutter/material.dart';

import '../../farm/cattle.dart';
import '../../farm/people.dart';
import '../../farm/sessions.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import 'animal_details.dart';
import 'typed_tag.dart';

/// Adds one tag that was found during a session. Gives the ID of the new animal, or null when nothing
/// was added. A worker may do this too.
Future<String?> openUnknownTag(BuildContext context, {required String tag, required String sessionId}) =>
    showSheet(
      context,
      title: tr('Add {tag}?', {'tag': tag}),
      builder: (_) => _UnknownTag(tag: tag, sessionId: sessionId),
    );

class _UnknownTag extends StatefulWidget {
  const _UnknownTag({required this.tag, required this.sessionId});

  final String tag, sessionId;

  @override
  State<_UnknownTag> createState() => _UnknownTagState();
}

class _UnknownTagState extends State<_UnknownTag> {
  var _details = const AnimalDetails();

  Future<void> _add() async {
    final scope = FarmScope.of(context), sheet = Navigator.of(context);
    final groups = scope.farm.session(widget.sessionId)?.groups ?? const [];
    final id = await scope.book.addCattleInSession(
      widget.sessionId,
      // With one group in the session, it is clear where the animal belongs.
      _details.withTag(widget.tag, group: groups.length == 1 ? groups.single : null),
    );
    sheet.pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), warning = tagWarning(scope.farm, widget.tag);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (warning.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(warning, style: Look.strong.copyWith(color: Look.warning)),
          ),
        DetailsForm(_details, onChanged: (details) => setState(() => _details = details)),
        SaveButton(
          tr('Add {tag} and record', {'tag': widget.tag}),
          onSave: scope.can(Act.addTagInSession) ? _add : null,
        ),
        const SizedBox(height: 4),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}
