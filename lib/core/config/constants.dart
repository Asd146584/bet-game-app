import 'package:flutter/material.dart';

/// 🔥 Firebase / Cloud Functions
class FirebaseFunctionsNames {
  static const String plinkoPlay = 'plinkoPlay';
}

/// 🎯 Plinko core constants
class PlinkoConstants {
  /// Peg board
  static const int rows = 12;
  static const double pegRadius = 4;
  static const double ballRadius = 6;

  /// Board layout
  static const double boardPadding = 12;
  static const double boardAspectRatio = 0.9;

  /// Physics
  static const double gravity = 0.8;
  static const double horizontalStep = 14;
  static const int animationMs = 2600;

  /// Gameplay
  static const int maxSimultaneousBalls = 100;

  /// Bet options
  static const List<int> bets = [
    1,
    2,
    5,
    10,
    25,
    50,
    100,
    1000,
    5000,
    10000,
  ];
}

/// 🎲 Risk levels
enum PlinkoRisk {
  low,
  medium,
  high,
}

/// 🎨 UI colors
class PlinkoColors {
  static const Color lowRisk = Colors.green;
  static const Color mediumRisk = Colors.orange;
  static const Color highRisk = Colors.red;

  static const Color peg = Colors.white;
  static const Color ball = Colors.greenAccent;

  static const Color slotLow = Colors.blue;
  static const Color slotMedium = Colors.orange;
  static const Color slotHigh = Colors.red;
}

/// 📊 RTP / logging
class AnalyticsConstants {
  static const String eventPlinkoPlay = 'plinko_play';
  static const String eventPlinkoResult = 'plinko_result';
}
