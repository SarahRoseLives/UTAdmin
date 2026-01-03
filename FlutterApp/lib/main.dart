import 'package:flutter/material.dart';
import 'screens/connection_screen.dart';

void main() => runApp(const UT2004AdminApp());

class UT2004AdminApp extends StatelessWidget {
  const UT2004AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UT2004 Admin',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const ConnectionScreen(),
    );
  }
}
