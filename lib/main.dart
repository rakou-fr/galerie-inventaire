import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const GalerieApp());
}

class GalerieApp extends StatelessWidget {
  const GalerieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Galerie Inventaire',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF6D4C41),
        scaffoldBackgroundColor: const Color(0xFFF7F5F2),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}