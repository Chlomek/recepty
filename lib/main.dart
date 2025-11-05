import 'package:flutter/material.dart';
import 'screens/home.dart';
import 'screens/Recepty.dart';
import 'screens/nakupni_seznam.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomeScreen(),
      routes: {
        ReceptyScreen.routeName: (ctx) => const ReceptyScreen(),
        NakupniSeznam.routeName: (ctx) => const NakupniSeznam(),
      },
    );
  }
}
