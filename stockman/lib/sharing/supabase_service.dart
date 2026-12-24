import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../farm/people.dart';
import '../farm/record.dart';
import '../farm/record_store.dart';
import 'farm_service.dart';

/// The real online service. Its nine functions, answers and errors are listed in `supabase/README.md`.
class SupabaseService implements FarmService {
  const SupabaseService(this._client, {this.patience = const Duration(seconds: 30)});

  final SupabaseClient _client;

  /// How long to wait for an answer before it counts as no signal.
  final Duration patience;

  @override
  Future<void> shareFarm({
    required String farm,
    required String name,
    required bool sample,
    required String person,
  }) =>
      _call('share_farm', {'p_farm': farm, 'p_name': name, 'p_sample': sample, 'p_person': person}, _nothing);

  @override
  Future<String> invite(String farm, Profile profile) =>
      _call('invite', {'p_farm': farm, 'p_profile': profile.name}, (answer) => answer as String);

  @override
  Future<void> cancelInvite(String farm, String code) =>
      _call('cancel_invite', {'p_farm': farm, 'p_code': code}, _nothing);

  @override
  Future<Membership> joinFarm(String code, {required String person}) async {
    final farms = await _call('join_farm', {'p_code': code, 'p_person': person}, _memberships);
    // The service gives no row for a wrong code, so that it can count the tries.
    if (farms.isEmpty) throw ServiceProblem.wrongCode;
    return farms.single;
  }

  @override
  Future<List<Membership>> myFarms() => _call('my_farms', const {}, _memberships);

  @override
  Future<List<Member>> people(String farm) => _call(
    'farm_people',
    {'p_farm': farm},
    (answer) => [
      for (final row in _rows(answer))
        Member(
          person: row['person'] as String,
          profile: _profile(row['profile']),
          removed: row['removed'] as bool,
        ),
    ],
  );

  @override
  Future<void> changePerson(String farm, String person, Profile? profile) =>
      _call('change_person', {'p_farm': farm, 'p_person': person, 'p_profile': profile?.name}, _nothing);

  @override
  Future<void> send(String farm, List<Record> records) => _call('send_records', {
    'p_farm': farm,
    'p_records': [for (final record in records) record.toLine()],
  }, (answer) => answer as int);

  @override
  Future<List<Received>> fetch(String farm, {required int after}) => _call(
    'fetch_records',
    {'p_farm': farm, 'p_after': after},
    (answer) => [
      for (final row in _rows(answer)) Received(row['nr'] as int, Record.fromLine(row['body'] as Data)),
    ],
  );

  /// Calls one function and turns everything that can go wrong into a [ServiceProblem].
  Future<T> _call<T>(String function, Data facts, T Function(Object? answer) read) async {
    try {
      return read(await _client.rpc<Object?>(function, params: facts).timeout(patience));
    } on PostgrestException catch (error) {
      throw _problem(error);
    } on AuthRetryableFetchException {
      throw ServiceProblem.noSignal;
    } on AuthException {
      throw ServiceProblem.notSignedIn;
    } catch (_) {
      // No connection, no answer in time, or an answer that is not from our service.
      throw ServiceProblem.noSignal;
    }
  }

  static ServiceProblem _problem(PostgrestException error) => switch ((error.code ?? '', error.message)) {
    (_, 'not on this farm') => ServiceProblem.notOnFarm,
    (_, 'too many wrong codes') => ServiceProblem.tooManyCodes,
    (_, 'a farm needs a farmer') => ServiceProblem.lastFarmer,
    (_, 'not for this profile' || 'not your record') => ServiceProblem.refused,
    // Any other "may not" means that the service doesn't know who is calling.
    (final code, _) when code == '42501' || code.startsWith('PGRST3') => ServiceProblem.notSignedIn,
    // The database looked at it and said no: a wrong value or a broken rule.
    (final code, _) when code.length == 5 && (code.startsWith('22') || code.startsWith('23')) =>
      ServiceProblem.refused,
    // Down, paused or too busy.
    _ => ServiceProblem.noSignal,
  };

  static void _nothing(Object? answer) {}

  static List<Data> _rows(Object? answer) => (answer as List).cast();

  static List<Membership> _memberships(Object? answer) => [
    for (final row in _rows(answer))
      Membership(
        farm: row['farm'] as String,
        name: row['name'] as String,
        sample: row['sample'] as bool,
        person: row['person'] as String,
        profile: _profile(row['profile']),
      ),
  ];

  /// A profile this app doesn't know yet gets the least.
  static Profile _profile(Object? name) => Profile.values.asNameMap()[name] ?? Profile.worker;
}
