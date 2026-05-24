import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/providers/app_settings_provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _current = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() => _current = index);
  }

  Future<void> _finish() async {
    await ref.read(appSettingsProvider.notifier).markOnboardingSeen();
    if (!mounted) return;
    context.go(AppRoutes.login);
  }

  void _goNext() {
    if (_current == _pages(context).length - 1) {
      _finish();
      return;
    }
    _pageController.nextPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  void _goBack() {
    _pageController.previousPage(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  List<_OnboardingPageData> _pages(BuildContext context) {
    final l10n = context.l10n;
    return [
      _OnboardingPageData(
        title: l10n.onboarding1Title,
        body: l10n.onboarding1Body,
        icon: LucideIcons.mapPin,
        gradient: const [Color(0xFFE8F8F0), Color(0xFFD0F0E0)],
        accent: AppColors.primary,
      ),
      _OnboardingPageData(
        title: l10n.onboarding2Title,
        body: l10n.onboarding2Body,
        icon: LucideIcons.clipboardCheck,
        gradient: const [Color(0xFFFFF3E8), Color(0xFFFFE8D0)],
        accent: AppColors.accent,
      ),
      _OnboardingPageData(
        title: l10n.onboarding3Title,
        body: l10n.onboarding3Body,
        icon: LucideIcons.navigation,
        gradient: const [Color(0xFFE8F1FB), Color(0xFFD0E3F5)],
        accent: AppColors.info,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pages = _pages(context);
    final isLast = _current == pages.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const BouncingScrollPhysics(),
                    itemCount: pages.length,
                    onPageChanged: _onPageChanged,
                    itemBuilder: (context, index) {
                      return AnimatedBuilder(
                        animation: _pageController,
                        builder: (context, child) {
                          double delta = 0;
                          if (_pageController.position.haveDimensions) {
                            delta = (_pageController.page ?? 0) - index;
                          }
                          final scale = (1 - (delta.abs() * 0.08))
                              .clamp(0.92, 1.0);
                          return Transform.scale(
                            scale: scale,
                            child: child,
                          );
                        },
                        child: _OnboardingPage(data: pages[index], index: index),
                      );
                    },
                  ),
                ),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 240),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: AppSpacing.screenPadding,
                      end: AppSpacing.screenPadding,
                      top: AppSpacing.xl,
                      bottom: AppSpacing.huge,
                    ),
                    child: Column(
                      children: [
                        _DotIndicator(
                          count: pages.length,
                          current: _current,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Row(
                          children: [
                            if (_current > 0) ...[
                              _CircleBackButton(onTap: _goBack),
                              const SizedBox(width: AppSpacing.md),
                            ],
                            Expanded(
                              child: AppButton.primary(
                                label: isLast
                                    ? l10n.authGetStarted
                                    : l10n.commonNext,
                                trailingIcon: Directionality.of(context) ==
                                        TextDirection.rtl
                                    ? LucideIcons.chevronLeft
                                    : LucideIcons.chevronRight,
                                onPressed: _goNext,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.base,
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 0),
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    l10n.commonSkip,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPageData {
  final String title;
  final String body;
  final IconData icon;
  final List<Color> gradient;
  final Color accent;

  const _OnboardingPageData({
    required this.title,
    required this.body,
    required this.icon,
    required this.gradient,
    required this.accent,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingPageData data;
  final int index;

  const _OnboardingPage({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedEntrance(
            delay: const Duration(milliseconds: 80),
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: data.gradient,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                data.icon,
                size: 96,
                color: data.accent,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxxl),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 160),
            child: Text(
              data.title,
              textAlign: TextAlign.center,
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 240),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                data.body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DotIndicator extends StatelessWidget {
  final int count;
  final int current;

  const _DotIndicator({required this.count, required this.current});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final isActive = i == current;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          width: isActive ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : AppColors.divider,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _CircleBackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _CircleBackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surface,
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Icon(
          isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
          size: 20,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
