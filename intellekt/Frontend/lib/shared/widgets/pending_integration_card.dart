import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';

/// A clearly labelled notice for features whose UI is built but whose backend
/// endpoint does not exist yet. Never shows sample data.
class PendingIntegrationCard extends StatelessWidget {
  const PendingIntegrationCard({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.construction_rounded,
    this.dense = false,
  });

  final String title;
  final String message;
  final IconData icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    const accent = AppColors.warning;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(dense ? AppSpacing.sm : AppSpacing.md),
      decoration: BoxDecoration(
        color: isDark
            ? accent.withValues(alpha: 0.12)
            : AppColors.warningSoft,
        borderRadius: AppRadius.mdAll,
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: dense ? 18 : 22, color: accent),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isDark ? theme.colorScheme.onSurface : const Color(0xFF92400E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? theme.colorScheme.onSurfaceVariant
                        : const Color(0xFF92400E).withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
