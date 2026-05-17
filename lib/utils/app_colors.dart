import 'package:flutter/material.dart';

class AppColors {
  // Core palette
  static const Color background = Color(0xFF0A0A0F);
  static const Color surface = Color(0xFF12121A);
  static const Color surfaceVariant = Color(0xFF1A1A28);
  static const Color card = Color(0xFF161622);

  // Accent colors
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color neonBlueGlow = Color(0x4000D4FF);
  static const Color neonBlueDim = Color(0xFF0096B4);

  static const Color emergencyRed = Color(0xFFFF2B5E);
  static const Color emergencyRedGlow = Color(0x40FF2B5E);
  static const Color emergencyRedDark = Color(0xFFB01F44);

  static const Color safeGreen = Color(0xFF00FFB2);
  static const Color safeGreenGlow = Color(0x4000FFB2);

  static const Color warningOrange = Color(0xFFFF8C00);
  static const Color warningOrangeGlow = Color(0x40FF8C00);

  // Text
  static const Color textPrimary = Color(0xFFF0F0FF);
  static const Color textSecondary = Color(0xFF8888AA);
  static const Color textMuted = Color(0xFF444466);

  // Borders
  static const Color borderDim = Color(0xFF1E1E35);
  static const Color borderActive = Color(0xFF00D4FF);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF00D4FF), Color(0xFF0063FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emergencyGradient = LinearGradient(
    colors: [Color(0xFFFF2B5E), Color(0xFF7B0022)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient safeGradient = LinearGradient(
    colors: [Color(0xFF00FFB2), Color(0xFF007A55)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF0A0A1A), Color(0xFF06060F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
