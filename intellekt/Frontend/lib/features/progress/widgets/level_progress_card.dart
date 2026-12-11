import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../data/models/student_models.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/responsive_body.dart';

/// Level, XP and progress to the next level, from `GET /gamification/levels`.
class LevelProgressCard extends StatelessWidget {
  const LevelProgressCard({
    super.key,
    required this.status,
    this.showLadder = false,
    this.onTap,
  });

  final GamificationStatus status;
  final bool showLadder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = status.nextLevel;
    const onGradient = Colors.white;

    return AppCard(
      gradient: AppColors.brandGradient,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: AppRadius.mdAll,
                ),
                child: const Icon(Icons.military_tech_rounded,
                    color: onGradient, size: 26),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LEVEL',
                        style: theme.textTheme.labelSmall?.copyWith(
                            color: onGradient.withValues(alpha: 0.8),
                            letterSpacing: 1)),
                    Text(
                      status.currentLevel.isEmpty ? '—' : status.currentLevel,
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: onGradient),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${status.currentXp}',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(color: onGradient)),
                  Text('XP',
                      style: theme.textTheme.labelSmall?.copyWith(
                          color: onGradient.withValues(alpha: 0.8))),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppProgressBar(
            value: status.progressToNext,
            color: Colors.white,
            height: 8,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            next == null
                ? 'Top level reached'
                : '${status.xpToNext} XP to ${next.name}',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: onGradient.withValues(alpha: 0.9)),
          ),
          if (showLadder && status.levels.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final level in status.levels)
                  _LevelChip(
                    level: level,
                    reached: status.currentXp >= level.xpRequired,
                    current: level.name == status.currentLevel,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LevelChip extends StatelessWidget {
  const _LevelChip({
    required this.level,
    required this.reached,
    required this.current,
  });

  final GamificationLevel level;
  final bool reached;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: current
            ? Colors.white
            : Colors.white.withValues(alpha: reached ? 0.22 : 0.08),
        borderRadius: AppRadius.smAll,
      ),
      child: Text(
        '${level.name} · ${level.xpRequired}',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: current
                  ? AppColors.indigo
                  : Colors.white.withValues(alpha: reached ? 1 : 0.7),
              letterSpacing: 0,
            ),
      ),
    );
  }
}
