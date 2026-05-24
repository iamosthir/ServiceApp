import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../favorites/data/favorites_repository.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../data/models/skill_showcase_model.dart';
import '../providers/showcase_provider.dart';

class SkillShowcaseDetailScreen extends ConsumerWidget {
  final String skillId;

  const SkillShowcaseDetailScreen({super.key, required this.skillId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final detailAsync = ref.watch(showcaseDetailProvider(skillId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: detailAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: () =>
                    ref.invalidate(showcaseDetailProvider(skillId)),
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
        data: (showcase) {
          final favKey = FavoriteToggleKey(
            type: FavorableType.skillShowcase,
            entityId: showcase.id,
          );
          final favState = ref.watch(favoriteToggleProvider(favKey));
          final isFavorite = favState.valueOrNull?.isFavorited ?? false;

          return _DetailBody(
            showcase: showcase,
            isFavorite: isFavorite,
            onFavoriteToggle: () =>
                ref.read(favoriteToggleProvider(favKey).notifier).toggle(),
          );
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final SkillShowcaseModel showcase;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const _DetailBody({
    required this.showcase,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              AnimatedEntrance(
                delay: Duration.zero,
                child: _HeroImage(
                  showcase: showcase,
                  isFavorite: isFavorite,
                  onFavoriteToggle: onFavoriteToggle,
                ),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    AppSpacing.lg,
                    AppSpacing.screenPadding,
                    0,
                  ),
                  child: _TitleBlock(
                    category: showcase.category?.name(lang) ?? '',
                    title: showcase.title(lang),
                    rating: showcase.avgRating,
                    reviewsCount: showcase.totalRatings,
                    ordersCount: showcase.completedOrders,
                  ),
                ),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    AppSpacing.base,
                    AppSpacing.screenPadding,
                    0,
                  ),
                  child: _DescriptionBlock(
                    title: l10n.skillAboutSection,
                    body: showcase.description(lang) ?? '',
                  ),
                ),
              ),
              if (showcase.technicalDetails != null &&
                  showcase.technicalDetails!.isNotEmpty)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 240),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      AppSpacing.base,
                      AppSpacing.screenPadding,
                      0,
                    ),
                    child: _DescriptionBlock(
                      title: l10n.skillWhatsIncluded,
                      body: showcase.technicalDetails!,
                    ),
                  ),
                ),
              if (showcase.user != null)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 320),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      AppSpacing.base,
                      AppSpacing.screenPadding,
                      0,
                    ),
                    child: _CreatorCard(
                      title: l10n.skillCreatedBy,
                      name: showcase.ownerName,
                      rating: showcase.avgRating,
                      initial: showcase.ownerInitial,
                      avatarUrl: showcase.user?.avatarUrl ?? '',
                    ),
                  ),
                ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    AppSpacing.base,
                    AppSpacing.screenPadding,
                    AppSpacing.base,
                  ),
                  child: _ReviewsBlock(
                    title: l10n.skillReviewsSection,
                    seeAll: l10n.skillSeeAll,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedEntrance(
          delay: const Duration(milliseconds: 480),
          child: _FixedBottom(label: l10n.skillRequestCta),
        ),
      ],
    );
  }
}

// ─── HERO ────────────────────────────────────────────────────────────────

class _HeroImage extends StatefulWidget {
  final SkillShowcaseModel showcase;
  final bool isFavorite;
  final VoidCallback? onFavoriteToggle;

  const _HeroImage({
    required this.showcase,
    this.isFavorite = false,
    this.onFavoriteToggle,
  });

  @override
  State<_HeroImage> createState() => _HeroImageState();
}

class _HeroImageState extends State<_HeroImage> {
  late final PageController _pageController;
  int _currentPage = 0;

  List<String> get _urls => widget.showcase.galleryUrls;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final hasImages = _urls.isNotEmpty;

