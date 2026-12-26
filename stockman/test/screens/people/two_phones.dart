import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockman/farm/farm_book.dart';
import 'package:stockman/farm/people.dart';

import '../../account/stand_in_account.dart';
import '../../sharing/stand_in_service.dart';
import '../../day_steps.dart';
import '../../stand_ins.dart';
import '../start/open_app.dart';

/// Someone with a phone of their own. The test shows one phone at a time, and [pickUp] changes to another.
/// All phones of a test reach the same online service.
class Someone {
  Someone._(this.name, this.account, this.online, this.service);

  final String name;
  final StandInAccount account;
  final Online online;
  final StandInService service;
  var files = MemoryFiles();

  /// The texts that went to the phone, to send with WhatsApp or email.
  final sent = <String>[];

  static Future<Someone> withPhone(String name, Online online) async {
    final account = StandInAccount();
    await account.register(name: name, email: '${name.toLowerCase()}@example.com', password: 'sample-pass');
    return Someone._(name, account, online, online.as(name));
  }

  /// Opens the app on this phone, as if it was closed before.
  Future<void> pickUp(WidgetTester tester, {Clock? clock}) => openStockMan(
    tester,
    files: files,
    account: account,
    service: service,
    clock: clock,
    sendText: (text) async {
      sent.add(text);
      return true;
    },
  );
}

/// Goes back to the page with the buttons at the bottom.
Future<void> backToFarm(WidgetTester tester) async {
  while (find.byType(BackButton).evaluate().isNotEmpty) {
    await tester.pageBack();
    await tester.pumpAndSettle();
  }
}

Future<void> openPeoplePage(WidgetTester tester) async {
  await backToFarm(tester);
  await tester.tap(find.byTooltip('Settings'));
  await tester.pumpAndSettle();
  await openFarmPart(tester, 'People on the farm');
}

/// From the settings to a line of the farm, such as its people. A worker reads another line on the photo.
Future<void> openFarmPart(WidgetTester tester, String line) async {
  await tapOn(tester, find.textContaining('eople and medicine'));
  await tap(tester, line);
}

/// Makes a code on the phone that is shown now, and gives it back as it stands on the screen.
Future<String> makeCode(WidgetTester tester, String profile) async {
  await openPeoplePage(tester);
  await tap(tester, 'Invite someone');
  await tap(tester, profile);
  await tap(tester, 'Make a code');
  final code = shownCode(tester);
  await tap(tester, 'Close');
  return code;
}

final _eightDigits = find.textContaining(RegExp(r'^\d{4} \d{4}$'));

String shownCode(WidgetTester tester) => tester.widget<Text>(_eightDigits.last).data!;

/// From the first minutes to the page where the code is typed, and into the farm.
Future<void> join(WidgetTester tester, String code) async {
  // On a small phone it stands below the edge of the screen.
  await tester.scrollUntilVisible(find.text('Join a farm'), 100, scrollable: find.byType(Scrollable).first);
  await tap(tester, 'Join a farm');
  await type(tester, 'Code', code);
  await tap(tester, 'Join the farm');
}

/// Anna is the farmer of a sample farm, and [name] joined it with this profile. Ends on Anna's phone, with
/// both phones up to date.
Future<(Someone anna, Someone other)> farmOfTwo(
  WidgetTester tester, {
  String name = 'Ben',
  Profile profile = Profile.worker,
}) async {
  final online = Online();
  final anna = await Someone.withPhone('Anna', online), other = await Someone.withPhone(name, online);
  await anna.pickUp(tester);
  await tap(tester, 'Try a sample farm');
  final code = await makeCode(tester, '${profile.name[0].toUpperCase()}${profile.name.substring(1)}');
  await other.pickUp(tester);
  await join(tester, code);
  await tap(tester, 'Open the farm');
  await anna.pickUp(tester);
  return (anna, other);
}
