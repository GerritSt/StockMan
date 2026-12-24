import 'package:flutter/material.dart';

void main() => runApp(const StockMan());

/// A plain start page. The first working slice puts the farm behind it.
class StockMan extends StatelessWidget {
  const StockMan({super.key});

  @override
  Widget build(BuildContext context) => const MaterialApp(
    title: 'StockMan',
    home: Scaffold(body: Center(child: Text('StockMan'))),
  );
}