    return SizedBox(
      height: 280,
      child: Stack(
        children: [
          if (hasImages)
            PageView.builder(
              controller: _pageController,
              itemCount: _urls.length,
              onPageChanged: (i) => setState(() => _currentPage = i),
              itemBuilder: (_, i) => AppNetworkImage(
                imageUrl: _urls[i],
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            )
          else
            const _FallbackGradient(),
          PositionedDirectional(
            top: -30,
            end: -20,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -40,
            start: -10,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.04),
              ),
            ),
          ),
          if (!hasImages)
            const Center(
              child: Icon(
                LucideIcons.image,
                size: 64,
                color: Color(0x66FFFFFF),
              ),
            ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 0),
              child: Row(
                children: [
                  _OverlayBtn(
                    icon: isRtl
                        ? LucideIcons.chevronRight
                        : LucideIcons.chevronLeft,
                    onTap: () {
                      if (context.canPop()) context.pop();
                    },
                  ),
                  const Spacer(),
                  const _OverlayBtn(icon: LucideIcons.share2),
                  const SizedBox(width: 10),
                  _OverlayBtn(
                    icon: widget.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    iconColor: widget.isFavorite
                        ? AppColors.error
                        : Colors.white,
                    onTap: widget.onFavoriteToggle,
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 14,
            start: 0,
            end: 0,
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (int i = 0;
                      i < (hasImages ? _urls.length : 4);
                      i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Container(
                      width: i == _currentPage ? 20 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _currentPage
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FallbackGradient extends StatelessWidget {
  const _FallbackGradient();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          stops: [0.0, 0.4, 0.8, 1.0],
          colors: [
            Color(0xFFF3E8FF),
            Color(0xFFC4B5FD),
            Color(0xFF8B5CF6),
            Color(0xFF6D28D9),
          ],
        ),
      ),
      child: SizedBox.expand(),
    );
  }
}

class _OverlayBtn extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback? onTap;

  const _OverlayBtn({
    required this.icon,
    this.iconColor = Colors.white,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.2),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22, color: iconColor),
      ),
    );
  }
}

// ─── TITLE ───────────────────────────────────────────────────────────────

class _TitleBlock extends StatelessWidget {
  final String category;
  final String title;
  final double rating;
  final int reviewsCount;
  final int ordersCount;

  const _TitleBlock({
    required this.category,
    required this.title,
    required this.rating,
    required this.reviewsCount,
    required this.ordersCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (category.isNotEmpty)
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              category,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF7C3AED),
              ),
            ),
          ),
        if (category.isNotEmpty) const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.displaySmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Icon(LucideIcons.star, size: 16, color: AppColors.star),
            const SizedBox(width: 4),
            Text(
              rating.toStringAsFixed(1),
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              l10n.skillReviewsCount(reviewsCount),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '·',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              l10n.skillOrdersCompleted(ordersCount),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DescriptionBlock extends StatelessWidget {
  final String title;
  final String body;

  const _DescriptionBlock({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.7,
          ),
        ),
      ],
    );
  }
}

class _CreatorCard extends StatelessWidget {
  final String title;
  final String name;
  final double rating;
  final String initial;
  final String avatarUrl;

  const _CreatorCard({
    required this.title,
    required this.name,
    required this.rating,
    required this.initial,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsetsDirectional.all(AppSpacing.base),
          decoration: BoxDecoration(
            color: isDark ? AppColors.dSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 12,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [Color(0xFFF3E8FF), Color(0xFFC4B5FD)],
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: avatarUrl.isNotEmpty
                    ? AppNetworkImage(
                        imageUrl: avatarUrl,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      )
                    : Center(
                        child: Text(
                          initial,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF7C3AED),
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.star,
                          size: 12,
                          color: AppColors.star,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 20,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReviewsBlock extends StatelessWidget {
  final String title;
  final String seeAll;

  const _ReviewsBlock({required this.title, required this.seeAll});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              seeAll,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsetsDirectional.all(14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.dSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F000000),
                blurRadius: 12,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.accentLight,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'S',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Row(
                      children: [
                        Text(
                          'Sara M.',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '3 days ago',
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List<Widget>.generate(
                      5,
                      (_) => const Padding(
                        padding: EdgeInsetsDirectional.only(end: 1),
                        child: Icon(
                          LucideIcons.star,
                          size: 11,
                          color: AppColors.star,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Beautiful calligraphy for our wedding. Layla was so creative and delivered ahead of schedule!',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FixedBottom extends StatelessWidget {
  final String label;

  const _FixedBottom({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.messageSquare,
                size: 22,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Container(
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(26),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.3,
                      color: Colors.white,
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
