import 'package:flutter/material.dart';

import '../../farm/groups.dart';
import '../../farm/jobs/weigh.dart';
import '../../farm/problems.dart';
import '../../farm/sessions.dart';
import '../farm_scope.dart';
import '../look/header.dart';
import '../words/problem_words.dart';
import 'session_page.dart';

/// Picks the groups and jobs of a new session, and opens it.
Future<void> openNewSession(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _NewSession()));

class _NewSession extends StatefulWidget {
  const _NewSession();

  @override
  State<_NewSession> createState() => _NewSessionState();
}

class _NewSessionState extends State<_NewSession> {
  final _groups = <String>{};
  String? _problem;
  bool _busy = false;

  Future<void> _start() async {
    setState(() => _busy = true);
    try {
      final session = await FarmScope.of(
        context,
      ).book.startSession(groups: _groups.toList(), jobs: const [Weigh()]);
      if (!mounted) return;
      Navigator.of(context).pop();
      await openSession(context, session);
    } on FarmProblem catch (problem) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _problem = problemWords(problem);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const FarmHeader('New session'),
    body: ListView(
      children: [
        for (final group in FarmScope.of(context).farm.groups)
          CheckboxListTile(
            title: Text('Group ${group.name}'),
            secondary: Text('${group.cattle.length}'),
            value: _groups.contains(group.id),
            onChanged: (picked) => setState(() => picked! ? _groups.add(group.id) : _groups.remove(group.id)),
          ),
        if (_problem != null) ListTile(title: Text(_problem!)),
      ],
    ),
    bottomNavigationBar: SafeArea(
      child: FilledButton(
        onPressed: _groups.isEmpty || _busy ? null : _start,
        child: const Text('Start weighing'),
      ),
    ),
  );
}
