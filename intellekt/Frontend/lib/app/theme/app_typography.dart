import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography: Plus Jakarta Sans for headings, Inter for body text.
///
/// Both are fetched by google_fonts at runtime and cached. If the device is
/// offline on first launch, Flutter falls back to the platform font.
abstract final class AppTypography {
  static TextTheme textTheme(Color primaryText, Color secondaryText) {
    final body = GoogleFonts.interTextTheme();
    TextStyle heading(TextStyle? base, double size, FontWeight weight,
        {double letterSpacing = -0.2, double height = 1.25}) {
      return GoogleFonts.plusJakartaSans(
        textStyle: base,
        fontSize: size,
        fontWeight: weight,
        letterSpacing: letterSpacing,
        height: height,
        color: primaryText,
      );
    }

    return body.copyWith(
      displayLarge: heading(body.displayLarge, 44, FontWeight.w800, letterSpacing: -1),
      displayMedium: heading(body.displayMedium, 36, FontWeight.w800, letterSpacing: -0.8),
      displaySmall: heading(body.displaySmall, 30, FontWeight.w700, letterSpacing: -0.6),
      headlineLarge: heading(body.headlineLarge, 28, FontWeight.w700, letterSpacing: -0.5),
      headlineMedium: heading(body.headlineMedium, 24, FontWeight.w700, letterSpacing: -0.4),
      headlineSmall: heading(body.headlineSmall, 20, FontWeight.w700, letterSpacing: -0.3),
      titleLarge: heading(body.titleLarge, 18, FontWeight.w700),
      titleMedium: heading(body.titleMedium, 16, FontWeight.w600, letterSpacing: -0.1),
      titleSmall: heading(body.titleSmall, 14, FontWeight.w600, letterSpacing: 0),
      bodyLarge: body.bodyLarge?.copyWith(
          fontSize: 16, height: 1.55, color: primaryText),
      bodyMedium: body.bodyMedium?.copyWith(
          fontSize: 14.5, height: 1.5, color: primaryText),
      bodySmall: body.bodySmall?.copyWith(
          fontSize: 12.5, height: 1.45, color: secondaryText),
      labelLarge: body.labelLarge?.copyWith(
          fontSize: 14.5, fontWeight: FontWeight.w600, letterSpacing: 0.1),
      labelMedium: body.labelMedium?.copyWith(
          fontSize: 12.5, fontWeight: FontWeight.w600, color: secondaryText),
      labelSmall: body.labelSmall?.copyWith(
          fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.4,
          color: secondaryText),
    );
  }
}
