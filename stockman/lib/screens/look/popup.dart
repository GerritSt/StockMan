import 'package:flutter/material.dart';

import 'look.dart';

/// Shows something over the page. It moves up with the keyboard, so no button is covered.
Future<T?> showPopup<T>(BuildContext context, {required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(
      Look.side,
      Look.side,
      Look.side,
      Look.side + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(child: builder(context)),
  ),
);
