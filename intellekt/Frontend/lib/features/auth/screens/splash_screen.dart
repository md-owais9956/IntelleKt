import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../shared/widgets/intellekt_logo.dart';
import '../providers/auth_controller.dart';

/// Launch screen: plays the brand animation while the stored session is
/// restored and validated. The router redirects once auth state is known.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  late final Animation<double> _logoScale = Tween<double>(begin: 0.72, end: 1)
      .animate(CurvedAnimation(
          parent: _controller,
          curve: const Interval(0, 0.55, curve: Curves.easeOutBack)));

  late final Animation<double> _logoFade = CurvedAnimation(
      parent: _controller, curve: const Interval(0, 0.35, curve: Curves.easeOut));

  late final Animation<double> _textFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.8, curve: Curves.easeOut));

  late final Animation<Offset> _textSlide =
      Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
          CurvedAnimation(
              parent: _controller,
              curve: const Interval(0.35, 0.85, curve: Curves.easeOutCubic)));

  late final Animation<double> _loaderFade = CurvedAnimation(
      parent: _controller, curve: const Interval(0.75, 1, curve: Curves.easeIn));

  @override
  void initState() {
    super.initState();
    _controller.forward();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authControllerProvider.notifier).bootstrap();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeTransition(
                opacity: _logoFade,
                child: ScaleTransition(
                  scale: _logoScale,
                  child: const IntelleKtLogo(size: 88),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              FadeTransition(
                opacity: _textFade,
                child: SlideTransition(
                  position: _textSlide,
                  child: Column(
                    children: [
                      const IntelleKtWordmark(fontSize: 34),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Engineering Mathematics, step by step',
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              FadeTransition(
                opacity: _loaderFade,
                child: const SizedBox(
                  width: 120,
                  child: LinearProgressIndicator(minHeight: 3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
