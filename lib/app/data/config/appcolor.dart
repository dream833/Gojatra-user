import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color warmIvory = Color(0xFFF8F6F0);

  /// Primary brand / CTA & selected ride
  static const Color deepForestGreen = Color(0xFF075B30);

  /// Dark map / search background
  static const Color forestCharcoal = Color(0xFF10251A);

  /// Main text & headings
  static const Color nearBlack = Color(0xFF171A18);

  /// Secondary text & descriptions
  static const Color softSlate = Color(0xFF656B66);

  /// Card background
  static const Color softWhite = Color(0xFFFFFEFB);

  /// Neutral card / inactive ride card state
  static const Color stone = Color(0xFFF0EDE5);

  /// Divider / input border
  static const Color warmBeige = Color(0xFFDED7C9);

  /// Accent / recommendation / notification dot
  static const Color champagneGold = Color(0xFFC9A55A);

  /// Success / location pin dot
  static const Color freshGreen = Color(0xFF159447);

  /// Map water / tiny accent only
  static const Color mistBlue = Color(0xFFDCEAF0);

  // ===========================================================================
  // 2. SEMANTIC DESIGN SYSTEM MAPPINGS
  // ===========================================================================
  static const Color background = warmIvory;
  static const Color primary = deepForestGreen;
  static const Color primaryDark = Color(0xFF054424);
  static const Color primaryLight = Color(0xFFEBF3EE);
  static const Color primaryMuted = Color(0xFF265939);

  static const Color textPrimary = nearBlack;
  static const Color textSecondary = softSlate;
  static const Color textMuted = Color(0xFF888F8A);
  static const Color textWhite = Colors.white;

  static const Color surface = softWhite;
  static const Color cardBackground = softWhite;
  static const Color cardNeutral = stone;
  static const Color surfaceMuted = stone;
  static const Color surfaceWarm = Color(0xFFF2ECE1);

  static const Color border = warmBeige;
  static const Color borderLight = Color(0xFFEBE5DB);
  static const Color divider = warmBeige;

  static const Color accentGold = champagneGold;
  static const Color badgeGold = champagneGold;
  static const Color accentYellow = champagneGold;
  static const Color notificationDot = champagneGold;

  static const Color success = freshGreen;
  static const Color locationDot = freshGreen;

  static const Color mapBackground = forestCharcoal;
  static const Color mapWater = mistBlue;

  // Functional Alerts
  static const Color warning = champagneGold;
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF0284C7);

  // Subtle Tints & Backwards Compatibility
  static const Color lineArt = Color(0xFFE7E0D3);
  static const Color accent = champagneGold;
  static const Color accentOrange = Color(
    0xFFFE7002,
  ); // Only inside GO JATRA emblem
  static const Color accentLight = Color(0xFFFBF0EC);
  static const Color glow = Color(0x22143F24);
  static const Color shadow = Color(0x10000000);

  // Gradients
  static const LinearGradient forestCharcoalGradient = LinearGradient(
    colors: [Color(0xFF132D20), Color(0xFF0D1E15)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroCardGradient = forestCharcoalGradient;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF075B30), Color(0xFF054424)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
