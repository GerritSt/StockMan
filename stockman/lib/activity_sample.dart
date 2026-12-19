import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show appFlavor;

import 'src/Pages/Activities/activities_page.dart';
import 'src/features/activities/activity_book.dart';
import 'src/models/cattle_profile.dart';

/// Fail immediately if a future screen tries Dart HTTP in offline practice.
/// Native plugins and the phone's radio are outside this override.
class OfflinePractice extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw const SocketException('Offline practice blocks Dart HTTP');
  }
}

void main() {
  const offline = appFlavor == 'offline';
  if (offline) HttpOverrides.global = OfflinePractice();
  runApp(
    MaterialApp(
      title: 'StockMan Activities · Sample',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xff164c3a),
        useMaterial3: true,
      ),
      home: ActivitiesPage(
        userId: offline ? 'stockman-offline-only' : 'stockman-sample-only',
        offlinePractice: offline,
        sample: true,
        camps: () async => <CampOption>[
          for (final camp in ['Ridge', 'Valley'])
            (
              farmId: 'north',
              campId: camp,
              label: 'Sample Farm / $camp',
              load: () async => [
                for (final row in const [
                  ('a', '0017', 'Blue'),
                  ('b', '17', 'Yellow'),
                  ('c', 'B-04', 'Blue'),
                  ('d', 'A-27', 'Green'),
                ])
                  Cattle(
                    id: '$camp-${row.$1}',
                    tagNumber: row.$2,
                    tagColour: row.$3,
                    farmId: 'north',
                    campId: camp,
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
