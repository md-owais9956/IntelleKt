import 'package:flutter/material.dart';

/// Spacing, radius and elevation tokens used across the app.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal padding for page content.
  static const double page = 20;

  /// Maximum readable width on tablets / large phones in landscape.
  static const double maxContentWidth = 720;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: page);
}

abstract final class AppRadius {
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
}

abstract final class AppShadows {
  /// Very soft shadow for resting cards.
  static List<BoxShadow> card(Brightness brightness) {
    if (brightness == Brightness.dark) return const [];
    return const [
      BoxShadow(
        color: Color(0x0F1E1B4B),
        blurRadius: 18,
        offset: Offset(0, 6),
      ),
      BoxShadow(
        color: Color(0x0A0F172A),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
    ];
  }

  /// Slightly stronger shadow for floating elements (input bar, nav).
  static List<BoxShadow> floating(Brightness brightness) {
    if (brightness == Brightness.dark) return const [];
    return const [
      BoxShadow(
        color: Color(0x141E1B4B),
        blurRadius: 24,
        offset: Offset(0, -2),
      ),
    ];
  }
}
