import 'package:flutter/material.dart';

import '../../farm/farm_book.dart';
import '../../farm/news.dart';
import '../../farm/people.dart';
import '../../farm/record.dart';
import '../../words/words.dart';
import '../farm_scope.dart';
import '../look/look.dart';
import '../look/popup.dart';
import '../look/save_button.dart';
import '../look/word_button.dart';
import '../words/day_words.dart';
import '../words/news_words.dart';
import '../words/problem_words.dart';
import 'question_cards.dart';

/// What the others on this farm did since you last looked. On Farm and Work, and empty without news.
class WhatChanged extends StatelessWidget {
  const WhatChanged({super.key});

  /// More of them would push the page out of view. The next ones come after OK.
  static const _notices = 3;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, me = scope.book.me.person;
    final news = farm.newsFor(me);
    return Column(
      children: [
        if (news.work.isNotEmpty) _WorkStrip(news.work),
        for (final record in news.notices.take(_notices))
          _NoticeStrip(
            noticeWords(farm, record, me: me, today: scope.book.today),
            onOk: () => _putAway(context, scope.book, record),
          ),
      ],
    );
  }

  Future<void> _putAway(BuildContext context, FarmBook book, Record notice) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await book.noticeSeen(notice);
    } catch (problem) {
      messenger.showSnackBar(SnackBar(content: Text(problemWords(problem))));
    }
  }
}

/// 3 changes by Ben, 1 to answer.
class _WorkStrip extends StatelessWidget {
  const _WorkStrip(this.work);

  final List<Done> work;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), title = changesWords(scope.farm, work);
    final toAnswer = questionsFor(scope).length;
    return _Strip(
      onTap: () => showSheet(context, title: title, builder: (_) => const _News()),
      children: [
        const Icon(Icons.cloud_done_outlined, color: Look.main, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                if (toAnswer > 0)
                  TextSpan(
                    text: tr(', {toAnswer} to answer', {'toAnswer': toAnswer}),
                    style: Look.strong.copyWith(color: Look.warning),
                  ),
              ],
            ),
          ),
        ),
        const Icon(Icons.chevron_right, color: Look.main),
      ],
    );
  }
}

class _NoticeStrip extends StatelessWidget {
  const _NoticeStrip(this.words, {required this.onOk});

  final String words;
  final VoidCallback onOk;

  @override
  Widget build(BuildContext context) => _Strip(
    children: [
      Expanded(child: Text(words)),
      WordButton(tr('OK'), onPressed: onOk),
    ],
  );
}

class _Strip extends StatelessWidget {
  const _Strip({this.onTap, required this.children});

  final VoidCallback? onTap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: Look.tint,
    shape: const Border(bottom: BorderSide(color: Look.line)),
    child: InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(Look.side, 4, 10, 4),
        child: Row(children: children),
      ),
    ),
  );
}

/// The sheet behind the strip: what is still to answer, and what the others did.
class _News extends StatelessWidget {
  const _News();

  /// After a long time without signal there can be hundreds. The history of each animal has them all.
  static const _lines = 20;

  @override
  Widget build(BuildContext context) {
    final scope = FarmScope.of(context), farm = scope.farm, book = scope.book;
    final work = farm.newsFor(book.me.person).work;
    final questions = questionsFor(scope);
    final people = {for (final done in work) farm.personName(done.record.person)};
    final page = Navigator.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (questions.isNotEmpty) ...[
          _Heading(tr('To answer')),
          for (final question in questions) QuestionRow(question, inSheet: true),
          const SizedBox(height: 14),
        ],
        if (work.isNotEmpty)
          _Heading(
            people.length == 1 ? tr('What {person} did', {'person': people.single}) : tr('What they did'),
          ),
        for (final done in work.take(_lines))
          _Line(
            time: momentWords(done.record.at, today: book.today),
            words: doneWords(farm, done, today: book.today),
            by: people.length == 1 ? null : farm.personName(done.record.person),
          ),
        if (work.length > _lines)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(tr('and {n} more', {'n': work.length - _lines}), style: Look.small),
          ),
        const SizedBox(height: 14),
        SaveButton(
          questions.isEmpty ? tr('Seen') : tr('Seen, answer later'),
          onSave: () async {
            await book.newsSeen();
            if (page.mounted) page.pop();
          },
        ),
        TextButton(onPressed: page.pop, child: Text(tr('Close'))),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.words);

  final String words;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.only(bottom: 8),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: Look.line)),
    ),
    child: Text(words, style: Look.strong),
  );
}

class _Line extends StatelessWidget {
  const _Line({required this.time, required this.words, this.by});

  final String time;
  final (String, String) words;

  /// Who did it, when it was not only one person.
  final String? by;

  @override
  Widget build(BuildContext context) {
    final small = [if (words.$2.isNotEmpty) words.$2, ?by].join(', ');
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Look.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 74, child: Text(time, style: Look.small)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(words.$1, style: Look.strong),
                if (small.isNotEmpty) Text(small, style: Look.small),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
