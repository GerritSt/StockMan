import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/cattle.dart';
import 'package:stockman/farm/farm.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/groups.dart';
import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/photo_file.dart';
import 'package:stockman/farm/photos.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/farm/undo.dart';
import 'package:stockman/sharing/farm_service.dart';
import 'package:stockman/sharing/farm_sharing.dart';
import 'package:stockman/sharing/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../stand_ins.dart';
import 'stand_in_service.dart';

/// Someone with a phone that has the farm, and that can be closed and opened again.
class Person {
  Person(this.name, Online online) : service = online.as(name);

  final String name;
  final StandInService service;
  final store = MemoryStore();
  late FarmBook book;
  int _opened = 0;

  FarmSharing get sharing => FarmSharing(book, service);
  Farm get farm => book.farm;

  Future<void> open() async => book = await FarmBook.open(
    store,
    me: Me(farm: 'farm', person: name, device: 'phone-$name'),
    clock: slowClock(),
    newId: easyIds('$name-${++_opened}'),
  );

  /// Closes the app and opens it again. What was not saved is gone.
  Future<void> reopen() async {
    close();
    await open();
  }

  void close() {
    if (_opened > 0) book.close();
  }
}

void main() {
  late Online online;
  late Person anna, ben;
  Future<void> begin() async {
    online = Online();
    anna = Person('anna', online);
    ben = Person('ben', online);
    await smallFarm(anna.store);
    await anna.open();
  }

  void end() {
    anna.close();
    ben.close();
  }

  setUp(begin);
  tearDown(end);

  /// A test with a clock that only moves when it is told to.
  void timed(String name, Future<void> Function(WidgetTester tester) body) =>
      testWidgets(name, (tester) async {
        await begin();
        await body(tester);
        end();
        await tester.pump();
      });

  /// Anna invites Ben, and Ben gets the farm.
  Future<void> together([Profile profile = Profile.foreman]) async {
    final code = await anna.sharing.invite(profile);
    await ben.service.joinFarm(code, person: 'ben');
    await ben.open();
    await ben.sharing.fetchFarm();
    await ben.book.joinFarm(personName: 'Ben', profile: profile);
    await ben.sharing.contact();
    await anna.sharing.contact();
  }

  /// Both phones show the same farm, and every record is online and on both phones once.
  void expectSame(int records) {
    final ids = [for (final text in online.recordsOf('farm')) (jsonDecode(text) as Data)['id']];
    expect(ids, hasLength(records));
    expect(ids.toSet(), hasLength(records));
    for (final person in [anna, ben]) {
      expect([for (final record in person.farm.records) record.id], ids, reason: person.name);
      expect(person.sharing.state.waiting, 0);
    }
  }

  group('a farm goes online', () {
    timed('only when someone is invited', (tester) async {
      await anna.book.addGroup('3');
      await anna.sharing.contact();
      anna.sharing.resume();
      await tester.pump(const Duration(minutes: 10));
      expect(anna.service.calls, isEmpty);
      expect(online.recordsOf('farm'), isEmpty);
      final state = anna.sharing.state;
      expect((state.shared, state.waiting, state.removed), (false, 0, false));
    });

    test('whole, before the code is there', () async {
      final code = await anna.sharing.invite(Profile.worker);
      expect(anna.service.calls, ['shareFarm', 'send', 'fetch', 'fetch', 'invite']);
      expect(online.recordsOf('farm'), hasLength(anna.store.own.length));
      expect(anna.sharing.state.shared, isTrue);

      final joined = await ben.service.joinFarm(code, person: 'ben');
      expect((joined.name, joined.sample, joined.profile), ('Sample farm', true, Profile.worker));
      await ben.open();
      await ben.sharing.fetchFarm();
      expect(ben.farm.cattle.map((animal) => animal.tag), anna.farm.cattle.map((animal) => animal.tag));
    });

    test('after another tap when the first one had no signal, or was closed halfway', () async {
      for (final function in ['shareFarm', 'send', 'fetch', 'invite']) {
        anna.service.problems[function] = ServiceProblem.noSignal;
        await expectLater(anna.sharing.invite(Profile.worker), throwsA(ServiceProblem.noSignal));
        await anna.reopen();
        anna.service.problems.clear();
      }
      expect(await anna.sharing.invite(Profile.worker), hasLength(8));
      expect(online.recordsOf('farm'), hasLength(anna.store.own.length));
    });
  });

  group('two phones that worked without signal end the same', () {
    for (final annaFirst in [true, false]) {
      for (final losesReplies in [false, true]) {
        test(
          '${annaFirst ? 'Anna' : 'Ben'} first, ${losesReplies ? 'replies get lost' : 'good signal'}',
          () async {
            await together();
            final before = online.recordsOf('farm').length;
            for (final person in [anna, ben]) {
              person.service.noSignal = true;
            }
            await anna.book.addGroup('3');
            await anna.book.addCamp('River');
            await ben.book.addGroup('4');
            await expectLater(ben.sharing.contact(), throwsA(ServiceProblem.noSignal));
            expect((anna.sharing.state.waiting, ben.sharing.state.waiting), (2, 1));

            final order = annaFirst ? [anna, ben] : [ben, anna];
            for (final person in order) {
              person.service
                ..noSignal = false
                ..losesReplies = losesReplies;
              if (losesReplies) {
                await expectLater(person.sharing.contact(), throwsA(ServiceProblem.noSignal));
                expect(person.sharing.state.waiting, isPositive, reason: 'it only counts when it came back');
                person.service.losesReplies = false;
              }
              await person.sharing.contact();
            }
            await order.first.sharing.contact();
            expectSame(before + 3);
            expect(anna.farm.groups.map((group) => group.name), ben.farm.groups.map((group) => group.name));
          },
        );
      }
    }
  });

  test('100 random stories, with the app closed at any moment', () async {
    for (var story = 0; story < 100; story++) {
      final chance = Random(story);
      end();
      await begin();
      await together();
      var saved = online.recordsOf('farm').length;
      for (var step = 0; step < 40; step++) {
        final person = [anna, ben][chance.nextInt(2)];
        person.service
          ..noSignal = chance.nextInt(3) == 0
          ..losesReplies = chance.nextInt(3) == 0;
        person.store.fails = false;
        switch (chance.nextInt(5)) {
          case 0 || 1:
            await person.book.addCamp('$story-$step');
            saved++;
          case 2:
            await person.sharing.contact().catchError((_) {});
          case 3:
            // The phone is full in the middle of receiving.
            person.store.fails = true;
            await person.sharing.contact().catchError((_) {});
          case 4:
            // The app is closed somewhere in the middle of a contact.
            final contact = person.sharing.contact().catchError((_) {});
            for (var wait = chance.nextInt(12); wait > 0; wait--) {
              await Future<void>.value();
            }
            await person.reopen();
            await contact;
        }
      }
      for (final person in [anna, ben, anna, ben]) {
        person.store.fails = false;
        person.service
          ..noSignal = false
          ..losesReplies = false;
        await person.reopen();
        await person.sharing.contact();
      }
      expectSame(saved);
    }
  });

  group('photos', () {
    final photo = File('test/farm/photos/herd-with-place.jpg').readAsBytesSync();
    List<String> kindsOnline() => [
      for (final text in online.recordsOf('farm')) (jsonDecode(text) as Data)['kind']! as String,
    ];
    String cow(Person person) => person.farm.cattle.first.id;

    test('go after everything else, one in each contact, and reach the other phone', () async {
      await together();
      final before = kindsOnline().length;
      anna.service.noSignal = true;
      await anna.book.addPhoto(cow(anna), photo);
      await anna.book.addPhoto('farm', photo);
      await anna.book.addCamp('River');
      await expectLater(anna.sharing.contact(), throwsA(ServiceProblem.noSignal));
      anna.service.noSignal = false;
      await anna.sharing.contact();
      expect(kindsOnline().skip(before), ['camp-added', photoAdded]);
      expect(anna.sharing.state.waiting, 1);
      // This save makes contact by itself.
      await anna.book.addCamp('Dam');
      await anna.sharing.contact();
      expect(kindsOnline().skip(before), ['camp-added', photoAdded, 'camp-added', photoAdded]);
      await ben.sharing.contact();
      expectSame(before + 4);
      expect(ben.farm.photosOf(cow(ben)).single.bytes, anna.farm.photosOf(cow(anna)).single.bytes);
      expect(ben.farm.farmPhoto!.bytes, withoutPlace(photo));
    });

    test('that never get through leave everything else working', () async {
      await together();
      final before = kindsOnline().length;
      await anna.book.addPhoto(cow(anna), photo);
      anna.service.tooHeavy = 5000;
      for (final camp in ['River', 'Dam']) {
        await anna.book.addCamp(camp);
        await ben.book.addCamp('$camp 2');
        await ben.sharing.contact();
        await expectLater(anna.sharing.contact(), throwsA(ServiceProblem.noSignal));
        expect(anna.farm.camps.map(anna.farm.campName), contains('$camp 2'));
      }
      expect(kindsOnline().skip(before), isNot(contains(photoAdded)));
      expect(kindsOnline().skip(before), hasLength(4));
      expect(anna.sharing.state.waiting, 1);
      anna.service.tooHeavy = null;
      await anna.sharing.contact();
      await ben.sharing.contact();
      expectSame(before + 5);
    });

    test('a photo that was removed before it was sent stays removed on both phones', () async {
      await together();
      anna.service.noSignal = true;
      final taken = await anna.book.addPhoto(cow(anna), photo);
      await anna.book.takeBackLater(taken, reason: 'Photo removed');
      await anna.book.addPhoto('farm', photo);
      await anna.book.removePhotos('farm');
      await expectLater(anna.sharing.contact(), throwsA(ServiceProblem.noSignal));
      anna.service.noSignal = false;
      for (var i = 0; i < 4; i++) {
        await anna.sharing.contact();
        await ben.sharing.contact();
        for (final person in [anna, ben]) {
          if (i == 3 || person == anna) expect(person.farm.photosOf(cow(person)), isEmpty);
          if (i == 3 || person == anna) expect(person.farm.farmPhoto, isNull);
        }
      }
      expect(anna.sharing.state.waiting, 0);
    });

    timed('send themselves one after another, and the code does not wait for them', (tester) async {
      for (var i = 0; i < 3; i++) {
        await anna.book.addPhoto(cow(anna), photo);
      }
      expect(await anna.sharing.invite(Profile.worker), hasLength(8));
      expect(kindsOnline(), isNot(contains(photoAdded)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(kindsOnline().where((kind) => kind == photoAdded), hasLength(3));
      expect(anna.sharing.state.waiting, 0);
    });

    test('a service that only gives full parcels still works after hours without signal', () async {
      await together();
      final before = kindsOnline().length;
      for (final person in [anna, ben]) {
        person.service.onlyFullParcels = true;
      }
      for (var tries = 1; tries <= 4; tries++) {
        ben.service.noSignal = true;
        for (var i = 0; i < tries; i++) {
          await expectLater(ben.sharing.contact(), throwsA(ServiceProblem.noSignal));
        }
        ben.service.noSignal = false;
        await anna.book.addCamp('Camp $tries');
        await anna.sharing.contact();
        for (var i = 0; i < 3 && ben.farm.records.length < before + tries; i++) {
          await ben.sharing.contact().catchError((_) {});
        }
        expect(ben.farm.records, hasLength(before + tries));
      }
    });

    test('with weak signal the farm comes in smaller parcels, and what came is kept', () async {
      for (var i = 0; i < 12; i++) {
        await anna.book.addPhoto(cow(anna), photo);
      }
      final code = await anna.sharing.invite(Profile.worker);
      while (anna.sharing.state.waiting > 0) {
        await anna.sharing.contact();
      }
      await ben.service.joinFarm(code, person: 'ben');
      await ben.open();
      // Not even two photos get through at once.
      ben.service.tooHeavy = 30000;
      await ben.sharing.fetchFarm();
      expect(ben.farm.records, hasLength(anna.farm.records.length));
      expect(ben.farm.photosOf(cow(ben)), hasLength(12));

      // Someone who has the farm gets on from try to try, without waiting in between.
      for (var i = 0; i < 6; i++) {
        await anna.book.addPhoto('farm', photo);
        await anna.sharing.contact();
      }
      for (var i = 0; i < 6 && ben.farm.records.length < anna.farm.records.length; i++) {
        await ben.sharing.contact().catchError((_) {});
      }
      expect(ben.farm.records, hasLength(anna.farm.records.length));
    });
  });

  group('contact', () {
    /// How often Anna's phone fetched in this time. Every contact ends with a fetch that brings nothing.
    Future<int> contacts(WidgetTester tester, Duration time) async {
      anna.service.calls.clear();
      await tester.pump();
      for (var passed = Duration.zero; passed < time; passed += const Duration(seconds: 1)) {
        await tester.pump(const Duration(seconds: 1));
      }
      return anna.service.calls.where((call) => call == 'fetch').length;
    }

    timed('is made when the farm opens, every 15 seconds and after each save', (tester) async {
      await together();
      await anna.reopen();
      anna.service.calls.clear();
      expect(anna.sharing.state.lastContact, isNull);
      await tester.pump();
      expect(anna.service.calls, ['fetch']);
      expect(anna.sharing.state.lastContact, isNotNull);
      expect(await contacts(tester, const Duration(seconds: 46)), 3);

      await anna.book.addCamp('River');
      await tester.pump();
      expect(anna.service.calls, contains('send'));
      expect(anna.sharing.state.waiting, 0);
    });

    timed('waits longer without signal, up to a minute, and a save does not hurry it', (tester) async {
      await together();
      anna.service.noSignal = true;
      await anna.sharing.contact().catchError((_) {});
      final tries = <int>[];
      for (var second = 1; second <= 170; second++) {
        anna.service.calls.clear();
        if (second == 20) await anna.book.addCamp('River');
        await tester.pump(const Duration(seconds: 1));
        if (anna.service.calls.isNotEmpty) tries.add(second);
      }
      expect(tries, [15, 45, 105, 165]);
      expect(anna.sharing.state.problem, ServiceProblem.noSignal);
      expect(anna.sharing.state.waiting, 1);

      anna.service.noSignal = false;
      await tester.pump(const Duration(minutes: 1));
      expect((anna.sharing.state.waiting, anna.sharing.state.problem), (0, null));
    });

    timed('stops off the screen and when the farm closes', (tester) async {
      await together();
      anna.sharing.pause();
      await anna.book.addCamp('River');
      expect(await contacts(tester, const Duration(minutes: 2)), 0);
      anna.sharing.resume();
      await tester.pump();
      expect(anna.sharing.state.waiting, 0);
      anna.book.close();
      expect(await contacts(tester, const Duration(minutes: 2)), 0);
    });

    timed('that is busy when the farm closes saves nothing any more', (tester) async {
      await together();
      await ben.book.addCamp('River');
      await ben.sharing.contact();
      final before = anna.store.received.length;
      anna.service.slow = const Duration(seconds: 5);
      final contact = anna.sharing.contact();
      anna.close();
      await tester.pump(const Duration(seconds: 6));
      await contact;
      expect(anna.store.received, hasLength(before));
    });

    timed('takes what was saved during a slow one with it soon after', (tester) async {
      await together();
      await tester.pump();
      anna.service.slow = const Duration(seconds: 5);
      await anna.book.addCamp('River');
      await tester.pump(const Duration(seconds: 1));
      await anna.book.addCamp('Dam');
      expect(anna.service.calls.where((call) => call == 'send'), hasLength(greaterThan(0)));
      for (var second = 0; second < 40; second++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(anna.sharing.state.waiting, 0);
      expect(online.recordsOf('farm').last, contains('Dam'));
    });
  });

  test('drawing a page again never gives a second sharing', () {
    expect(FarmSharing(anna.book, anna.service), same(FarmSharing(anna.book, anna.service)));
  });

  group('someone who was removed', () {
    timed('gets nothing more, sends nothing more and keeps their own work', (tester) async {
      await together(Profile.worker);
      ben.service.noSignal = true;
      await ben.book.renameMe('Benjamin');
      await anna.service.changePerson('farm', 'ben', null);
      await anna.book.addGroup('3');
      await anna.sharing.contact();
      final states = <SharingState>[];
      ben.sharing.changes.listen(states.add);
      ben.service.noSignal = false;
      await expectLater(ben.sharing.contact(), throwsA(ServiceProblem.notOnFarm));
      await tester.pump();
      expect((states.last.removed, states.last.waiting), (true, 1));
      expect(ben.farm.groups, hasLength(2));
      expect(online.recordsOf('farm').join(), isNot(contains('Benjamin')));

      ben.service.calls.clear();
      await ben.book.renameMe('Ben');
      await tester.pump(const Duration(minutes: 10));
      expect(ben.service.calls, isEmpty);
    });

    test('is not someone whose sign-in ran out, or who never got the farm', () async {
      await together();
      anna.service.problems['fetch'] = ServiceProblem.notSignedIn;
      await expectLater(anna.sharing.contact(), throwsA(ServiceProblem.notSignedIn));
      expect(anna.sharing.state.removed, isFalse);

      final carl = Person('carl', online);
      await carl.open();
      await expectLater(carl.sharing.fetchFarm(), throwsA(ServiceProblem.notOnFarm));
      expect(carl.sharing.state.removed, isFalse);
      carl.book.close();
    });
  });

  test('when the service refuses our records, those of others still arrive', () async {
    await together();
    await ben.book.addGroup('3');
    await ben.sharing.contact();
    await anna.book.addCamp('River');
    anna.service.problems['send'] = ServiceProblem.refused;
    await expectLater(anna.sharing.contact(), throwsA(ServiceProblem.refused));
    expect(anna.farm.groups, hasLength(3));
    expect((anna.sharing.state.waiting, anna.sharing.state.problem), (1, ServiceProblem.refused));
  });

  test('a record of another farm, or a number that is missing, is never saved', () async {
    await together();
    final good = anna.store.received.last, line = good.record.toLine();
    for (final wrong in [
      Received(good.number + 2, good.record),
      Received(good.number + 1, Record.fromLine({...line, 'id': 'x', 'farm': 'other'})),
    ]) {
      final sharing = FarmSharing(await openBook(anna.store), _Answers([wrong]));
      await expectLater(sharing.contact(), throwsStateError);
      expect(anna.store.received.last, good);
      sharing.book.close();
    }
  });

  test('more than 1,000 records travel in parcels, and the screen never waits long for them', () async {
    for (var i = 0; i < 1200; i++) {
      await anna.book.save(Act.recordWork, (farm) => Entry('note', data: {'number': i}));
    }
    // Something that wants to be drawn as often as it can. A long gap is a screen that stands still.
    final watch = Stopwatch()..start();
    var last = Duration.zero, longest = Duration.zero;
    final screen = Timer.periodic(const Duration(milliseconds: 1), (_) {
      longest = longest > watch.elapsed - last ? longest : watch.elapsed - last;
      last = watch.elapsed;
    });
    anna.service.slow = ben.service.slow = const Duration(milliseconds: 1);
    await together();
    screen.cancel();
    expect(anna.service.calls.where((call) => call == 'send').length, greaterThanOrEqualTo(3));
    expectSame(1200 + 6 + 1);
    expect(longest, lessThan(const Duration(milliseconds: 250)));
  });

  test('a parcel stays small enough when the records are big', () async {
    for (var i = 0; i < 5; i++) {
      await anna.book.save(Act.recordWork, (farm) => Entry('note', data: {'text': 'x' * 400000}));
    }
    await anna.sharing.invite(Profile.worker);
    expect(anna.service.calls.where((call) => call == 'send'), hasLength(3));
  });

  group('the real service', () {
    late HttpServer server;
    late SupabaseClient client;
    late SupabaseService service;
    late (int, String) answer;
    late String asked, query;
    setUp(() async {
      // Flutter's tests block the internet. This server is in the test itself.
      HttpOverrides.global = null;
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((request) async {
        query = request.uri.query;
        asked = '${request.uri.path.split('/').last} ${await utf8.decodeStream(request)}';
        request.response.statusCode = answer.$1;
        request.response.headers.contentType = ContentType.json;
        request.response.write(answer.$2);
        await request.response.close();
      });
      client = SupabaseClient('http://127.0.0.1:${server.port}', 'key');
      service = SupabaseService(client, patience: const Duration(milliseconds: 300));
    });
    tearDown(() async {
      await client.dispose();
      await server.close(force: true);
    });

    test('asks each function by its name and reads its answer', () async {
      answer = (204, '');
      await service.shareFarm(farm: 'f', name: 'Sample farm', sample: true, person: 'p');
      expect(asked, 'share_farm {"p_farm":"f","p_name":"Sample farm","p_sample":true,"p_person":"p"}');
      await service.changePerson('f', 'p', null);
      expect(asked, 'change_person {"p_farm":"f","p_person":"p","p_profile":null}');
      await service.cancelInvite('f', '12345678');
      expect(asked, 'cancel_invite {"p_farm":"f","p_code":"12345678"}');

      answer = (200, '"00001234"');
      expect(await service.invite('f', Profile.worker), '00001234');
      expect(asked, 'invite {"p_farm":"f","p_profile":"worker"}');

      answer = (200, '[{"farm":"f","name":"Sample farm","sample":true,"person":"p","profile":"foreman"}]');
      expect((await service.joinFarm('1234 5678', person: 'q')).person, 'p');
      expect(asked, 'join_farm {"p_code":"1234 5678","p_person":"q"}');
      expect((await service.myFarms()).single.profile, Profile.foreman);

      answer = (200, '[{"person":"p","profile":"vet","removed":true}]');
      final member = (await service.people('f')).single;
      expect((member.profile, member.removed), (Profile.worker, true));

      final record = anna.store.own.last;
      answer = (200, '7');
      await service.send('f', [record]);
      expect(
        asked,
        'send_records ${jsonEncode({
          'p_farm': 'f',
          'p_records': [record.toLine()],
        })}',
      );
      answer = (
        200,
        jsonEncode([
          {'nr': 7, 'body': record.toLine()},
        ]),
      );
      final received = (await service.fetch('f', after: 6)).single;
      expect(asked, 'fetch_records {"p_farm":"f","p_after":6}');
      expect(received.number, 7);
      expect(received.record.toLine(), record.toLine());
      expect(query, '');
      await service.fetch('f', after: 6, most: 25);
      expect(query, 'order=nr.asc.nullslast&limit=25');
      expect(asked, 'fetch_records {"p_farm":"f","p_after":6}');
    });

    test('knows what each error means', () async {
      String error(String code, String message) => jsonEncode({'code': code, 'message': message});
      for (final (status, text, problem) in [
        (403, error('42501', 'not on this farm'), ServiceProblem.notOnFarm),
        (403, error('42501', 'not for this profile'), ServiceProblem.refused),
        (403, error('42501', 'not your record'), ServiceProblem.refused),
        (401, error('42501', 'permission denied for function my_farms'), ServiceProblem.notSignedIn),
        (403, error('42501', 'sign in first'), ServiceProblem.notSignedIn),
        (401, error('PGRST301', 'JWT expired'), ServiceProblem.notSignedIn),
        (400, error('22023', 'too many wrong codes'), ServiceProblem.tooManyCodes),
        (400, error('22023', 'a farm needs a farmer'), ServiceProblem.lastFarmer),
        (400, error('22023', 'this person was removed'), ServiceProblem.refused),
        (409, error('23505', 'duplicate key value'), ServiceProblem.refused),
        (503, error('PGRST002', 'Could not query the database'), ServiceProblem.noSignal),
        (540, '<html>This project is paused</html>', ServiceProblem.noSignal),
        (200, '<html>Welcome to the guest Wi-Fi</html>', ServiceProblem.noSignal),
      ]) {
        answer = (status, text);
        await expectLater(service.myFarms(), throwsA(problem), reason: text);
      }
      answer = (200, '[]');
      await expectLater(service.joinFarm('1', person: 'p'), throwsA(ServiceProblem.wrongCode));
    });

    test('counts no answer as no signal', () async {
      final silent = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final waiting = SupabaseClient('http://127.0.0.1:${silent.port}', 'key');
      await expectLater(
        SupabaseService(waiting, patience: const Duration(milliseconds: 50)).myFarms(),
        throwsA(ServiceProblem.noSignal),
      );
      await silent.close();
      await expectLater(SupabaseService(waiting).myFarms(), throwsA(ServiceProblem.noSignal));
      await waiting.dispose();
    });
  });

  // Runs only on a machine with a local Supabase that has supabase/migrations in it:
  // LOCAL_SUPABASE_KEY=<its publishable key> flutter test test/sharing
  final key = Platform.environment['LOCAL_SUPABASE_KEY'];
  test('two people share a farm through a local Supabase', skip: key == null, () async {
    HttpOverrides.global = null;
    final random = Random.secure();
    String newId() {
      final hex = [for (var i = 0; i < 32; i++) random.nextInt(16).toRadixString(16)].join();
      return hex.replaceFirstMapped(
        RegExp('^(.{8})(.{4})(.{4})(.{4})'),
        (m) => '${m[1]}-${m[2]}-${m[3]}-${m[4]}-',
      );
    }

    Future<SupabaseClient> signedUp(String name) async {
      final client = SupabaseClient(
        'http://127.0.0.1:54321',
        key!,
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
      );
      await client.auth.signUp(email: '$name-${newId()}@example.com', password: newId());
      return client;
    }

    final clients = [await signedUp('anna'), await signedUp('ben')];
    final [one, two] = [for (final client in clients) SupabaseService(client)];
    final farm = newId();
    Future<FarmBook> bookOf(String person) => FarmBook.open(
      MemoryStore(),
      me: Me(farm: farm, person: person, device: newId()),
      clock: DateTime.now,
      newId: newId,
    );

    final annas = await bookOf(newId());
    await annas.startFarm(name: 'Sample farm', personName: 'Anna', sample: true);
    await annas.saveTogether((draft) async {
      for (var i = 0; i < 1100; i++) {
        await draft.save(Act.recordWork, (farm) => Entry('note', data: {'number': i, 'kilos': 348.5}));
      }
    });
    final code = await FarmSharing(annas, one).invite(Profile.worker);
    await expectLater(two.fetch(farm, after: 0), throwsA(ServiceProblem.notOnFarm));
    await expectLater(two.joinFarm('1', person: newId()), throwsA(ServiceProblem.wrongCode));
    final joined = await two.joinFarm(code, person: newId());
    expect((joined.farm, joined.name, joined.profile), (farm, 'Sample farm', Profile.worker));
    final bens = await bookOf(joined.person);
    await FarmSharing(bens, two).fetchFarm();
    await bens.joinFarm(personName: 'Ben', profile: joined.profile);
    await FarmSharing(bens, two).contact();
    await annas.addCamp('Hill');
    await FarmSharing(annas, one).contact();
    await FarmSharing(bens, two).contact();
    expect(bens.farm.records, hasLength(1103));
    expect(
      [for (final record in bens.farm.records) record.toLine()],
      [for (final record in annas.farm.records) record.toLine()],
    );
    await one.send(farm, [annas.farm.records.first]);

    await expectLater(two.invite(farm, Profile.worker), throwsA(ServiceProblem.refused));
    await expectLater(one.changePerson(farm, annas.me.person, null), throwsA(ServiceProblem.lastFarmer));
    expect(await one.people(farm), hasLength(2));
    await one.changePerson(farm, joined.person, null);
    await expectLater(FarmSharing(bens, two).contact(), throwsA(ServiceProblem.notOnFarm));
    expect(FarmSharing(bens, two).state.removed, isTrue);
    await clients.last.auth.signOut();
    await expectLater(two.myFarms(), throwsA(ServiceProblem.notSignedIn));
    annas.close();
    bens.close();
    for (final client in clients) {
      await client.dispose();
    }
  });
}

/// Gives these records to whoever fetches.
class _Answers extends NoService {
  const _Answers(this.received);

  final List<Received> received;

  @override
  Future<List<Received>> fetch(String farm, {required int after, int most = FarmService.parcel}) async =>
      received;
}
