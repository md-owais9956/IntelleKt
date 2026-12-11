import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/formatters.dart';

/// Greeting with the student's first name and an initials avatar.
class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.fullName, this.onAvatarTap});

  final String? fullName;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final first = Formatters.firstName(fullName);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(Formatters.greeting(),
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 2),
              Text(
                first.isEmpty ? 'Welcome' : first,
                style: theme.textTheme.headlineMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Semantics(
          button: true,
          label: 'Open profile',
          child: InkWell(
            onTap: onAvatarTap,
            customBorder: const CircleBorder(),
            child: CircleAvatar(
              radius: 24,
              backgroundColor: scheme.primaryContainer,
              child: Text(
                Formatters.initials(fullName),
                style: theme.textTheme.titleSmall
                    ?.copyWith(color: scheme.onPrimaryContainer),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
