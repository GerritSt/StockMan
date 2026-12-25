import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'account/google_sign_in.dart';
import 'account/phone_browser.dart';
import 'account/supabase_account.dart';
import 'screens/app.dart';
import 'screens/farm_scope.dart';
import 'sharing/farm_service.dart';
import 'sharing/supabase_service.dart';
import 'storage/farm_files.dart';
import 'words/words.dart';

/// Connects the parts of the app and starts it. Nothing is decided here.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = Directory('${(await getApplicationSupportDirectory()).path}/stockman');
  final files = FarmFiles(folder);
  language = await _languageOf(files);
  final online = await _openOnline();
  runApp(
    StockMan(
      phone: Phone(
        account: await SupabaseAccount.open(
          service: online?.auth,
          google: online == null
              ? null
              : GoogleSignIn(service: online.auth, address: _address, browser: PhoneBrowser()),
          file: File('${folder.path}/signed-in.json'),
        ),
        files: files,
        service: online == null ? const NoService() : SupabaseService(online),
        clock: DateTime.now,
        newId: const Uuid().v4,
        saveFile: _saveFile,
        pickFile: _pickFile,
        takePhoto: _takePhoto,
        sendText: _sendText,
        sendFile: _sendFile,
      ),
    ),
  );
}

/// The one that was chosen, or else the language of the phone. The first page asks it anyway, because many
/// Afrikaans people have an English phone.
Future<Language> _languageOf(FarmFiles files) async {
  String? chosen;
  try {
    chosen = await files.language();
  } catch (_) {
    // Whatever is wrong with that file, the app opens.
  }
  final phone = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return Language.of(chosen) ?? Language.of(phone) ?? Language.english;
}

/// Both stand in the settings file on the laptop and are given while building.
const _address = String.fromEnvironment('SUPABASE_URL'), _key = String.fromEnvironment('SUPABASE_ANON_KEY');

/// The online service, or null when this app was built without its address.
Future<SupabaseClient?> _openOnline() async {
  // The example of the settings file has an address that ends in .invalid.
  if (_address.isEmpty || _address.endsWith('.invalid')) return null;
  try {
    final online = await Supabase.initialize(
      url: _address,
      anonKey: _key,
      // Who comes back from the page of Google is heard in google_sign_in.dart.
      authOptions: const FlutterAuthClientOptions(detectSessionInUri: false),
    );
    return online.client;
  } catch (_) {
    // Whatever is wrong with it, the farm on the phone must open.
    return null;
  }
}

Future<bool> _saveFile(String name, Uint8List bytes) async =>
    await FilePicker.platform.saveFile(fileName: name, bytes: bytes) != null;

/// Any file can be chosen. Phones don't agree on what an Excel or CSV file is, so a filter would hide some.
Future<({String name, Uint8List bytes})?> _pickFile() async {
  final file = (await FilePicker.platform.pickFiles(withData: true))?.files.single;
  return file == null ? null : (name: file.name, bytes: file.bytes!);
}

/// Never larger than it has to be, so that it can be sent to another phone with weak signal.
Future<Uint8List?> _takePhoto({required bool camera, required int longest}) async {
  final photo = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: longest.toDouble(),
    maxHeight: longest.toDouble(),
    imageQuality: 65,
  );
  return photo?.readAsBytes();
}

Future<bool> _sendText(String text) async {
  final result = await SharePlus.instance.share(ShareParams(text: text));
  return result.status != ShareResultStatus.dismissed;
}

Future<bool> _sendFile(String name, Uint8List bytes) async {
  final result = await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: _excelFile)],
      fileNameOverrides: [name],
    ),
  );
  return result.status != ShareResultStatus.dismissed;
}

const _excelFile = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
