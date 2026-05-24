import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../../favorites/data/favorites_repository.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../../home/data/models/nearby_professional_model.dart';
import '../../professionals/data/models/professional_model.dart';
import '../../professionals/providers/professional_provider.dart';

class ProfessionalDetailScreen extends ConsumerStatefulWidget {
  final String professionalId;

  const ProfessionalDetailScreen({super.key, required this.professionalId});

  @override
  ConsumerState<ProfessionalDetailScreen> createState() =>
      _ProfessionalDetailScreenState();
}

class _ProfessionalDetailScreenState
    extends ConsumerState<ProfessionalDetailScreen> {
  late final _favKey = FavoriteToggleKey(
    type: FavorableType.professionalProfile,
    entityId: int.tryParse(widget.professionalId) ?? 0,
  );

  @override
  Widget build(BuildContext context) {
    final asyncDetail =
        ref.watch(professionalDetailApiProvider(widget.professionalId));
    final favState = ref.watch(favoriteToggleProvider(_favKey));
    final isFavorite = favState.valueOrNull?.isFavorited ?? false;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: asyncDetail.when(
        loading: () => const _LoadingView(),
        error: (e, _) => _ErrorView(
          onRetry: () => ref.invalidate(
            professionalDetailApiProvider(widget.professionalId),
          ),
        ),
        data: (pro) => _Body(
          pro: pro,
          isFavorite: isFavorite,
          onFavoriteToggle: () =>
              ref.read(favoriteToggleProvider(_favKey).notifier).toggle(),
          onRequestService: () => context.push(
            AppRoutes.requestServiceFor(widget.professionalId),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final ProfessionalModel pro;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onRequestService;

  const _Body({
    required this.pro,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onRequestService,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final bio = pro.bio(lang);
    final address = pro.workLocation?.address ?? '';
    final gallery = pro.galleryPreview;
    final reviews = pro.reviewsPreview;
    final hasLocation = pro.workLocation?.latitude != null &&
        pro.workLocation?.longitude != null;

    return Column(
      children: [
        Expanded(
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              AnimatedEntrance(
                delay: Duration.zero,
                child: _HeroHeader(
                  pro: pro,
                  isFavorite: isFavorite,
                  onFavoriteToggle: onFavoriteToggle,
                ),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _SpecializationCard(
                    bio: bio,
                    pro: pro,
                    lang: lang,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _GallerySection(gallery: gallery),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 240),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _ReviewsSection(
                    reviews: reviews,
                    avgRating: pro.avgRating,
                    totalRatings: pro.totalRatings,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              if (hasLocation || address.isNotEmpty)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 320),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: _LocationSection(
                      address: address,
                      distanceKm: pro.distanceKm,
                    ),
                  ),
                ),
              if (hasLocation || address.isNotEmpty)
                const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: const _ContactRow(),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
            ],
          ),
        ),
        AnimatedEntrance(
          delay: const Duration(milliseconds: 480),
          child: _FixedBottomCta(onTap: onRequestService),
        ),
      ],
    );
  }
}

// ─── HERO HEADER ──────────────────────────────────────────────────────────
//
// Layout:
//   Column
//     ├─ SizedBox(220) — gradient + top bar + "available now" pill
//     └─ Transform.translate(y: -56) — profile card pulled up 56px so it
//        visually overlaps the gradient. The Column still allocates the
//        card's full height, so there's natural breathing room after it.

class _HeroHeader extends StatelessWidget {
  final ProfessionalModel pro;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const _HeroHeader({
    required this.pro,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      children: [
        SizedBox(
          height: 220,
          child: _HeroGradient(
            isOnline: pro.user.isOnline || pro.isAvailable,
            isFavorite: isFavorite,
            onFavoriteToggle: onFavoriteToggle,
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -56),
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            child: _ProfileCard(pro: pro, lang: lang),
          ),
        ),
      ],
    );
  }
}

class _HeroGradient extends StatelessWidget {
  final bool isOnline;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;

  const _HeroGradient({
    required this.isOnline,
    required this.isFavorite,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final l10n = context.l10n;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.6, 1.0],
                colors: [
                  AppColors.primaryDark,
                  AppColors.primary,
                  Color(0xFF2DD4A0),
                ],
              ),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: const [
                PositionedDirectional(
                  top: -40,
                  end: -30,
                  child: _DecoCircle(size: 180, opacity: 0.06),
                ),
                PositionedDirectional(
                  bottom: -50,
                  start: -20,
                  child: _DecoCircle(size: 140, opacity: 0.04),
                ),
                Positioned(
                  top: 20,
                  left: 140,
                  child: _DecoCircle(size: 60, opacity: 0.03),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 0),
              child: Row(
                children: [
                  _OverlayIconButton(
                    icon: isRtl
                        ? LucideIcons.chevronRight
                        : LucideIcons.chevronLeft,
                    onTap: () {
                      if (context.canPop()) context.pop();
                    },
                  ),
                  const Spacer(),
                  _OverlayIconButton(
                    icon: LucideIcons.share2,
                    onTap: () {},
                  ),
                  const SizedBox(width: 10),
                  _OverlayIconButton(
                    icon: isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    iconColor: isFavorite ? AppColors.error : Colors.white,
                    onTap: onFavoriteToggle,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isOnline)
          PositionedDirectional(
            top: 180 - 56 - 14,
            start: AppSpacing.screenPadding,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.success,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.success.withValues(alpha: 0.9),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.proDetailAvailableNow,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _DecoCircle extends StatelessWidget {
  final double size;
  final double opacity;

  const _DecoCircle({required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _OverlayIconButton({
    required this.icon,
    this.iconColor = Colors.white,
    required this.onTap,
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

// ─── PROFILE CARD ────────────────────────────────────────────────────────

class _ProfileCard extends StatelessWidget {
  final ProfessionalModel pro;
  final String lang;

  const _ProfileCard({required this.pro, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final avatarUrl = pro.user.avatarUrl;
    final address = pro.workLocation?.address ?? '';
    final distanceKm = pro.distanceKm;
    final experienceYears = pro.experienceYears ?? 0;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Transform.translate(
                offset: const Offset(0, -36),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
                    ),
                    border: Border.all(
                      color: isDark ? AppColors.dSurface : AppColors.surface,
                      width: 3,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 16,
                        offset: Offset(0, 4),
                      ),
                    ],
                    image: avatarUrl.isNotEmpty
                        ? DecorationImage(
                            image: AppCachedImageProvider(avatarUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: avatarUrl.isEmpty
                      ? Text(
                          _initials(pro.user.fullName),
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: const Color(0xFF0284C7),
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pro.user.fullName,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pro.specialtyLabel(lang),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (address.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              LucideIcons.mapPin,
                              size: 14,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                address,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 12,
                                  color: AppColors.textTertiary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            height: 1,
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            children: [
              _StatItem(
                valueBuilder: (ts) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.star,
                      size: 18,
                      color: AppColors.star,
                    ),
                    const SizedBox(width: 4),
                    Text(pro.avgRating.toStringAsFixed(1), style: ts),
                  ],
                ),
                label: l10n.proDetailStatReviewsCount(pro.totalRatings),
              ),
              _StatDivider(),
              _StatItem(
                valueBuilder: (ts) => Text(
                  pro.completedOrders.toString(),
                  style: ts,
                ),
                label: l10n.proDetailStatOrdersDone,
              ),
              if (distanceKm != null) ...[
                _StatDivider(),
                _StatItem(
                  valueBuilder: (ts) => Text(
                    distanceKm.toStringAsFixed(1),
                    style: ts,
                  ),
                  label: l10n.proDetailStatKmAway,
                ),
              ],
              _StatDivider(),
              _StatItem(
                valueBuilder: (ts) => Text(
                  experienceYears.toString(),
                  style: ts,
                ),
                label: l10n.proDetailStatYearsExp,
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _initials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    final first = parts.isNotEmpty && parts.first.isNotEmpty
        ? parts.first[0]
        : '';
    final last = parts.length > 1 && parts.last.isNotEmpty
        ? parts.last[0]
        : '';
    final text = (first + last).toUpperCase();
    return text.isEmpty ? '?' : text;
  }
}

class _StatItem extends StatelessWidget {
  final Widget Function(TextStyle? valueStyle) valueBuilder;
  final String label;

  const _StatItem({required this.valueBuilder, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueStyle = theme.textTheme.headlineMedium?.copyWith(
      fontSize: 20,
      fontWeight: FontWeight.w700,
    );
    return Expanded(
      child: Column(
        children: [
          valueBuilder(valueStyle),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 1,
      height: 36,
      color: isDark ? AppColors.dDivider : AppColors.divider,
    );
  }
}

// ─── SPECIALIZATION ──────────────────────────────────────────────────────

class _SpecializationCard extends StatelessWidget {
  final String? bio;
  final ProfessionalModel pro;
  final String lang;

  const _SpecializationCard({
    required this.bio,
    required this.pro,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    final tags = <String>[];
    if (pro.isAvailable) tags.add(l10n.proDetailTagAvailable);
    if (pro.isMobile) tags.add(l10n.proDetailTagMobile);
    final years = pro.experienceYears;
    if (years != null && years > 0) {
      tags.add(l10n.proDetailTagExperience(years));
    }
    final subcategory = pro.subcategory?.name(lang);
    if (subcategory != null && subcategory.isNotEmpty) tags.add(subcategory);
    final specialization = pro.specialization(lang);
    if (specialization != null && specialization.isNotEmpty) {
      tags.add(specialization);
    }

    final bioText = bio?.trim().isNotEmpty == true
        ? bio!.trim()
        : l10n.proDetailNoBio;

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.proDetailSpecialization,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            bioText,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.base),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tags
                  .map((label) => Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── GALLERY ─────────────────────────────────────────────────────────────

class _GallerySection extends StatelessWidget {
  final List<String> gallery;

  const _GallerySection({required this.gallery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasImages = gallery.isNotEmpty;
    final extra = gallery.length > 5 ? gallery.length - 5 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.proDetailGallerySection,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (hasImages)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Text(
                  l10n.proDetailViewAll,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (!hasImages)
          _EmptyTile(
            icon: LucideIcons.imageOff,
            message: l10n.proDetailNoGallery,
          )
        else
          SizedBox(
            height: 180,
            child: _GalleryGrid(
              urls: gallery,
              extraOverlay: extra > 0 ? l10n.proDetailGalleryMore(extra) : null,
            ),
          ),
      ],
    );
  }
}

class _GalleryGrid extends StatelessWidget {
  final List<String> urls;
  final String? extraOverlay;

  const _GalleryGrid({required this.urls, this.extraOverlay});

  @override
  Widget build(BuildContext context) {
    final primary = urls.isNotEmpty ? urls[0] : '';
    final topRight = urls.length > 1 ? urls[1] : '';
    final bottomRight = urls.length > 2 ? urls[2] : '';
    final topFar = urls.length > 3 ? urls[3] : '';
    final bottomFar = urls.length > 4 ? urls[4] : '';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: _GalleryTile(url: primary)),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Expanded(child: _GalleryTile(url: topRight)),
              const SizedBox(height: 8),
              Expanded(child: _GalleryTile(url: bottomRight)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Expanded(child: _GalleryTile(url: topFar)),
              const SizedBox(height: 8),
              Expanded(
                child: _GalleryTile(
                  url: bottomFar,
                  overlayText: extraOverlay,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GalleryTile extends StatelessWidget {
  final String url;
  final String? overlayText;

  const _GalleryTile({required this.url, this.overlayText});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (url.isNotEmpty)
            AppNetworkImage(imageUrl: url, fit: BoxFit.cover)
          else
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
                ),
              ),
              child: Center(
                child: Icon(
                  LucideIcons.image,
                  size: 28,
                  color: Color(0xFF0284C7),
                ),
              ),
            ),
          if (overlayText != null)
            DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.35),
              ),
              child: Center(
                child: Text(
                  overlayText!,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ─── REVIEWS ─────────────────────────────────────────────────────────────

class _ReviewsSection extends StatelessWidget {
  final List<ReviewPreview> reviews;
  final double avgRating;
  final int totalRatings;

  const _ReviewsSection({
    required this.reviews,
    required this.avgRating,
    required this.totalRatings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasReviews = reviews.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.proDetailReviewsSection,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (totalRatings > 0)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {},
                child: Text(
                  l10n.proDetailReviewsSeeAll(totalRatings),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.base),
        if (totalRatings > 0) ...[
          _RatingSummaryBar(rating: avgRating, total: totalRatings),
          const SizedBox(height: AppSpacing.base),
        ],
        if (!hasReviews)
          _EmptyTile(
            icon: LucideIcons.messageSquare,
            message: l10n.proDetailNoReviews,
          )
        else
          for (int i = 0; i < reviews.length; i++) ...[
            _ReviewCard(review: reviews[i]),
            if (i != reviews.length - 1) const SizedBox(height: 10),
          ],
      ],
    );
  }
}

class _RatingSummaryBar extends StatelessWidget {
  final double rating;
  final int total;

  const _RatingSummaryBar({required this.rating, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                rating.toStringAsFixed(1),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  height: 1,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(5, (i) {
                  final filled = rating.round() > i;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 2),
                    child: Icon(
                      LucideIcons.star,
                      size: 12,
                      color: filled ? AppColors.star : AppColors.divider,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.proDetailStatReviewsCount(total),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: AppColors.primaryDark.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RatingBar(label: '5', fill: 0.78, color: AppColors.primary),
                SizedBox(height: 3),
                _RatingBar(label: '4', fill: 0.15, color: AppColors.primary),
                SizedBox(height: 3),
                _RatingBar(label: '3', fill: 0.05, color: AppColors.warning),
                SizedBox(height: 3),
                _RatingBar(label: '2', fill: 0.02, color: AppColors.error),
                SizedBox(height: 3),
                _RatingBar(label: '1', fill: 0.00, color: AppColors.error),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RatingBar extends StatelessWidget {
  final String label;
  final double fill;
  final Color color;

  const _RatingBar({
    required this.label,
    required this.fill,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 12,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textTertiary,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: fill.clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ReviewPreview review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final reviewer = review.reviewer;
    final reviewerName = reviewer?.fullName ?? '—';
    final avatarUrl = reviewer?.avatarUrl ?? '';
    final relative = _relativeDate(review.createdAt, context);

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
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
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                  image: avatarUrl.isNotEmpty
                      ? DecorationImage(
                          image: AppCachedImageProvider(avatarUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: avatarUrl.isEmpty
                    ? Text(
                        _initials(reviewerName),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reviewerName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (relative != null)
                      Text(
                        relative,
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
                children: List<Widget>.generate(5, (i) {
                  final filled = review.rating > i;
                  return Padding(
                    padding: const EdgeInsetsDirectional.only(end: 2),
                    child: Icon(
                      LucideIcons.star,
                      size: 13,
                      color: filled ? AppColors.star : AppColors.divider,
                    ),
                  );
                }),
              ),
            ],
          ),
          if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              review.comment!.trim(),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.isNotEmpty && parts.first.isNotEmpty
        ? parts.first[0]
        : '';
    final last = parts.length > 1 && parts.last.isNotEmpty
        ? parts.last[0]
        : '';
    final text = (first + last).toUpperCase();
    return text.isEmpty ? '?' : text;
  }

  String? _relativeDate(DateTime? date, BuildContext context) {
    if (date == null) return null;
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.yMMMd(locale).format(date.toLocal());
  }
}

// ─── LOCATION ────────────────────────────────────────────────────────────

class _LocationSection extends StatelessWidget {
  final String address;
  final double? distanceKm;

  const _LocationSection({required this.address, required this.distanceKm});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.proDetailLocationSection,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const _MapPreview(),
        const SizedBox(height: 10),
        Row(
          children: [
            const Icon(
              LucideIcons.mapPin,
              size: 14,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                distanceKm != null
                    ? l10n.proDetailDistanceFromYou(
                        address,
                        distanceKm!.toStringAsFixed(1),
                      )
                    : address,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MapPreview extends StatelessWidget {
  const _MapPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 160,
        child: Stack(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  stops: [0.0, 0.4, 1.0],
                  colors: [
                    Color(0xFFE0F2FE),
                    Color(0xFFBAE6FD),
                    Color(0xFF7DD3FC),
                  ],
                ),
              ),
              child: SizedBox.expand(),
            ),
            Positioned.fill(
              child: CustomPaint(painter: _MapGridPainter()),
            ),
            const Center(child: _MapPin()),
            PositionedDirectional(
              bottom: 12,
              end: 12,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1F000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.navigation,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      l10n.proDetailOpenMaps,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.15)
      ..strokeWidth = 0.5;
    for (var y = 40.0; y < size.height; y += 40) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var x = 87.0; x < size.width; x += 87) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    final road = Paint()..color = Colors.white.withValues(alpha: 0.4);
    canvas.save();
    canvas.translate(size.width / 2, 68);
    canvas.rotate(-0.14);
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: size.width + 80, height: 16),
      road,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MapPin extends StatelessWidget {
  const _MapPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -0.785,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: 0.785,
              child: const Icon(
                LucideIcons.user,
                size: 18,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.3),
            shape: BoxShape.circle,
          ),
        ),
      ],
    );
  }
}

// ─── CONTACT ROW ─────────────────────────────────────────────────────────

class _ContactRow extends StatelessWidget {
  const _ContactRow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _ContactTile(
            icon: LucideIcons.phone,
            iconBg: AppColors.primaryLight,
            iconColor: AppColors.primary,
            label: l10n.proDetailCall,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ContactTile(
            icon: LucideIcons.messageCircle,
            iconBg: const Color(0xFFDCFCE7),
            iconColor: const Color(0xFF25D366),
            label: l10n.proDetailWhatsApp,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ContactTile(
            icon: LucideIcons.messageSquare,
            iconBg: AppColors.info.withValues(alpha: 0.1),
            iconColor: AppColors.info,
            label: l10n.proDetailChat,
          ),
        ),
      ],
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;

  const _ContactTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 22, color: iconColor),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── FIXED BOTTOM CTA ────────────────────────────────────────────────────

class _FixedBottomCta extends StatelessWidget {
  final VoidCallback onTap;

  const _FixedBottomCta({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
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
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.3),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(LucideIcons.plus, size: 20, color: Colors.white),
                const SizedBox(width: 10),
                Text(
                  l10n.proDetailRequestCta,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                    color: Colors.white,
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

// ─── EMPTY TILE ──────────────────────────────────────────────────────────

class _EmptyTile extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyTile({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 28, color: AppColors.textTertiary),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── LOADING / ERROR ─────────────────────────────────────────────────────

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AppShimmer(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenPadding,
            AppSpacing.base,
            AppSpacing.screenPadding,
            AppSpacing.base,
          ),
          children: const [
            ShimmerBox(height: 220, radius: 24),
            SizedBox(height: AppSpacing.base),
            ShimmerBox(height: 120, radius: 24),
            SizedBox(height: AppSpacing.base),
            ShimmerBox(height: 180, radius: 24),
            SizedBox(height: AppSpacing.base),
            ShimmerBox(height: 160, radius: 24),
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
    final l10n = context.l10n;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.alertCircle,
                size: 48,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: AppSpacing.base),
              Text(
                l10n.commonError,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.base),
              TextButton(
                onPressed: onRetry,
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
