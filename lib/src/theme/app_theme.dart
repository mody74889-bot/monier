import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const plaster = Color(0xfff3e7d2);
  static const plasterDeep = Color(0xffd3a66e);
  static const ink = Color(0xff2a1a10);
  static const wood = Color(0xff5b321b);
  static const woodLight = Color(0xff8a5429);
  static const turquoise = Color(0xff1395a8);
  static const turquoiseDark = Color(0xff08707e);
  static const clay = Color(0xffc25a2b);
  static const gold = Color(0xffd8a53a);
  static const night = Color(0xff10100e);
  static const cream = Color(0xfffff6e8);
}

class AppTheme {
  static ThemeData get light {
    final baseText = GoogleFonts.cairoTextTheme();

    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.turquoise,
        brightness: Brightness.light,
        surface: AppColors.plaster,
      ),
      scaffoldBackgroundColor: AppColors.plaster,
      textTheme: baseText.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      iconTheme: const IconThemeData(color: AppColors.ink),
    );
  }
}
