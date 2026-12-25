import 'package:flutter/material.dart';

import '../../farm/groups.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import 'pick_camp.dart';

/// Asks which camp gets another name or goes. Camps have no page of their own.
Future<void> openChangeCamp(BuildContext context) => showSheet(
  context,
  title: tr('Change a camp'),
  builder: (sheet) {
    final farm = FarmScope.of(sheet).farm;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final camp in farm.camps)
          ListTile(
            contentPadding: EdgeInsets.zero,
            shape: const Border(bottom: BorderSide(color: Look.line)),
            title: Text(farm.campName(camp), style: Look.strong),
            subtitle: Text(groupsIn(farm, camp)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.of(sheet).pop();
              showSheet(context, title: farm.campName(camp), builder: (_) => _ChangeCamp(camp));
            },
          ),
        const SizedBox(height: 8),
        TextButton(onPressed: () => Navigator.of(sheet).pop(), child: Text(tr('Close'))),
      ],
    );
  },
);

class _ChangeCamp extends StatefulWidget {
  const _ChangeCamp(this.camp);

  final String camp;

  @override
  State<_ChangeCamp> createState() => _ChangeCampState();
}

class _ChangeCampState extends State<_ChangeCamp> {
  final _name = TextEditingController();
  late String _was;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_name.text.isEmpty) _name.text = _was = FarmScope.of(context).farm.campName(widget.camp);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _then(Future<void> Function() save, String said) async {
    final messenger = ScaffoldMessenger.of(context);
    await save();
    messenger.showSnackBar(SnackBar(content: Text(said)));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, book = scope.book;
    final groups = farm.groups.where((group) => group.camp == widget.camp).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _name,
          maxLength: longestName,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: tr('Name of the camp'), counterText: ''),
        ),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: _name,
          builder: (context, _) {
            final name = _name.text.trim(), known = campCalled(farm, name);
            final wrong = name.isEmpty
                ? tr('Type a name')
                : name == _was
                ? tr('Type another name')
                : (known == null || known == widget.camp
                      ? null
                      : tr('{camp} is already a camp', {'camp': farm.campName(known)}));
            return SaveButton(
              wrong ?? tr('Call it {name}', {'name': name}),
              onSave: wrong == null
                  ? () => _then(
                      () => book.renameCamp(widget.camp, name),
                      tr('{was} is now {name}', {'was': _was, 'name': name}),
                    )
                  : null,
            );
          },
        ),
        const SizedBox(height: 10),
        if (groups > 0)
          Text(
            tr(
              groups == 1
                  ? '{groups} stands here, so this camp can\'t be removed.'
                  : '{groups} stand here, so this camp can\'t be removed.',
              {'groups': groupsIn(farm, widget.camp)},
            ),
            style: Look.small,
          )
        else
          SaveButton(
            tr('Remove {was}', {'was': _was}),
            warns: true,
            onSave: () => _then(() => book.removeCamp(widget.camp), tr('{was} is removed', {'was': _was})),
          ),
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Cancel'))),
      ],
    );
  }
}
