import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import 'account/account.dart';
import 'screens/app.dart';
import 'screens/farm_scope.dart';
import 'sharing/farm_service.dart';
import 'storage/farm_files.dart';

/// Starts StockMan without the online service, to look at it on one phone. Only the branch
/// `try/on-my-phone` has this. The app that testers get starts in `main.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = Directory('${(await getApplicationSupportDirectory()).path}/stockman');
  runApp(
    StockMan(
      phone: Phone(
        account: await PhoneOnlyAccount.open(File('${folder.path}/try-accounts.json')),
        files: FarmFiles(folder),
        service: const PhoneOnlyService(),
        clock: DateTime.now,
        newId: const Uuid().v4,
        saveFile: _saveFile,
        sendText: _sendText,
      ),
    ),
  );
}

/// No farm stands online, so there is nothing to look for after signing in. Everything else that needs
/// the service answers that there is no signal.
class PhoneOnlyService extends NoService {
  const PhoneOnlyService();

  @override
  Future<List<Membership>> myFarms() async => const [];
}

/// Accounts that exist on this phone only. A password is not checked and never kept.
class PhoneOnlyAccount implements Account {
  PhoneOnlyAccount._(this._file, this._known, this._user);

  static Future<PhoneOnlyAccount> open(File file) async {
    if (!await file.exists()) return PhoneOnlyAccount._(file, [], null);
    final saved = jsonDecode(await file.readAsString()) as Map<String, Object?>;
    final known = [
      for (final one in (saved['known'] as List).cast<Map<String, Object?>>())
        User(id: one['id'] as String, name: one['name'] as String, email: one['email'] as String),
    ];
    return PhoneOnlyAccount._(file, known, known.where((one) => one.id == saved['signedIn']).firstOrNull);
  }

  final File _file;
  final List<User> _known;

  @override
  User? get user => _user;
  User? _user;

  @override
  Stream<User?> get changes => _changes.stream;
  final _changes = StreamController<User?>.broadcast();

  @override
  Future<void> register({required String name, required String email, required String password}) async {
    if (_find(email) != null) throw AccountProblem.emailInUse;
    final user = User(id: const Uuid().v4(), name: name.trim(), email: email.trim());
    _known.add(user);
    await _change(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async =>
      _change(_find(email) ?? (throw AccountProblem.wrongPassword));

  @override
  Future<void> signOut() => _change(null);

  User? _find(String email) =>
      _known.where((one) => one.email.toLowerCase() == email.trim().toLowerCase()).firstOrNull;

  Future<void> _change(User? user) async {
    await _file.parent.create(recursive: true);
    final fresh = File('${_file.path}.new');
    await fresh.writeAsString(
      jsonEncode({
        'signedIn': user?.id,
        'known': [
          for (final one in _known) {'id': one.id, 'name': one.name, 'email': one.email},
        ],
      }),
      flush: true,
    );
    await fresh.rename(_file.path);
    _user = user;
    _changes.add(user);
  }
}

Future<bool> _saveFile(String name, Uint8List bytes) async =>
    await FilePicker.platform.saveFile(fileName: name, bytes: bytes) != null;

Future<bool> _sendText(String text) async {
  final result = await SharePlus.instance.share(ShareParams(text: text));
  return result.status != ShareResultStatus.dismissed;
}
