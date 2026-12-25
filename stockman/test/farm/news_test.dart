import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/answers.dart';
import 'package:stockman/farm/attention.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/first_jobs.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/in_and_out.dart';
import 'package:stockman/farm/jobs/condition.dart';
import 'package:stockman/farm/jobs/weigh.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/problems.dart';
import 'package:stockman/farm/questions.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/sessions.dart';
import 'package:stockman/farm/take_over.dart';
import 'package:stockman/farm/undo.dart';

import '../stand_ins.dart';

void main() {
  late List<Received> service;
  late MemoryStore annasPhone;
  late FarmBook anna, ben;
  late String one, valley, river;

  Future<void> connect(FarmBook book) async {
    for (final record in book.unsent) {
      service.add(Received(service.length + 1, record));
    }
    await book.receive([...service]);
  }

  Future<void> connectBoth([FarmBook? first]) async {
    final second = first == ben ? anna : ben;
    await connect(first ?? anna);
    await connect(second);
    await connect(first ?? anna);
  }

  /// Another phone, on which someone joins the farm.
  Future<FarmBook> join(String person, Profile profile) async {
    final book = await openBook(MemoryStore(), device: 'phone-$person', person: person);
    await connect(book);
    await book.joinFarm(personName: '${person[0].toUpperCase()}${person.substring(1)}', profile: profile);
    await connect(book);
    return book;
  }

  setUp(() async {
    service = [];
    annasPhone = MemoryStore();
    anna = await smallFarm(annasPhone);
    river = await anna.addCamp('River');
    one = anna.farm.groups.first.id;
    valley = anna.farm.groups.last.camp!;
    await connect(anna);
    ben = await join('ben', Profile.foreman);
    await connectBoth();
  });

  News newsOf(FarmBook book) => book.farm.newsFor(book.me.person);
  List<String> workFor(FarmBook book) => [for (final done in newsOf(book).work) done.record.kind];
  List<String> noticesFor(FarmBook book) => [for (final record in newsOf(book).notices) record.kind];
  Animal animal(FarmBook book, String tag) => book.farm.cattle.firstWhere((animal) => animal.tag == tag);

  test('whoever joins gets no news about what was there already', () {
    expect([...workFor(ben), ...noticesFor(ben)], isEmpty);
    expect(workFor(anna), isEmpty);
    expect(noticesFor(anna), ['person-joined']);
  });

  test('what someone did is news for the others, until they looked', () async {
    await ben.moveGroup(one, camp: river);
    await ben.addCamp('North');
    await anna.addCamp('South');
    await connectBoth();
    expect(workFor(anna), ['camp-added', 'group-moved'], reason: 'the newest first');
    expect(workFor(ben), ['camp-added'], reason: 'his own work is no news');

    // More comes in after she looked. Only that is news.
    await anna.newsSeen();
    expect(workFor(anna), isEmpty);
    await ben.moveGroup(one, camp: valley);
    await connectBoth();
    expect(workFor(anna), ['group-moved']);
    expect(workFor(ben), ['camp-added'], reason: 'that Anna looked is not news, and she can\'t look for him');
  });

  test('what was saved before you looked, but came in later, is still news', () async {
    await ben.moveGroup(one, camp: river);
    await anna.newsSeen();
    await connectBoth();
    expect(workFor(anna), ['group-moved']);
  });

  test('it stays put away when the app is closed and opened', () async {
    await ben.moveGroup(one, camp: river);
    await connectBoth();
    await anna.newsSeen();
    await anna.noticeSeen(newsOf(anna).notices.single);
    anna = await openBook(annasPhone);
    expect([...workFor(anna), ...noticesFor(anna)], isEmpty);
  });

  test('a session is one change, however many weights are in it', () async {
    final session = await ben.startSession(groups: [one], jobs: [const Weigh()]);
    for (final tag in ['0017', '17']) {
      await ben.record(session, animal(ben, tag).id, const Weigh(), {Weigh.grams: 300000});
    }
    await ben.moveGroup(one, camp: river);
    await ben.record(session, animal(ben, '18').id, const Weigh(), {Weigh.grams: 310000});
    await connectBoth();
    final work = newsOf(anna).work;
    expect([for (final done in work) done.session ?? done.record.kind], [session, 'group-moved']);
    expect(noticesFor(anna), ['person-joined'], reason: 'starting a session is no takeover');
  });

  test('a new name for yourself or a new tag colour is too small to tell', () async {
    await ben.renameMe('Benny');
    await ben.addTagColour('pink');
    await connectBoth();
    expect(workFor(anna), isEmpty);
  });

  test('that someone was asked what they think of the app is no news, and nothing that waits', () async {
    await ben.askedWhatYouThink();
    expect((ben.unsent.length, ben.waiting.length), (1, 0));
    await connectBoth();
    expect(workFor(anna), isEmpty);
  });

  test('OK puts away one notice, and looking at the work puts away none', () async {
    await join('cara', Profile.worker);
    await connectBoth();
    expect(noticesFor(anna), ['person-joined', 'person-joined']);
    final first = newsOf(anna).notices.first;
    await anna.newsSeen();
    await anna.noticeSeen(first);
    expect(newsOf(anna).notices.single.person, 'cara');
    // Ben has his own OK.
    await connectBoth();
    expect(newsOf(ben).notices.single.person, 'cara');
  });

  test('another profile is told to the others, not to who changed it', () async {
    await anna.changeProfile('ben', Profile.worker);
    await connectBoth();
    expect(noticesFor(ben), ['profile-changed']);
    expect(noticesFor(anna), ['person-joined']);
  });

  test('a session that someone took over is told to everyone but the one who took it', () async {
    final cara = await join('cara', Profile.worker);
    final session = await anna.startSession(groups: [one], jobs: [const Weigh()]);
    await connectBoth();
    await ben.takeOver(session);
    await connectBoth();
    expect(workFor(anna), isEmpty, reason: 'that he asks is shown in the session itself');
    await anna.giveUp(session);
    await connectBoth();
    await connect(cara);
    for (final book in [anna, cara]) {
      final notice = newsOf(book).notices.last;
      expect(book.farm.takeover(notice), (session: session, by: 'ben', from: 'anna'));
    }
    expect(noticesFor(ben), ['person-joined'], reason: 'only that Cara came');
  });

  test('when two people take the session of someone who left, only the one who got it is told', () async {
    final cara = await join('cara', Profile.foreman);
    await connectBoth();
    final session = await cara.startSession(groups: [one], jobs: [const Weigh()]);
    await connect(cara);
    await connectBoth();
    await anna.removePerson('cara');
    await connectBoth();
    await anna.takeOver(session);
    await ben.takeOver(session);
    await connectBoth(ben);
    expect(anna.farm.session(session)!.recorder, isNotEmpty);
    expect(anna.farm.whoRecords(session)!.person, 'ben');
    final notice = newsOf(anna).notices.last;
    expect(anna.farm.takeover(notice), (session: session, by: 'ben', from: 'cara'));
    expect(newsOf(ben).notices.where((one) => ben.farm.takeover(one) != null), isEmpty);
  });

  group('an answer', () {
    Question ask() => anna.farm.questions.single;

    Future<void> disagree() async {
      await anna.moveGroup(one, camp: river);
      await ben.moveGroup(one, camp: valley);
      await connectBoth();
    }

    for (final annaFirst in [true, false]) {
      test('from two people at once, ${annaFirst ? 'Anna' : 'Ben'} first', () async {
        await disagree();
        final id = ask().id;
        await anna.answerQuestion(id, river);
        await ben.answerQuestion(id, valley);
        await connectBoth(annaFirst ? anna : ben);
        final first = annaFirst ? anna : ben, second = annaFirst ? ben : anna;
        for (final farm in [anna.farm, ben.farm]) {
          expect(farm.questions, isEmpty);
          expect(farm.group(one)!.camp, annaFirst ? river : valley);
        }
        // Only the second one hears that someone else answered.
        expect(noticesFor(first), isNot(contains('question-answered')));
        expect(newsOf(second).notices.last.person, first.me.person);
        expect(newsOf(second).notices.where((one) => one.answers != null), hasLength(1));
      });
    }

    test('comes too late when the other one is known, and saves nothing', () async {
      await disagree();
      final id = ask().id;
      await anna.answerQuestion(id, river);
      await connectBoth();
      final before = ben.farm.records.length;
      await expectLater(ben.answerQuestion(id, valley), throwsA(FarmProblem.alreadyDone));
      expect(ben.farm.records, hasLength(before));
      expect(ben.farm.group(one)!.camp, river);
    });

    test('can make one animal of a tag that was used twice', () async {
      await anna.addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'cow')]);
      await ben.addCattle([const NewAnimal(tag: '0450', colour: 'blue', kind: 'heifer')]);
      await connectBoth();
      expect(anna.farm.cattle.where((animal) => animal.tag == '0450'), hasLength(2));
      await anna.answerQuestion(ask().id, oneAnimal);
      await connectBoth();
      for (final farm in [anna.farm, ben.farm]) {
        expect(farm.questions, isEmpty);
        expect(farm.cattle.where((animal) => animal.tag == '0450'), hasLength(1));
      }
    });

    test('is not for a worker, who does not hear of it either', () async {
      final cara = await join('cara', Profile.worker);
      await disagree();
      await connect(cara);
      final id = ask().id;
      await expectLater(cara.answerQuestion(id, river), throwsA(FarmProblem.notAllowed));
      await anna.answerQuestion(id, river);
      await connect(anna);
      await connect(cara);
      expect(noticesFor(cara), isEmpty);
      expect(cara.farm.group(one)!.camp, river);
    });
  });

  test('what someone looked at leaves no trace in the farm, and nothing is saved without news', () async {
    final before = anna.farm.records.length;
    await anna.newsSeen();
    expect(anna.farm.records, hasLength(before));

    await ben.moveGroup(one, camp: river);
    await connectBoth();
    final cow = animal(anna, '0017').id;
    List<List<String>> histories(FarmBook book) => [
      for (final thing in [cow, one, 'anna']) [for (final record in book.farm.history(thing)) record.id],
    ];
    final now = histories(anna);
    // A worker looks too.
    final cara = await join('cara', Profile.worker);
    await anna.newsSeen();
    await ben.addCamp('North');
    await connectBoth();
    await connect(cara);
    await cara.newsSeen();
    await connect(cara);
    await connectBoth();
    expect(anna.farm.records.where((one) => one.kind == 'news-seen').map((one) => one.person), [
      'anna',
      'cara',
    ]);
    // An older app sees a record without changes that is about nothing, so it shows it nowhere.
    expect(histories(anna), now);
    expect(anna.farm.records.where((one) => one.kind == 'news-seen').expand((one) => one.changes), isEmpty);
  });

  test('what someone looked at is not counted as waiting', () async {
    await ben.addCamp('South');
    await connectBoth();
    await anna.newsSeen();
    expect((anna.unsent.length, anna.waiting.length), (1, 0));
    await anna.addCamp('North');
    expect(anna.waiting.single.kind, 'camp-added');
  });

  for (final (how, reason) in [('sold', 'Sold'), ('died', 'Died'), ('missing', 'Missing')]) {
    for (final annaFirst in [true, false]) {
      test('$how on one phone, in a session of the other, ${annaFirst ? 'Anna' : 'Ben'} first', () async {
        final cow = animal(anna, '0017').id;
        final session = await ben.startSession(groups: [one], jobs: const [Weigh(), Condition()]);
        await ben.record(session, cow, const Weigh(), {Weigh.grams: 348500});
        // Anna's phone does not know of the session.
        final gone = await switch (how) {
          'sold' => anna.sellCattle([cow], to: 'farmer', buyer: 'Sample Farmer'),
          'died' => anna.recordDeath(cow, cause: 'unknown'),
          _ => anna.markMissing([cow]),
        };
        expect(ben.farm.session(session)!.toDo(cow, const Condition()), isTrue);

        await connectBoth(annaFirst ? anna : ben);
        for (final phone in [anna, ben]) {
          final now = phone.farm.session(session)!;
          expect(now.toDo(cow, const Condition()), isFalse);
          expect(now.skip(cow, const Condition())!.reason, reason);
          expect(now.result(cow, const Weigh())!.data, {Weigh.grams: 348500}, reason: 'what was done stays');
        }

        await anna.undo(gone);
        await connectBoth();
        expect(ben.farm.session(session)!.toDo(cow, const Condition()), isTrue);
      });

      test('$how, and it stays so in a finished session, ${annaFirst ? 'Anna' : 'Ben'} first', () async {
        final cow = animal(anna, '0017').id;
        final session = await ben.startSession(groups: [one], jobs: const [Weigh()]);
        // For one session Anna's phone knows that it is there, and for the other not.
        if (annaFirst) await connectBoth();
        final gone = await switch (how) {
          'sold' => anna.sellCattle([cow], to: 'farmer', buyer: 'Sample Farmer'),
          'died' => anna.recordDeath(cow, cause: 'unknown'),
          _ => anna.markMissing([cow]),
        };
        await connectBoth();
        // It is still missing when nobody is reminded of it any more.
        if (how == 'missing') await ben.attentionDone(cow, Waits.missing);
        await ben.finishSession(session, reason: 'Animal absent');
        await connectBoth();
        String? said(FarmBook phone) => phone.farm.session(session)!.skip(cow, const Weigh())?.reason;
        expect([said(anna), said(ben)], [reason, reason]);

        // It comes back, and leaves again another way.
        how == 'missing' ? await anna.markFound(cow) : await anna.undo(gone);
        await connectBoth();
        expect([said(anna), said(ben)], [reason, reason]);
        await anna.recordDeath(cow, cause: 'unknown');
        await connectBoth();
        expect([said(anna), said(ben)], [reason, reason]);
      });
    }
  }
}
