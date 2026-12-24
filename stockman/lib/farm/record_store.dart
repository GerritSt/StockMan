import 'record.dart';

/// Where the records of one farm are kept. On a phone that is `storage/farm_files.dart`.
abstract interface class RecordStore {
  Future<SavedRecords> read();

  /// Returns when the records are safely kept: all of them, or none after an error.
  Future<void> add(List<Record> records);

  /// Keeps what came from the online service.
  Future<void> addReceived(List<Received> received);
}

/// A record with the number that the online service gave it. These numbers decide the order.
class Received {
  const Received(this.number, this.record);

  final int number;
  final Record record;
}

class SavedRecords {
  const SavedRecords({this.own = const [], this.received = const []});

  /// What this phone recorded, whether or not the service has it.
  final List<Record> own;
  final List<Received> received;

  /// The numbers of the service come first, then what this phone still has to send. A farm takes in each
  /// record once, so our own that the service already has don't count twice.
  Iterable<Record> get inOrder => [for (final one in received) one.record, ...own];
}
