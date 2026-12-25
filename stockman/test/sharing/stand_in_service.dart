import 'dart:convert';

import 'package:stockman/farm/people.dart';
import 'package:stockman/farm/record.dart';
import 'package:stockman/farm/record_store.dart';
import 'package:stockman/sharing/farm_service.dart';

/// The online service in memory, with the rules of `supabase/`. Every phone of a test uses the same one.
class Online {
  final _farms = <String, _OnlineFarm>{};
  final _codes = <String, _Code>{};
  int _lastCode = 0;

  /// The service as someone with this account reaches it from their phone.
  StandInService as(String account) => StandInService._(this, account);

  /// The records of a farm as they went over the line, or none when it is not online.
  List<String> recordsOf(String farm) => _farms[farm]?.records ?? const [];
}

/// One phone's way to the [Online] service. Set the fields to make it a bad one.
class StandInService implements FarmService {
  StandInService._(this._online, this._account);

  final Online _online;
  final String _account;

  /// Nothing arrives.
  bool noSignal = false;

  /// What was asked is done, but the phone never hears it.
  bool losesReplies = false;

  /// With weak signal, something with more characters than this never gets through, either way.
  int? tooHeavy;

  /// The service doesn't know how to give fewer records than a full parcel.
  bool onlyFullParcels = false;

  /// How long an answer takes.
  Duration slow = Duration.zero;

  /// Fails this function, such as `send`, with this problem.
  final problems = <String, ServiceProblem>{};

  /// The functions that were called, also those that failed.
  final calls = <String>[];

  Future<T> _call<T>(String function, T Function() work) async {
    calls.add(function);
    if (slow > Duration.zero) await Future<void>.delayed(slow);
    if (noSignal) throw ServiceProblem.noSignal;
    if (problems[function] case final problem?) throw problem;
    final answer = work();
    final weight = answer is List<Received>
        ? answer.fold(0, (sum, one) => sum + jsonEncode(one.record.toLine()).length)
        : 0;
    if (losesReplies || weight > (tooHeavy ?? weight)) throw ServiceProblem.noSignal;
    return answer;
  }

  _OnlineFarm _farm(String id) {
    final farm = _online._farms[id];
    if (farm == null || !farm.has(_account)) throw ServiceProblem.notOnFarm;
    return farm;
  }

  _OnlineFarm _managed(String id) {
    final farm = _farm(id);
    if (farm.members[_account]!.profile == Profile.worker) throw ServiceProblem.refused;
    return farm;
  }

  @override
  Future<void> shareFarm({
    required String farm,
    required String name,
    required bool sample,
    required String person,
  }) => _call('shareFarm', () {
    if (_online._farms.containsKey(farm)) {
      _farm(farm);
    } else {
      _online._farms[farm] = _OnlineFarm(farm, name, sample)
        ..members[_account] = Member(person: person, profile: Profile.farmer);
    }
  });

  @override
  Future<String> invite(String farm, Profile profile) => _call('invite', () {
    _managed(farm);
    final code = '${10000000 + ++_online._lastCode}';
    _online._codes[code] = _Code(farm, profile);
    return code;
  });

  @override
  Future<void> cancelInvite(String farm, String code) => _call('cancelInvite', () {
    _managed(farm);
    if (_online._codes[code]?.farm == farm) _online._codes.remove(code);
  });

  @override
  Future<Membership> joinFarm(String code, {required String person}) => _call('joinFarm', () {
    final found = _online._codes[code.replaceAll(' ', '')], farm = _online._farms[found?.farm];
    if (farm == null) throw ServiceProblem.wrongCode;
    if (!farm.has(_account)) {
      if (found!.used) throw ServiceProblem.wrongCode;
      found.used = true;
      farm.members[_account] = Member(
        person: farm.members[_account]?.person ?? person,
        profile: found.profile,
      );
    }
    return farm.asSeenBy(_account);
  });

  @override
  Future<List<Membership>> myFarms() => _call(
    'myFarms',
    () => [
      for (final farm in _online._farms.values)
        if (farm.has(_account)) farm.asSeenBy(_account),
    ],
  );

  @override
  Future<List<Member>> people(String farm) => _call('people', () => [..._farm(farm).members.values]);

  @override
  Future<void> changePerson(String farm, String person, Profile? profile) => _call('changePerson', () {
    final members = _managed(farm).members;
    final account = members.keys.firstWhere((account) => members[account]!.person == person);
    final otherFarmers = members.entries.where(
      (one) => one.key != account && one.value.profile == Profile.farmer && !one.value.removed,
    );
    if (profile != Profile.farmer && otherFarmers.isEmpty) throw ServiceProblem.lastFarmer;
    members[account] = Member(
      person: person,
      profile: profile ?? members[account]!.profile,
      removed: profile == null,
    );
  });

  @override
  Future<void> send(String farm, List<Record> records) => _call('send', () {
    final weight = records.fold(0, (sum, one) => sum + jsonEncode(one.toLine()).length);
    if (weight > (tooHeavy ?? weight)) throw ServiceProblem.noSignal;
    final online = _farm(farm), me = online.members[_account]!.person, before = {...online.places};
    if (records.length > FarmService.parcel) throw ServiceProblem.refused;
    final more = <String>[];
    for (final record in records) {
      if (record.farm != farm || record.person != me) throw ServiceProblem.refused;
      final text = jsonEncode(record.toLine()), place = before[record.id];
      if (place == null) {
        more.add(text);
        before[record.id] = online.records.length + more.length - 1;
      } else if (online.records[place] != text) {
        throw ServiceProblem.refused;
      }
    }
    online.places.addAll(before);
    online.records.addAll(more);
  });

  @override
  Future<List<Received>> fetch(String farm, {required int after, int most = FarmService.parcel}) => _call(
    'fetch',
    () => [
      if (onlyFullParcels && most < FarmService.parcel) throw ServiceProblem.noSignal,
      for (final (index, text) in _farm(farm).records.skip(after).take(most).indexed)
        Received(after + index + 1, Record.fromLine(jsonDecode(text) as Data)),
    ],
  );
}

class _OnlineFarm {
  _OnlineFarm(this.id, this.name, this.sample);

  final String id, name;
  final bool sample;

  /// By account.
  final members = <String, Member>{};
  final records = <String>[];

  /// Where each record stands, by its ID.
  final places = <String, int>{};

  bool has(String account) => members[account]?.removed == false;

  Membership asSeenBy(String account) => Membership(
    farm: id,
    name: name,
    sample: sample,
    person: members[account]!.person,
    profile: members[account]!.profile,
  );
}

class _Code {
  _Code(this.farm, this.profile);

  final String farm;
  final Profile profile;
  bool used = false;
}
