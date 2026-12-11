import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/config/app_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../data/services/system_api.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_dialogs.dart';
import '../../../shared/widgets/app_text_field.dart';

/// Lets the student point the app at a different backend (e.g. a new ngrok
/// URL from Colab) and test it with `GET /health` before saving.
Future<void> showBackendUrlSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => const _BackendUrlSheet(),
  );
}

class _BackendUrlSheet extends ConsumerStatefulWidget {
  const _BackendUrlSheet();

  @override
  ConsumerState<_BackendUrlSheet> createState() => _BackendUrlSheetState();
}

class _BackendUrlSheetState extends ConsumerState<_BackendUrlSheet> {
  late final TextEditingController _controller =
      TextEditingController(text: ref.read(baseUrlProvider));
  final _formKey = GlobalKey<FormState>();

  bool _testing = false;
  String? _testMessage;
  bool? _testOk;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a URL';
    if (!AppConfig.isValidBaseUrl(value)) {
      return 'Use a full URL, e.g. http://10.0.2.2:8000';
    }
    return null;
  }

  Future<void> _test() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _testing = true;
      _testMessage = null;
      _testOk = null;
    });
    try {
      final health = await SystemApi.checkHealth(_controller.text);
      setState(() {
        _testOk = health.isHealthy;
        _testMessage = health.isHealthy
            ? 'Connected · database ${health.database}'
            : 'Server responded with status "${health.status}"';
      });
    } on AppException catch (e) {
      setState(() {
        _testOk = false;
        _testMessage = e.message;
      });
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(baseUrlProvider.notifier).setOverride(_controller.text);
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppSnackBar(context, 'Backend address saved');
  }

  Future<void> _reset() async {
    await ref.read(baseUrlProvider.notifier).setOverride(null);
    if (!mounted) return;
    Navigator.of(context).pop();
    showAppSnackBar(context, 'Backend address reset to default');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.page, 0, AppSpacing.page, AppSpacing.lg + viewInsets),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Backend server', style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Android emulator → http://10.0.2.2:<port>. Physical phone → '
              'your computer\'s LAN IP or the ngrok https URL printed by the '
              'backend notebook.',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Base URL',
              controller: _controller,
              hint: AppConfig.fallbackBaseUrl,
              keyboardType: TextInputType.url,
              prefixIcon: Icons.link_rounded,
              validator: _validate,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('Default: ${AppConfig.defaultBaseUrl}',
                style: theme.textTheme.bodySmall),
            if (_testMessage != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    _testOk == true
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    size: 18,
                    color:
                        _testOk == true ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(_testMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: _testOk == true
                                ? AppColors.success
                                : AppColors.error)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Test',
                    icon: Icons.network_check_rounded,
                    isLoading: _testing,
                    onPressed: _test,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryButton(label: 'Save', onPressed: _save),
                ),
              ],
            ),
            if (ref.read(baseUrlProvider.notifier).isOverridden) ...[
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton(
                  onPressed: _reset,
                  child: const Text('Reset to default'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
