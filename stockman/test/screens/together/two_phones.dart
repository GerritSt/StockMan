import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/news.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/screens/app.dart';
import 'package:stockman/screens/farm_scope.dart';
import 'package:stockman/screens/look/look.dart';
import 'package:stockman/sharing/farm_sharing.dart';

import '../../pictures.dart';
import '../../sharing/stand_in_service.dart';
import '../../stand_ins.dart';

export '../herd/on_farm.dart' show button, isOff, tapOn, type;

/// One of the phones, with the way it reaches the others.
class OnePhone {
  OnePhone(this.person, Online online) : service = online.as(person);

  final String person;
  final StandInService service;
  final store = MemoryStore();
  late FarmBook book;

  FarmSharing get sharing => FarmSharing(book, service);
  Farm get farm => book.farm;
  Future<void> readNotices() async {
    for (final notice in farm.newsFor(person).notices) {
      await book.noticeSeen(notice);
    }
  }

  String get name => '${person[0].toUpperCase()}${person.substring(1)}';

  Animal animal(String tag) => farm.cattle.firstWhere((animal) => animal.tag == tag);
  Group group(String name) => farm.groups.firstWhere((group) => group.name == name);
  String camp(String name) => farm.camps.firstWhere((camp) => farm.campName(camp) == name);
}

/// Anna and Ben, each with a phone, on one farm. Anna is the farmer.
class TwoPhones {
  final online = Online();
  late final anna = OnePhone('anna', online), ben = OnePhone('ben', online);
  bool _joined = false;

  /// Both have the farm that [fill] makes, or the small farm, and know of each other.
  static Future<TwoPhones> start({
    Profile ben = Profile.foreman,
    Future<void> Function(FarmBook book)? fill,
  }) async {
    final two = TwoPhones();
    await two.alone(fill);
    await two.join(two.ben, ben);
    // That Ben joined is news for Anna. The tests start after she read it.
    await two.anna.readNotices();
    await two.connect();
    return two;
  }

  /// Only Anna, on a farm that nobody else was invited to.
  Future<void> alone([Future<void> Function(FarmBook book)? fill]) async {
    anna.book = await openBook(anna.store);
    // Not a sample farm, because that has small jobs of its own on the Work page.
    await anna.book.startFarm(name: 'Sample Farm', personName: 'Anna', sample: false);
    await (fill ?? _smallFarm)(anna.book);
  }

  /// 0017, 17 and 18 in Group 1 on Hill, and 204 in Group 2 in Valley.
  static Future<void> _smallFarm(FarmBook book) async {
    final one = await book.addGroup('1', camp: await book.addCamp('Hill'));
    final two = await book.addGroup('2', camp: await book.addCamp('Valley'));
    await book.addCattle([
      NewAnimal(tag: '0017', colour: 'yellow', kind: 'cow', group: one),
      NewAnimal(tag: '17', colour: 'yellow', kind: 'heifer', group: one),
      NewAnimal(tag: '18', colour: 'blue', kind: 'cow', group: one),
      NewAnimal(tag: '204', colour: 'green', kind: 'bull', group: two),
    ]);
  }

  /// Shows the farm on this phone, with its three pages.
  Future<void> show(
    WidgetTester tester,
    OnePhone phone, {
    double width = 360,
    double height = 720,
    double text = 1,
  }) async {
    onPhone(tester, width: width, height: height, text: text);
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        debugShowCheckedModeBanner: false,
        theme: farmTheme(),
        builder: (_, pages) => OpenFarm(book: phone.book, sharing: phone.sharing, child: pages!),
        home: const FarmPages(),
      ),
    );
    await tester.pumpAndSettle();
    // The photo needs real time.
    await tester.runAsync(
      () => precacheImage(
        const AssetImage('assets/images/sample_farm.jpg'),
        tester.element(find.byType(FarmPages)),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Someone gets the farm with a code of Anna.
  Future<void> join(OnePhone phone, Profile profile) async {
    _joined = true;
    final code = await anna.sharing.invite(profile);
    await phone.service.joinFarm(code, person: phone.person);
    phone.book = await openBook(phone.store, device: 'phone-${phone.person}', person: phone.person);
    await phone.sharing.fetchFarm();
    await phone.book.joinFarm(personName: phone.name, profile: profile);
    await phone.sharing.contact();
    await anna.sharing.contact();
  }

  /// Without signal for both of them.
  Future<void> loseSignal() async {
    for (final phone in [anna, ben]) {
      phone.service.noSignal = true;
      await lookFor(phone);
    }
  }

  /// One phone tries to reach the service, and it doesn't matter whether that works.
  Future<void> lookFor(OnePhone phone) async {
    try {
      await phone.sharing.contact();
    } catch (_) {
      return;
    }
  }

  /// A contact that was busy already doesn't take along what was saved since.
  Future<void> sendAll(OnePhone phone) async {
    do {
      await phone.sharing.contact();
    } while (phone.book.unsent.isNotEmpty);
    await phone.sharing.contact();
  }

  /// Both have signal again, the [first] one a moment earlier. Then both know everything.
  Future<void> connect([OnePhone? first]) async {
    final one = first ?? anna, two = one == anna ? ben : anna;
    one.service.noSignal = false;
    await sendAll(one);
    two.service.noSignal = false;
    await sendAll(two);
    await sendAll(one);
  }

  /// A phone has a clock that tries again and again. It stops only when the farm closes.
  Future<void> end(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    anna.book.close();
    if (_joined) ben.book.close();
    await tester.pump(const Duration(seconds: 1));
  }
}
