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
import '../../professionals/data/models/professional_model.dart';
import '../../professionals/providers/professional_provider.dart';
import '../data/category_data.dart';
import '../data/models/category_model.dart';
import '../providers/category_provider.dart';

class SubcategoryListScreen extends ConsumerStatefulWidget {
  final String categorySlug;

  const SubcategoryListScreen({super.key, required this.categorySlug});

  @override
  ConsumerState<SubcategoryListScreen> createState() =>
      _SubcategoryListScreenState();
}

class _SubcategoryListScreenState extends ConsumerState<SubcategoryListScreen> {
  int _selectedChipIndex = 0;

  @override
  Widget build(BuildContext context) {
    final asyncDetail =
        ref.watch(categoryDetailProvider(widget.categorySlug));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: asyncDetail.when(
          loading: () => const _LoadingView(),
          error: (e, _) => _ErrorView(
            onRetry: () =>
                ref.invalidate(categoryDetailProvider(widget.categorySlug)),
          ),
          data: (detail) => _Body(
            detail: detail,
            selectedChipIndex: _selectedChipIndex,
            onChipSelected: (i) => setState(() => _selectedChipIndex = i),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final CategoryDetail detail;
  final int selectedChipIndex;
  final ValueChanged<int> onChipSelected;

  const _Body({
    required this.detail,
    required this.selectedChipIndex,
    required this.onChipSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final category = detail.category;
    final subcategories = detail.children;

    return Column(
      children: [
        AnimatedEntrance(
          delay: const Duration(milliseconds: 0),
          child: _AppBar(category: category, subcategoryCount: subcategories.length),
        ),
        Expanded(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsetsDirectional.only(
              bottom: AppSpacing.xl,
            ),
            children: [
              const SizedBox(height: AppSpacing.sm),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: _ScopedSearch(
                  hint: l10n.subcategorySearchHint(
                    category.name(languageCode),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: _FilterChips(
                  subcategories: subcategories,
                  selectedIndex: selectedChipIndex,
                  onSelected: onChipSelected,
                ),
              ),
              const SizedBox(height: 14),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 240),
                child: _SectionHead(count: subcategories.length),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < subcategories.length; i++) ...[
                      AnimatedEntrance(
                        delay: Duration(milliseconds: 320 + (i * 50)),
                        child: _SubcategoryCard(
                          parentSlug: category.slug,
                          subcategory: subcategories[i],
                          paletteIndex: i,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedEntrance(
                delay: Duration(
                  milliseconds: 320 + (subcategories.length * 50) + 60,
                ),
                child: _TopRatedPeek(categorySlug: category.slug),
              ),
              const SizedBox(height: AppSpacing.base),
            ],
          ),
        ),
      ],
    );
  }
}

class _AppBar extends StatelessWidget {
  final CategoryModel category;
  final int subcategoryCount;

  const _AppBar({required this.category, required this.subcategoryCount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final palette = kCategoryPalette[category.id % kCategoryPalette.length];
    final languageCode = Localizations.localeOf(context).languageCode;
    final iconUrl = category.iconUrl;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          _BackButton(onTap: () => context.pop()),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name(languageCode),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.categorySubcategoryCount(subcategoryCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: palette.background,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: iconUrl.isEmpty
                ? Icon(
                    LucideIcons.layoutGrid,
                    size: 20,
                    color: palette.foreground,
                  )
                : AppNetworkImage(
                    imageUrl: iconUrl,
                    width: 22,
                    height: 22,
                    fit: BoxFit.contain,
                  ),
          ),
        ],
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Icon(
          isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
          size: 20,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _ScopedSearch extends StatelessWidget {
  final String hint;

  const _ScopedSearch({required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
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
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final List<CategoryModel> subcategories;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _FilterChips({
    required this.subcategories,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final maxChips = subcategories.length > 5 ? 5 : subcategories.length;
    final labels = <String>[
      l10n.commonAll,
      for (var i = 0; i < maxChips; i++) subcategories[i].name(languageCode),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final selected = index == selectedIndex;
          return _ChipPill(
            label: labels[index],
            selected: selected,
            onTap: () => onSelected(index),
          );
        },
      ),
    );
  }
}

class _ChipPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        height: 36,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.divider,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SectionHead extends StatelessWidget {
  final int count;

  const _SectionHead({required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.subcategorySectionTitle,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubcategoryCard extends StatelessWidget {
  final String parentSlug;
  final CategoryModel subcategory;
  final int paletteIndex;

  const _SubcategoryCard({
    required this.parentSlug,
    required this.subcategory,
    required this.paletteIndex,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final palette =
        kCategoryPalette[paletteIndex % kCategoryPalette.length];
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final languageCode = Localizations.localeOf(context).languageCode;
    final iconUrl = subcategory.iconUrl;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(
        AppRoutes.subcategoryDetailFor(parentSlug, subcategory.slug),
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: palette.background,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: iconUrl.isEmpty
                  ? Icon(
                      LucideIcons.layoutGrid,
                      size: 20,
                      color: palette.foreground,
                    )
                  : AppNetworkImage(
                      imageUrl: iconUrl,
                      width: 24,
                      height: 24,
                      fit: BoxFit.contain,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subcategory.name(languageCode),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 1),
                  Row(
                    children: [
                      Text(
                        l10n.subcategoryProsCount(0),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: AppColors.divider,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          l10n.subcategoryNearest('0.0'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8),
              ),
              alignment: Alignment.center,
              child: Icon(
                isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 14,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopRatedPeek extends ConsumerWidget {
  final String categorySlug;

  const _TopRatedPeek({required this.categorySlug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final asyncPros =
        ref.watch(topProfessionalsByCategoryProvider(categorySlug));
    final pros = asyncPros.maybeWhen(
      data: (list) => list,
      orElse: () => const <ProfessionalModel>[],
    );

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.mapPin,
                  size: 14,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  l10n.subcategoryTopRated,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              itemCount: pros.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return _MiniProCard(
                  pro: pros[index],
                  delayMs: 60 + (index * 60),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniProCard extends StatelessWidget {
  final ProfessionalModel pro;
  final int delayMs;

  const _MiniProCard({required this.pro, required this.delayMs});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final avatarColor =
        kCategoryPalette[pro.id % kCategoryPalette.length].foreground;
    return AnimatedEntrance(
      delay: Duration(milliseconds: delayMs),
      beginOffset: const Offset(0.15, 0),
      duration: const Duration(milliseconds: 400),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: avatarColor,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                _initialsFor(pro.user.fullName),
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    pro.user.fullName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.star,
                        size: 10,
                        color: AppColors.star,
                      ),
                      const SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          '${pro.avgRating.toStringAsFixed(1)} · ${pro.specialtyLabel(languageCode)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _initialsFor(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '';
  final parts = trimmed.split(RegExp(r'\s+'));
  final first = parts.first.characters.first;
  if (parts.length == 1) return first.toUpperCase();
  final last = parts.last.characters.first;
  return (first + last).toUpperCase();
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
          const ShimmerBox(width: 140, height: 22, radius: 8),
          const SizedBox(height: 8),
          const ShimmerBox(width: 80, height: 12, radius: 6),
          const SizedBox(height: AppSpacing.base),
          const ShimmerBox(height: 46, radius: 14),
          const SizedBox(height: AppSpacing.base),
          const ShimmerBox(height: 36, radius: 18),
          const SizedBox(height: AppSpacing.base),
          ...List.generate(
            5,
            (_) => const Padding(
              padding: EdgeInsetsDirectional.only(bottom: 10),
              child: ShimmerBox(height: 72, radius: 16),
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
            const Icon(Icons.error_outline,
                size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.base),
            Text(context.l10n.commonError, style: theme.textTheme.titleLarge),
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
