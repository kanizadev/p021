import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Sage palette
  static const sage = Color(0xFF9CAF88);
  static const sageLight = Color(0xFFB8C9A8);
  static const sageMuted = Color(0xFF8A9E7E);
  static const sageDark = Color(0xFF6B7F5E);
  static const sageDeep = Color(0xFF4A5D44);
  static const sageGlow = Color(0xFFC5D4B8);
  static const cream = Color(0xFFE8EDE4);

  // Legacy aliases (used across the app)
  static const primaryGreen = sageDark;
  static const accentGreen = sage;
  static const cyan = sageLight;
  static const deepBlue = sageDeep;

  static const bgDark1 = Color(0xFF0F1412);
  static const bgDark2 = Color(0xFF1A211E);
  static const bgDark3 = Color(0xFF28332E);
  static const bgElevated = Color(0xFF323D37);

  static const glass15 = Color(0x2EB8C9A8);
  static const glass08 = Color(0x18B8C9A8);
  static const glassBorder = Color(0x45C5D4B8);

  static const textPrimary = Color(0xFFF2F5EF);
  static const textSecondary = Color(0xB3B8C9A8);
  static const error = Color(0xFFE57373);
  static const success = sage;

  static const ecoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0C100E),
      bgDark1,
      bgDark2,
      Color(0xFF2A3832),
    ],
    stops: [0.0, 0.3, 0.65, 1.0],
  );

  static const accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sageDeep, sageDark, sage, sageLight],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sageDeep, sageDark, sageMuted, sage],
  );

  static const cardShine = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x33C5D4B8),
      Color(0x08B8C9A8),
      Color(0x00000000),
    ],
  );
}
