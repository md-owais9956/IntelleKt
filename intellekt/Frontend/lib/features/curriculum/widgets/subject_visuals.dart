import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Picks an icon and accent for a subject from its name. Purely cosmetic;
/// unknown subjects get a neutral default so new backend subjects just work.
class SubjectVisuals {
  const SubjectVisuals(this.icon, this.color);

  final IconData icon;
  final Color color;

  static SubjectVisuals forName(String name) {
    final n = name.toLowerCase();
    if (n.contains('laplace') || n.contains('transform')) {
      return const SubjectVisuals(Icons.transform_rounded, AppColors.violet);
    }
    if (n.contains('fourier')) {
      return const SubjectVisuals(Icons.graphic_eq_rounded, Color(0xFF0891B2));
    }
    if (n.contains('differential equation')) {
      return const SubjectVisuals(Icons.ssid_chart_rounded, Color(0xFFDB2777));
    }
    if (n.contains('differential') || n.contains('derivative')) {
      return const SubjectVisuals(Icons.show_chart_rounded, AppColors.indigo);
    }
    if (n.contains('integral') || n.contains('integration')) {
      return const SubjectVisuals(Icons.area_chart_rounded, Color(0xFF059669));
    }
    if (n.contains('linear algebra') || n.contains('matri')) {
      return const SubjectVisuals(Icons.grid_on_rounded, Color(0xFFEA580C));
    }
    if (n.contains('vector')) {
      return const SubjectVisuals(Icons.north_east_rounded, Color(0xFF2563EB));
    }
    if (n.contains('probab') || n.contains('statist')) {
      return const SubjectVisuals(Icons.casino_outlined, Color(0xFF7C3AED));
    }
    return const SubjectVisuals(Icons.functions_rounded, AppColors.indigo);
  }
}

/// Rounded icon badge used on subject cards and headers.
class SubjectIconBadge extends StatelessWidget {
  const SubjectIconBadge({super.key, required this.name, this.size = 48});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final visuals = SubjectVisuals.forName(name);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: visuals.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(visuals.icon, color: visuals.color, size: size * 0.5),
    );
  }
}
