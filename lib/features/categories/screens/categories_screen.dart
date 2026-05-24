import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../data/category_data.dart';
import '../data/models/category_model.dart';
import '../providers/category_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncCats = ref.watch(categoriesListProvider);
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: asyncCats.when(
          loading: () => const _LoadingView(),
          error: (error, stack) => _ErrorView(
            onRetry: () => ref.invalidate(categoriesListProvider),
          ),
          data: (categories) => RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            displacement: 60,
            strokeWidth: 2.5,
            onRefresh: () => ref.refresh(categoriesListProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsetsDirectional.only(
                top: AppSpacing.xs,
                bottom: AppSpacing.xxxl,
              ),
              children: [
                // Header drops in from above with a quick, snappy curve.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 0),
                  duration: const Duration(milliseconds: 550),
                  beginOffset: const Offset(0, -0.45),
                  curve: Curves.easeOutCubic,
                  child: _Header(count: categories.length),
                ),
                const SizedBox(height: AppSpacing.base),
                // Search field pops in with an overshoot.
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 140),
                  duration: const Duration(milliseconds: 600),
                  beginOffset: Offset.zero,
                  beginScale: 0.85,
                  curve: Curves.easeOutCubic,
                  scaleCurve: Curves.easeOutBack,
                  child: _SearchPlaceholder(
                    hint: l10n.categoriesSearchHint,
                    onTap: () => context.push(AppRoutes.search),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < categories.length; i++) ...[
                        // Cards alternate sliding in from the start vs. end
                        // edge with a scale pop — feels like a deck fanning out.
                        AnimatedEntrance(
                          delay: Duration(milliseconds: 320 + (i * 80)),
                          duration: const Duration(milliseconds: 650),
                          beginOffset: Offset(i.isEven ? -0.4 : 0.4, 0),
                          beginScale: 0.85,
                          curve: Curves.easeOutCubic,
                          scaleCurve: Curves.easeOutBack,
                          child: _CategoryCard(
                            category: categories[i],
                            paletteIndex: i,
                            onTap: () => context.push(
                              AppRoutes.categoryProfessionalsFor(
                                categories[i].slug,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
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

class _Header extends StatelessWidget {
  final int count;

  const _Header({required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.categoriesScreenTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            l10n.categoriesCount(count),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchPlaceholder extends StatelessWidget {
  final String hint;
  final VoidCallback onTap;

  const _SearchPlaceholder({required this.hint, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 46,
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.base - 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          child: Row(
            children: [
              const Icon(
                LucideIcons.search,
                size: 18,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final int paletteIndex;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.paletteIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final palette =
        kCategoryPalette[paletteIndex % kCategoryPalette.length];
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final languageCode = Localizations.localeOf(context).languageCode;
    final iconUrl = category.iconUrl;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: iconUrl.isEmpty
                  ? Icon(
                      LucideIcons.layoutGrid,
                      size: 24,
                      color: palette.foreground,
                    )
                  : AppNetworkImage(
                      imageUrl: iconUrl,
                      width: 28,
                      height: 28,
                      fit: BoxFit.contain,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name(languageCode),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.categorySubcategoryCount(category.childrenCount),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(
                isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ),
          ],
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
        children: [
          const ShimmerBox(width: 120, height: 24, radius: 8),
          const SizedBox(height: 6),
          const ShimmerBox(width: 80, height: 12, radius: 6),
          const SizedBox(height: AppSpacing.base),
          const ShimmerBox(height: 46, radius: 14),
          const SizedBox(height: AppSpacing.base),
          ...List.generate(
            6,
            (_) => const Padding(
              padding: EdgeInsetsDirectional.only(bottom: 10),
              child: ShimmerBox(height: 80, radius: 18),
            ),
          ),
        ],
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
