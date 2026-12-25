import 'package:flutter/material.dart';

import '../../../words/words.dart';
import '../../look/ways.dart';
import '../add_cattle.dart';
import 'choose_file.dart';

/// Asks how the first cattle come in: typed tag after tag, or from the farmer's own list.
Future<void> openHowToAdd(BuildContext context) => openWays(context, tr('Add cattle'), [
  (tr('Type the tags'), Icons.keyboard_outlined, openAddCattle),
  (tr('From an Excel list'), Icons.table_chart_outlined, openChooseFile),
]);
