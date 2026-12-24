import '../farm/farm_book.dart';
import 'farm_service.dart';

/// Sends this phone's records of one farm and fetches those of the others.
///
/// A farm that was never shared stays on the phone. Then this does nothing.
class FarmSharing {
  FarmSharing(this.book, this.service);

  final FarmBook book;
  final FarmService service;

  /// Where sharing stands now. Give the header and the pages this, not the service.
  SharingState get state => const SharingState();

  Stream<SharingState> get changes => const Stream.empty();
}

class SharingState {
  const SharingState({this.shared = false, this.waiting = 0, this.lastContact, this.removed = false});

  /// Whether others were ever invited to this farm.
  final bool shared;

  /// How many records still have to be sent.
  final int waiting;

  /// When the service last answered. Null when it did not answer since the app opened.
  final DateTime? lastContact;

  /// This person was removed from the farm. It closes on this phone.
  final bool removed;
}
