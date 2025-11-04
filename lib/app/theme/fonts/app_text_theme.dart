import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ashik_ecommerce/app/theme/colors/app_colors.dart';

class AppTextTheme {
  static TextTheme buildTextTheme(ColorScheme colorScheme) {
    // Titles: Montserrat, Body: Inter, Price/Prominent: Sora
    final TextStyle titleBase = GoogleFonts.montserrat(color: colorScheme.onSurface);
    final TextStyle bodyBase = GoogleFonts.inter(color: colorScheme.onSurface);
    final TextStyle priceBase = GoogleFonts.sora(color: colorScheme.onSurface);

    return TextTheme(
      // Titles
      titleLarge: titleBase.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
      titleMedium: titleBase.copyWith(fontSize: 18, fontWeight: FontWeight.w600),
      titleSmall: titleBase.copyWith(fontSize: 16, fontWeight: FontWeight.w600),

      // Body
      bodyLarge: bodyBase.copyWith(fontSize: 16, fontWeight: FontWeight.w400, height: 1.4),
      bodyMedium: bodyBase.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.4),
      bodySmall: bodyBase.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.3),

      // Labels (buttons)
      labelLarge: GoogleFonts.montserrat(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
      labelMedium: GoogleFonts.montserrat(fontSize: 12, fontWeight: FontWeight.w600),
      labelSmall: GoogleFonts.montserrat(fontSize: 11, fontWeight: FontWeight.w600),

      // Headlines for price prominence
      headlineSmall: priceBase.copyWith(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.secondary),
    );
  }
}


