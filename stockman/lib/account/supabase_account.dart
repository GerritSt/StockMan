import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import 'account.dart';
import 'google_sign_in.dart';

/// Signs people in with Supabase, and remembers on the phone who it was.
///
/// Supabase is asked only to register and to sign in. After that the small file on the phone decides who
/// is signed in, until they sign out themselves. So nobody is shut out of their farm because there is no
/// signal, or because the online sign-in ran out.
class SupabaseAccount implements Account {
  SupabaseAccount._(this._service, this._google, this._file, this._user, this._patience) {
    _google?.lateAnswers.listen((answer) {
      // Nobody waits for it any more, so a problem is not said. The person sees the first page.
      if (_user == null) _enterWithGoogle(answer).ignore();
    });
  }

  /// [service] and [google] are null in an app without the address of the service.
  static Future<SupabaseAccount> open({
    required GoTrueClient? service,
    GoogleSignIn? google,
    required File file,
    Duration patience = const Duration(seconds: 20),
  }) async => SupabaseAccount._(service, google, file, await _read(file), patience);

  final GoTrueClient? _service;
  final GoogleSignIn? _google;
  final File _file;

  /// How long to wait for an answer. With a very weak signal it may never come.
  final Duration _patience;

  @override
  User? get user => _user;
  User? _user;

  @override
  Stream<User?> get changes => _changes.stream;
  final _changes = StreamController<User?>.broadcast();

  @override
  Future<void> register({required String name, required String email, required String password}) => _enter(
    (service) => service.signUp(email: email.trim(), password: password, data: {'name': name.trim()}),
  );

  @override
  Future<void> signIn({required String email, required String password}) =>
      _enter((service) => service.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<bool> get offersGoogle async => await _google?.isOn ?? false;

  @override
  Future<void> signInWithGoogle() async {
    final google = _google;
    if (google == null) throw AccountProblem.googleNotReady;
    await _enterWithGoogle(await google.choose());
  }

  /// Changes the answer of Google's page for a sign-in. Only the phone that asked can do that.
  Future<void> _enterWithGoogle(Uri answer) =>
      _enter((service) async => AuthResponse(session: (await service.getSessionFromUrl(answer)).session));

  @override
  Future<void> signOut() async {
    if (await _file.exists()) await _file.delete();
    _tell(null);
    // The service hears it when there is signal. Nobody has to wait for that.
    _service?.signOut().ignore();
  }

  Future<void> _enter(Future<AuthResponse> Function(GoTrueClient service) ask) async {
    final service = _service;
    if (service == null) throw AccountProblem.notReady;
    final AuthResponse answer;
    try {
      answer = await ask(service).timeout(_patience);
    } on TimeoutException {
      throw AccountProblem.noSignal;
    } on AuthException catch (error) {
      throw _problemOf(error);
    }
    final person = answer.user;
    // Without a session the service first wants to see that the email is real. Our service must not ask
    // that, see supabase/README.md.
    if (person == null || answer.session == null) throw AccountProblem.notReady;

    final address = person.email ?? '', name = person.userMetadata?['name'];
    final user = User(
      id: person.id,
      // An account that was made in the dashboard has no name.
      name: name is String && name.isNotEmpty ? name : address.split('@').first,
      email: address,
    );
    await _write(user);
    _tell(user);
  }

  void _tell(User? user) {
    _user = user;
    _changes.add(user);
  }

  static AccountProblem _problemOf(AuthException error) {
    final status = int.tryParse(error.statusCode ?? '');
    // Supabase answers 540 for a paused project. Without any number nothing answered at all.
    if (error is AuthRetryableFetchException) {
      return status == null ? AccountProblem.noSignal : AccountProblem.serviceDown;
    }
    return switch (error.code) {
      'invalid_credentials' => AccountProblem.wrongPassword,
      // They pressed Cancel on the page of Google.
      'access_denied' => AccountProblem.nobodyChosen,
      'user_already_exists' || 'email_exists' => AccountProblem.emailInUse,
      'email_address_invalid' || 'validation_failed' => AccountProblem.emailRefused,
      'email_not_confirmed' || 'signup_disabled' || 'email_provider_disabled' => AccountProblem.notReady,
      _ when status == 429 => AccountProblem.tooManyTries,
      _ when status == 401 => AccountProblem.notReady,
      _ => AccountProblem.unknown,
    };
  }

  static Future<User?> _read(File file) async {
    try {
      final saved = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      return User(id: saved['id'] as String, name: saved['name'] as String, email: saved['email'] as String);
    } catch (_) {
      // Nobody signed in yet, or the file can't be read. Then signing in again helps, and the farms stay.
      return null;
    }
  }

  /// Writes beside the old file and then takes its place, so a phone that stops halfway leaves no half file.
  Future<void> _write(User user) async {
    final fresh = File('${_file.path}.new');
    await fresh.create(recursive: true);
    await fresh.writeAsString(
      jsonEncode({'id': user.id, 'name': user.name, 'email': user.email}),
      flush: true,
    );
    await fresh.rename(_file.path);
  }
}
