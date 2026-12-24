import '../../farm/farm_book.dart';
import '../../farm/people.dart';
import '../../farm/sample_farm.dart';
import '../../storage/farm_files.dart';
import '../farm_scope.dart';

/// Opens this person's sample farm, and makes it the first time.
Future<void> openSampleFarm(AppScope app, {required String personName}) async {
  final farm = await farmOnPhone(app.phone, sample: true);
  if (farm != null) return goToFarm(app, farm);
  await startFarm(app, name: 'Sample Farm', personName: personName, sample: true);
}

/// The farm that this person opened last on this phone, either a [sample] farm or one of their own.
Future<FarmOnPhone?> farmOnPhone(Phone phone, {required bool sample}) async {
  final farms = await phone.files.of(phone.account.user!.id);
  for (final farm in farms.reversed) {
    final book = await _read(phone, farm);
    book.close();
    if (book.farm.isSample == sample) return farm;
  }
  return null;
}

/// Opens a farm, and remembers it as the one to open next time.
Future<void> goToFarm(AppScope app, FarmOnPhone farm) async {
  await app.phone.files.remember(app.phone.account.user!.id, farm);
  await app.openFarm(farm);
}

/// Makes a farm with this person as its farmer. It comes on the list of farms only when all of it is saved.
Future<void> startFarm(
  AppScope app, {
  required String name,
  required String personName,
  bool sample = false,
}) async {
  final phone = app.phone;
  final farm = FarmOnPhone(farm: phone.newId(), person: phone.newId(), device: phone.newId());
  final book = await _read(phone, farm);
  await book.startFarm(name: name, personName: personName, sample: sample);
  if (sample) await book.addSampleHerd();
  book.close();
  await goToFarm(app, farm);
}

Future<FarmBook> _read(Phone phone, FarmOnPhone farm) async =>
    FarmBook.open(await phone.files.open(farm), me: farm.me, clock: phone.clock, newId: phone.newId);
