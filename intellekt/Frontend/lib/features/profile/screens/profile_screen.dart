import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../../shared/widgets/intellekt_logo.dart';
import '../../../shared/widgets/responsive_body.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/providers/auth_controller.dart';
import '../../learning/providers/learning_providers.dart';
import '../../progress/providers/progress_providers.dart';
import '../providers/settings_controller.dart';
import '../widgets/backend_url_sheet.dart';
import '../widgets/settings_tile.dart';

/// Student details, settings, app information and logout.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _loggingOut = false;

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need to sign in again to continue.',
      confirmLabel: 'Log out',
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (!ok) return;
    setState(() => _loggingOut = true);
    await ref.read(authControllerProvider.notifier).logout();
    // The router redirects to /login; this widget is then disposed.
  }

  Future<void> _clearHistory() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Clear recent topics?',
      message: 'This removes the recently visited list on this device. '
          'Your quiz progress on the server is not affected.',
      confirmLabel: 'Clear',
      icon: Icons.history_rounded,
    );
    if (!ok) return;
    await ref.read(recentTopicsProvider.notifier).clear();
    if (mounted) showAppSnackBar(context, 'Recent topics cleared');
  }

  void _showAbout() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.page, 0, AppSpacing.page, AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  IntelleKtLogo(size: 48),
                  SizedBox(width: AppSpacing.sm),
                  IntelleKtWordmark(fontSize: 24),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('AI-Powered Curriculum Learning and Teaching Assistant',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'IntelleKt helps engineering students understand Engineering '
                'Mathematics through curriculum-organised topics, practice '
                'quizzes and a guided assistant that favours hints and '
                'reasoning over final answers.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Engineering Project in Community Service (EPICS)\n'
                'VIT Bhopal University',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              Text('Version ${AppConfig.appVersion}',
                  style: theme.textTheme.labelMedium),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final session = ref.watch(currentSessionProvider);
    final levels = ref.watch(gamificationProvider).valueOrNull;
    final themeMode = ref.watch(themeModeProvider);
    final baseUrl = ref.watch(baseUrlProvider);
    final name = session?.fullName;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ResponsiveBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.page, AppSpacing.lg, AppSpacing.page, AppSpacing.xxl),
            children: [
              Text('Profile', style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.lg),

              // Student card
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(Formatters.initials(name),
                          style: theme.textTheme.titleLarge
                              ?.copyWith(color: scheme.onPrimaryContainer)),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name ?? 'Student',
                              style: theme.textTheme.titleLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis),
                          if (session?.email != null)
                            Text(session!.email!,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: scheme.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                          if (levels != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              '${levels.currentLevel} · ${levels.currentXp} XP',
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: scheme.primary),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              const SectionHeader(title: 'Account'),
              SettingsGroup(children: [
                SettingsTile(
                  icon: Icons.badge_outlined,
                  title: 'Student ID',
                  subtitle: session == null ? '—' : '${session.studentId}',
                ),
                SettingsTile(
                  icon: Icons.alternate_email_rounded,
                  title: 'Email',
                  subtitle: session?.email ?? 'Not available',
                ),
              ]),
              const SizedBox(height: AppSpacing.xl),

              const SectionHeader(title: 'Settings'),
              SettingsGroup(children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.palette_outlined,
                              color: scheme.onSurfaceVariant),
                          const SizedBox(width: AppSpacing.md),
                          Text('Theme', style: theme.textTheme.titleSmall),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          style: SegmentedButton.styleFrom(
                            selectedBackgroundColor: scheme.primaryContainer,
                            selectedForegroundColor: scheme.onPrimaryContainer,
                            side: BorderSide(color: scheme.outline),
                          ),
                          segments: const [
                            ButtonSegment(
                                value: ThemeMode.light,
                                icon: Icon(Icons.light_mode_outlined, size: 18),
                                label: Text('Light')),
                            ButtonSegment(
                                value: ThemeMode.dark,
                                icon: Icon(Icons.dark_mode_outlined, size: 18),
                                label: Text('Dark')),
                            ButtonSegment(
                                value: ThemeMode.system,
                                icon: Icon(Icons.settings_suggest_outlined,
                                    size: 18),
                                label: Text('System')),
                          ],
                          selected: {themeMode},
                          onSelectionChanged: (s) =>
                              ref.read(themeModeProvider.notifier).set(s.first),
                        ),
                      ),
                    ],
                  ),
                ),
                SettingsTile(
                  icon: Icons.dns_outlined,
                  title: 'Backend server',
                  subtitle: baseUrl,
                  onTap: () => showBackendUrlSheet(context),
                ),
                SettingsTile(
                  icon: Icons.history_rounded,
                  title: 'Clear recent topics',
                  subtitle: 'Only affects this device',
                  onTap: _clearHistory,
                ),
              ]),
              const SizedBox(height: AppSpacing.xl),

              const SectionHeader(title: 'About'),
              SettingsGroup(children: [
                SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'About IntelleKt',
                  subtitle: 'Version ${AppConfig.appVersion}',
                  onTap: _showAbout,
                ),
                SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Open-source licences',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: AppConfig.appName,
                    applicationVersion: AppConfig.appVersion,
                  ),
                ),
              ]),
              const SizedBox(height: AppSpacing.xl),

              SettingsGroup(children: [
                SettingsTile(
                  icon: Icons.logout_rounded,
                  title: _loggingOut ? 'Logging out…' : 'Log out',
                  destructive: true,
                  trailing: _loggingOut
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const SizedBox.shrink(),
                  onTap: _loggingOut ? null : _logout,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
