import 'package:flutter/material.dart';
import 'package:gwen_app/screens/voice_auth_screen.dart';

void main() {
  runApp(const GwenAIApp());
}

class GwenAIApp extends StatelessWidget {
  const GwenAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GWEN AI',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFF00F3FF),
        scaffoldBackgroundColor: const Color(0xFF050510),
        fontFamily: 'SegoeUI',
      ),
      home: const VoiceAuthScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}