import 'package:flutter/material.dart';

class AppColors {
  // Common Design System Specification
  // Background: Warm ivory #F8F6F0
  static const Color background = Color(0xFFF8F6F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFF2ECE1);
  static const Color surfaceWarmLight = Color(0xFFF8F4EC);
  static const Color cardNeutral = Color(0xFFF0EBE1);

  // Primary green: #075B30
  static const Color primary = Color(0xFF075B30);
  static const Color primaryDark = Color(0xFF054826);
  static const Color primaryLight = Color(0xFFEAF2EB);
  static const Color primaryMuted = Color(0xFF265939);

  // Text: #171A18, Secondary text: #646964
  static const Color textPrimary = Color(0xFF171A18);
  static const Color textSecondary = Color(0xFF646964);
  static const Color textMuted = Color(0xFF8C958E);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Accent gold: #C9A55A — use sparingly
  static const Color accentGold = Color(0xFFC9A55A);
  static const Color lineArt = Color(0xFFE7E0D3);
  static const Color accent = Color(0xFFFC2802);
  static const Color accentOrange = Color(0xFFFE7002);
  static const Color badgeGold = Color(0xFFC9A55A);

  // Functional Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0284C7);

  // Surface & Backwards compatibility aliases
  static const Color surfaceMuted = Color(0xFFF2ECE1);
  static const Color accentLight = Color(0xFFFBF0EC);
  static const Color accentYellow = Color(0xFFE5BC6A);
  static const Color glow = Color(0x22143F24);
  static const Color shadow = Color(0x10000000);

  // Borders & Dividers
  static const Color border = Color(0xFFE6DFD3);
  static const Color borderLight = Color(0xFFEFE9DE);
  static const Color divider = Color(0xFFEAE3D6);

  // Offer Cards
  static const Color offerGreenTint = Color(0xFFE8EFE5);
  static const Color offerWarmTint = Color(0xFFF0EBE2);

  // Gradients
  static const LinearGradient heroCardGradient = LinearGradient(
    colors: [Color(0xFF222B25), Color(0xFF151C17)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF143F24), Color(0xFF0B2414)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
