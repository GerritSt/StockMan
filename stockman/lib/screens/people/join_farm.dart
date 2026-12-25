import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../farm/cattle.dart';
import '../../farm/farm.dart';
import '../../farm/people.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../start/bring_farm.dart';
import '../start/form_page.dart';
import '../start/start_farm.dart';
import '../words/profile_words.dart';

/// Joins a farm with a code from someone who is on it.
Future<void> openJoinFarm(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _JoinPage()));

class _JoinPage extends StatefulWidget {
  const _JoinPage();

  @override
  State<_JoinPage> createState() => _JoinPageState();
}

class _JoinPageState extends State<_JoinPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  String? get _missing {
    final left = 8 - _code.text.replaceAll(' ', '').length;
    if (left == 8) return tr('Type the code');
    if (left > 0) return left == 1 ? tr('1 more digit') : tr('{left} more digits', {'left': left});
    return null;
  }

  Future<void> _join() async {
    // Null in the first minutes, when no farm is open.
    final open = context.getInheritedWidgetOfExactType<FarmScope>();
    final app = AppScope.of(context), phone = app.phone;
    final myName = open?.farm.personName(open.book.me.person) ?? phone.account.user!.name;

    final on = await phone.service.joinFarm(_code.text.replaceAll(' ', ''), person: phone.newId());
    if (on.farm == open?.book.me.farm) {
      // It was a code for the farm that is open already.
      if (mounted) Navigator.of(context).popUntil((page) => page.isFirst);
      return;
    }
    final (onPhone, farm) = await bringFarm(phone, on, myName: myName);
    if (!mounted) return;
    await _showFarm(context, farm, on.profile);
    await goToFarm(app, onPhone);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _code,
    builder: (context, _) => FormPage(
      title: tr('Join a farm'),
      button: tr('Join the farm'),
      missing: _missing,
      onDone: _join,
      fields: [
        ExcludeSemantics(child: Text(tr('Code'), style: Look.strong.copyWith(fontSize: 15))),
        const SizedBox(height: 5),
        Semantics(
          label: tr('Code'),
          child: TextField(
            controller: _code,
            autofocus: true,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [_FourAndFour()],
            style: Look.heading.copyWith(fontSize: 32, letterSpacing: 3.8),
          ),
        ),
      ],
    ),
  );
}

/// Shows the eight digits as 4829 1357, also when they were pasted with other signs around them.
class _FourAndFour extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    // Only the digits before the cursor say where it goes.
    String digits(String text) => text.replaceAll(RegExp(r'\D'), '');
    String spaced(String text) => text.length > 4 ? '${text.substring(0, 4)} ${text.substring(4)}' : text;
    final all = digits(now.text), code = all.length > 8 ? all.substring(0, 8) : all;
    final cursor = now.selection.end < 0 ? now.text.length : now.selection.end;
    final before = digits(now.text.substring(0, cursor));
    return TextEditingValue(
      text: spaced(code),
      selection: TextSelection.collapsed(
        offset: spaced(before.length > 8 ? before.substring(0, 8) : before).length,
      ),
    );
  }
}

/// Says which farm it is, before it opens. Closing this opens the farm too.
Future<void> _showFarm(BuildContext context, Farm farm, Profile profile) => showSheet(
  context,
  title: tr('You are on {farmName}', {'farmName': farm.farmName}),
  builder: (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (what, value) in [
        (tr('You are the'), profileWords(profile)),
        (tr('People'), '${farm.people.length}'),
        (tr('Cattle'), '${farm.cattle.length}'),
      ])
        Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Look.line)),
          ),
          child: Row(
            children: [
              Expanded(child: Text(what)),
              Text(value, style: Look.strong),
            ],
          ),
        ),
      const SizedBox(height: 10),
      FilledButton(onPressed: () => Navigator.of(context).pop(), child: Text(tr('Open the farm'))),
    ],
  ),
);
