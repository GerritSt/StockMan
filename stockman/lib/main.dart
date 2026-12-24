import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import 'account/supabase_account.dart';
import 'screens/app.dart';
import 'screens/farm_scope.dart';
import 'sharing/farm_service.dart';
import 'sharing/supabase_service.dart';
import 'storage/farm_files.dart';

/// Connects the parts of the app and starts it. Nothing is decided here.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = Directory('${(await getApplicationSupportDirectory()).path}/stockman');
  final online = await _openOnline();
  runApp(
    StockMan(
      phone: Phone(
        account: await SupabaseAccount.open(
          service: online?.auth,
          file: File('${folder.path}/signed-in.json'),
        ),
        files: FarmFiles(folder),
        service: online == null ? const NoService() : SupabaseService(online),
        clock: DateTime.now,
        newId: const Uuid().v4,
        saveFile: _saveFile,
        pickFile: _pickFile,
        takePhoto: _takePhoto,
        sendText: _sendText,
      ),
    ),
  );
}

/// The online service, or null when this app was built without its address. That stands in the settings
/// file on the laptop and is given while building.
Future<SupabaseClient?> _openOnline() async {
  const address = String.fromEnvironment('SUPABASE_URL'), key = String.fromEnvironment('SUPABASE_ANON_KEY');
  // The example of the settings file has an address that ends in .invalid.
  if (address.isEmpty || address.endsWith('.invalid')) return null;
  try {
    final online = await Supabase.initialize(
      url: address,
      anonKey: key,
      // Nobody signs in by tapping a link in an email.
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

/// Large enough to read a page of A4, and small enough to send to another phone.
Future<Uint8List?> _takePhoto({required bool camera}) async {
  final photo = await ImagePicker().pickImage(
    source: camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: 1600,
    maxHeight: 1600,
    imageQuality: 65,
  );
  return photo?.readAsBytes();
}

Future<bool> _sendText(String text) async {
  final result = await SharePlus.instance.share(ShareParams(text: text));
  return result.status != ShareResultStatus.dismissed;
}
