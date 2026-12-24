import '../../farm/farm.dart';
import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../sharing/farm_service.dart';
import '../../sharing/farm_sharing.dart';
import '../../storage/farm_files.dart';
import '../farm_scope.dart';

/// Gets a farm that this account is on from the online service onto this phone, after joining it or on a
/// new phone.
///
/// The farm comes on the list of this phone only when all of it is here, so nobody opens half a farm.
/// When it stops halfway, just do it again.
Future<(FarmOnPhone, Farm)> bringFarm(Phone phone, Membership on, {required String myName}) async {
  final account = phone.account.user!.id;
  final farm =
      await _onPhone(phone, account, on.farm) ??
      FarmOnPhone(farm: on.farm, person: on.person, device: phone.newId());
  final book = await FarmBook.open(
    await phone.files.open(farm),
    me: farm.me,
    clock: phone.clock,
    newId: phone.newId,
  );
  try {
    await FarmSharing(book, phone.service).fetchFarm();
    // The service lets someone in, and then they say on the farm who they are.
    if (!book.farm.people.contains(on.person)) {
      await book.joinFarm(personName: myName, profile: on.profile);
    }
  } finally {
    book.close();
  }
  await phone.files.remember(account, farm);
  return (farm, book.farm);
}

/// Gets every farm of this account that is not on this phone yet. An own farm comes last, so that it opens
/// before a sample farm.
Future<void> bringMissingFarms(Phone phone) async {
  final user = phone.account.user!;
  final farms = await phone.service.myFarms();
  for (final on in [...farms.where((one) => one.sample), ...farms.where((one) => !one.sample)]) {
    if (await _onPhone(phone, user.id, on.farm) == null) await bringFarm(phone, on, myName: user.name);
  }
}

Future<FarmOnPhone?> _onPhone(Phone phone, String account, String farm) async =>
    (await phone.files.of(account)).where((one) => one.farm == farm).firstOrNull;
