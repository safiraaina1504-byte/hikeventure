import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const HikeVentureApp());
}

class HikeVentureApp extends StatelessWidget {
  const HikeVentureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HIKEVENTURE',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F6F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF245C43),
        ),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}