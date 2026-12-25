import 'package:flutter/material.dart';

import '../../look/ways.dart';
import '../add_cattle.dart';
import 'choose_file.dart';

/// Asks how the first cattle come in: typed tag after tag, or from the farmer's own list.
Future<void> openHowToAdd(BuildContext context) => openWays(context, 'Add cattle', const [
  ('Type the tags', Icons.keyboard_outlined, openAddCattle),
  ('From an Excel list', Icons.table_chart_outlined, openChooseFile),
]);
