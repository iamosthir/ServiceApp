import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../../notifications/providers/notification_provider.dart';
import '../providers/home_provider.dart';
import '../../skill_showcase/providers/showcase_provider.dart';
import 'widgets/banner_carousel.dart';
import 'widgets/category_grid.dart';
import 'widgets/featured_skills.dart';
import 'widgets/home_search_bar.dart';
import 'widgets/home_top_bar.dart';
import 'widgets/location_chips.dart';
import 'widgets/nearby_professionals.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedAsync = ref.watch(homeFeedProvider);
    final greetingName = ref.watch(homeGreetingNameProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: feedAsync.when(
          loading: () => const _LoadingView(),
          error: (error, stack) => _ErrorView(
            onRetry: () {
              ref.invalidate(homeFeedProvider);
              ref.invalidate(governoratesProvider);
              ref.invalidate(nearbyProfessionalsProvider);
            },
          ),
          data: (feed) => RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            displacement: 60,
            strokeWidth: 2.5,
            onRefresh: () => refreshHome(ref),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.xxxl,
              ),
              children: [
                // Top bar drops in from above with a snappy curve.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 0),
                  duration: const Duration(milliseconds: 550),
                  beginOffset: const Offset(0, -0.45),
                  curve: Curves.easeOutCubic,
                  child: HomeTopBar(
                    userFirstName: greetingName,
                    hasUnreadNotifications:
                        ref.watch(unreadNotificationCountProvider) > 0,
                    onNotificationsTap: () =>
                        context.push(AppRoutes.notifications),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                // Search bar pops in with a slight overshoot.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 140),
                  duration: const Duration(milliseconds: 600),
                  beginOffset: Offset.zero,
                  beginScale: 0.85,
                  curve: Curves.easeOutCubic,
                  scaleCurve: Curves.easeOutBack,
                  child: HomeSearchBar(
                    onTap: () => context.push(AppRoutes.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                if (feed.banners.isNotEmpty) ...[
                  // Banner glides down from above with a longer, cinematic feel.
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 280),
                    duration: const Duration(milliseconds: 850),
                    beginOffset: const Offset(0, -0.35),
                    beginScale: 0.92,
                    curve: Curves.easeOutCubic,
                    child: BannerCarousel(banners: feed.banners),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                // Location chips sweep in from the start edge (auto-flips in RTL).
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 460),
                  duration: const Duration(milliseconds: 600),
                  beginOffset: const Offset(-0.25, 0),
                  curve: Curves.easeOutCubic,
                  child: const LocationChips(baseDelayMs: 460),
                ),
                const SizedBox(height: AppSpacing.xl),
                // Category section header rises gently; tiles pop alternately.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 600),
                  duration: const Duration(milliseconds: 550),
                  beginOffset: const Offset(0, 0.1),
                  curve: Curves.easeOutCubic,
                  child: CategoryGrid(
                    categories: feed.featuredCategories,
                    baseDelayMs: 640,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                // Nearby pros section: cards slide in from the trailing edge.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 820),
                  duration: const Duration(milliseconds: 550),
                  beginOffset: const Offset(0, 0.1),
                  curve: Curves.easeOutCubic,
                  child: const NearbyProfessionals(baseDelayMs: 860),
                ),
                const SizedBox(height: AppSpacing.xl),
                // Featured skills: section fades in last, items pop with scale.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 1000),
                  duration: const Duration(milliseconds: 600),
                  beginOffset: const Offset(0, 0.1),
                  curve: Curves.easeOutCubic,
                  child: ref.watch(featuredShowcasesProvider).when(
                        data: (showcases) => showcases.isEmpty
                            ? const SizedBox.shrink()
                            : FeaturedSkills(
                                showcases: showcases,
                                baseDelayMs: 1040,
                              ),
                        loading: () => const SizedBox.shrink(),
                        error: (_, __) => const SizedBox.shrink(),
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.base,
        ),
        children: const [
          _ShimmerTopBar(),
          SizedBox(height: AppSpacing.base),
          ShimmerBox(height: 50, radius: AppSpacing.radiusMd),
          SizedBox(height: AppSpacing.base),
          ShimmerBox(height: 160, radius: 20),
          SizedBox(height: AppSpacing.xl),
          ShimmerBox(height: 24, width: 140),
          SizedBox(height: AppSpacing.md),
          ShimmerBox(height: 38, radius: 19),
          SizedBox(height: AppSpacing.xl),
          ShimmerBox(height: 24, width: 160),
          SizedBox(height: AppSpacing.md),
          _ShimmerCategoryRow(),
          SizedBox(height: AppSpacing.xl),
          ShimmerBox(height: 24, width: 180),
          SizedBox(height: AppSpacing.md),
          ShimmerBox(height: 200, radius: 20),
        ],
      ),
    );
  }
}

class _ShimmerTopBar extends StatelessWidget {
  const _ShimmerTopBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ShimmerBox(width: 100, height: 12, radius: 6),
              SizedBox(height: 6),
              ShimmerBox(width: 140, height: 22, radius: 6),
            ],
          ),
        ),
        SizedBox(width: 12),
        ShimmerBox(width: 44, height: 44, radius: 14),
        SizedBox(width: 12),
        ShimmerBox(width: 44, height: 44, radius: 14),
      ],
    );
  }
}

class _ShimmerCategoryRow extends StatelessWidget {
  const _ShimmerCategoryRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        4,
        (_) => const Column(
          children: [
            ShimmerBox(width: 60, height: 60, radius: 18),
            SizedBox(height: 8),
            ShimmerBox(width: 48, height: 10, radius: 5),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              context.l10n.commonError,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.base),
            TextButton(
              onPressed: onRetry,
              child: Text(context.l10n.commonRetry),
            ),
          ],
        ),
      ),
    );
  }
}
