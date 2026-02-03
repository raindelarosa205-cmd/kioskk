import 'package:flutter/material.dart';

class AppConstants {
  // Colors - Green Theme
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF66BB6A);
  static const Color darkGreen = Color(0xFF1B5E20);
  static const Color backgroundColor = Color(0xFFF1F8F4);
  static const Color cardColor = Colors.white;
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);

  // Text Styles
  static const TextStyle headerStyle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: primaryGreen,
  );

  static const TextStyle titleStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 18,
    color: textPrimary,
  );

  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    color: textSecondary,
  );

  // Voice Commands
  static const List<String> exitCommands = [
    'exit',
    'back',
    'go back',
    'home',
    'return',
  ];

  // Intents
  static const String intentSchedule = 'schedule';
  static const String intentEvents = 'events';
  static const String intentLocation = 'location';
  static const String intentAbout = 'about';
  static const String intentExit = 'exit';

  // Building Info
  static const String buildingName = 'Tamaraw Building';

  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
}
