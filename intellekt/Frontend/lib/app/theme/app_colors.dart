import 'package:flutter/material.dart';

/// IntelleKt colour palette.
///
/// Indigo and violet are the accents; neutrals are slate-tinted so that text
/// and maths stay crisp on white surfaces.
abstract final class AppColors {
  // Brand accents
  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoDark = Color(0xFF4338CA);
  static const Color indigoSoft = Color(0xFFEEF2FF);
  static const Color violet = Color(0xFF7C3AED);
  static const Color violetSoft = Color(0xFFF5F3FF);

  // Light neutrals
  static const Color background = Color(0xFFF7F8FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF1F3F9);
  static const Color border = Color(0xFFE3E7EF);
  static const Color ink = Color(0xFF0F172A);
  static const Color inkSoft = Color(0xFF334155);
  static const Color textSecondary = Color(0xFF64748B);
  static const Color textMuted = Color(0xFF94A3B8);

  // Dark neutrals
  static const Color darkBackground = Color(0xFF0B0F1A);
  static const Color darkSurface = Color(0xFF131A2A);
  static const Color darkSurfaceMuted = Color(0xFF1B2335);
  static const Color darkBorder = Color(0xFF26304A);
  static const Color darkText = Color(0xFFE6E9F2);
  static const Color darkTextSecondary = Color(0xFF9AA4BC);

  // Semantic
  static const Color success = Color(0xFF059669);
  static const Color successSoft = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFFFBEB);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF0284C7);
  static const Color infoSoft = Color(0xFFF0F9FF);

  /// The one brand gradient, used sparingly (logo, hero card, primary CTA).
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [indigo, violet],
  );

  /// Colour for a backend difficulty label ("Beginner", "Intermediate", ...).
  static Color forDifficulty(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
      case 'easy':
        return success;
      case 'intermediate':
      case 'medium':
        return warning;
      case 'advanced':
      case 'hard':
        return error;
      default:
        return indigo;
    }
  }

  /// Colour for a percentage score (0-100).
  static Color forScore(double score) {
    if (score >= 70) return success;
    if (score >= 40) return warning;
    return error;
  }
}
