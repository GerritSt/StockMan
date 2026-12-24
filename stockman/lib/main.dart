import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import 'account/account.dart';
import 'screens/app.dart';
import 'screens/farm_scope.dart';
import 'sharing/farm_service.dart';
import 'storage/farm_files.dart';

/// Connects the parts of the app and starts it. Nothing is decided here.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final folder = await getApplicationSupportDirectory();
  runApp(
    StockMan(
      phone: Phone(
        account: const OnePerson(),
        files: FarmFiles(Directory('${folder.path}/stockman')),
        service: const NoService(),
        clock: DateTime.now,
        newId: const Uuid().v4,
        saveFile: _saveFile,
      ),
    ),
  );
}

Future<bool> _saveFile(String name, Uint8List bytes) async =>
    await FilePicker.platform.saveFile(fileName: name, bytes: bytes) != null;
