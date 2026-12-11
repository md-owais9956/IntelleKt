import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../app/theme/app_colors.dart';

/// IntelleKt mark: a rounded indigo-violet tile with an integral sign and a
/// small node, suggesting "maths + intelligence". Drawn in code, no assets.
class IntelleKtLogo extends StatelessWidget {
  const IntelleKtLogo({super.key, this.size = 56});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(size * 0.3),
        boxShadow: [
          BoxShadow(
            color: AppColors.indigo.withValues(alpha: 0.28),
            blurRadius: size * 0.35,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            '∫', // ∫
            style: GoogleFonts.dmSerifDisplay(
              fontSize: size * 0.62,
              color: Colors.white,
              height: 1.05,
            ),
          ),
          Positioned(
            right: size * 0.2,
            top: size * 0.2,
            child: Container(
              width: size * 0.13,
              height: size * 0.13,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wordmark "IntelleKt" with the K accented.
class IntelleKtWordmark extends StatelessWidget {
  const IntelleKtWordmark({super.key, this.fontSize = 28});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.8,
      color: scheme.onSurface,
    );
    return Text.rich(
      TextSpan(
        style: style,
        children: [
          const TextSpan(text: 'Intelle'),
          TextSpan(text: 'K', style: style.copyWith(color: scheme.primary)),
          const TextSpan(text: 't'),
        ],
      ),
    );
  }
}
