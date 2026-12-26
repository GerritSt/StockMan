import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../farm/people.dart';
import '../../words/words.dart';
import '../../farm/photos.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../look/look.dart';
import '../words/profile_words.dart';
import 'change_person.dart';
import 'invite.dart';
import 'person_sheet.dart';

/// Who is on the farm, and inviting someone.
Future<void> openPeople(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _PeoplePage()));

class _PeoplePage extends StatefulWidget {
  const _PeoplePage();

  @override
  State<_PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<_PeoplePage> {
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    followService(FarmScope.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, me = scope.book.me.person;
    final mayChange = scope.can(Act.changePeople), code = mayChange ? openCode(scope.book) : null;
    return Scaffold(
      appBar: FarmHeader(tr('People on the farm')),
      body: ListView(
        children: [
          _PersonRow(
            name: farm.personName(me),
            photo: farm.facePhoto(me)?.bytes,
            isMe: true,
            line: profileWords(farm.profileOf(me)),
          ),
          for (final person in farm.people)
            if (person != me)
              _PersonRow(
                name: farm.personName(person),
                photo: farm.facePhoto(person)?.bytes,
                line: profileWords(farm.profileOf(person)),
                onTap: mayChange ? () => openPerson(context, person) : null,
              ),
          if (code != null)
            _PersonRow(
              name: profileWords(code.profile),
              line: tr('Not joined yet'),
              joined: false,
              value: code.inWords,
              onTap: () => _invite(context),
            ),
        ],
      ),
      bottomNavigationBar: !mayChange
          ? null
          : SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const DoubleLine(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Look.boxSide, vertical: 9),
                    child: FilledButton(onPressed: () => _invite(context), child: Text(tr('Invite someone'))),
                  ),
                ],
              ),
            ),
    );
  }

  Future<void> _invite(BuildContext context) async {
    await openInvite(context);
    // A new code stands in the list, and one that was taken back is gone.
    if (mounted) setState(() {});
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.line,
    this.photo,
    this.isMe = false,
    this.joined = true,
    this.value,
    this.onTap,
  });

  final String name, line;
  final Uint8List? photo;
  final bool isMe, joined;
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.fromLTRB(Look.side, 6, 8, 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        children: [
          ExcludeSemantics(child: _sign()),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? tr('{name}, you', {'name': name}) : name,
                  style: Look.heading.copyWith(fontSize: 18, height: 1.2),
                ),
                Text(line, style: Look.small),
              ],
            ),
          ),
          if (value case final value?) Text(value, style: Look.plain.copyWith(color: Look.quiet)),
          const SizedBox(width: 8),
          SizedBox(
            width: 24,
            child: onTap == null ? null : const Icon(Icons.chevron_right, color: Look.main),
          ),
        ],
      ),
    ),
  );

  Widget _sign() => joined
      ? PersonSign(name, photo: photo, size: 28, colour: isMe ? Look.main : Look.warning)
      : const Icon(Icons.person_add_alt_outlined, size: 28, color: Look.quiet);
}
