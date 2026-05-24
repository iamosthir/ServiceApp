import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../l10n/l10n.dart';
import '../../data/models/nearby_professional_model.dart';
import '../../providers/home_provider.dart';
import 'section_header.dart';

const List<Color> _kAvatarColors = [
  AppColors.primary,
  Color(0xFF3B82F6),
  AppColors.accent,
  Color(0xFF8B5CF6),
  Color(0xFF059669),
  Color(0xFFEF4444),
];

class NearbyProfessionals extends ConsumerWidget {
  final int baseDelayMs;

  const NearbyProfessionals({
    super.key,
    this.baseDelayMs = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(nearbyProfessionalsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: context.l10n.homeSectionNearby,
          onSeeAll: () => context.push(AppRoutes.professionals),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 216,
          child: async.when(
            loading: () => const _NearbyShimmer(),
            error: (_, _) => _NearbyError(
              onRetry: () => ref.invalidate(nearbyProfessionalsProvider),
            ),
            data: (professionals) {
              if (professionals.isEmpty) {
                return const _NearbyEmpty();
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                itemCount: professionals.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.md),
                itemBuilder: (context, index) {
                  final delay = Duration(
                    milliseconds: baseDelayMs + (index.clamp(0, 5) * 90),
                  );
                  return AnimatedEntrance(
                    delay: delay,
                    duration: const Duration(milliseconds: 650),
                    beginOffset: const Offset(0.35, 0),
                    beginScale: 0.85,
                    curve: Curves.easeOutCubic,
                    scaleCurve: Curves.easeOutBack,
                    child: _ProfessionalCard(
                      data: professionals[index],
                      colorSeed: index,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  final NearbyProfessionalModel data;
  final int colorSeed;

  const _ProfessionalCard({required this.data, required this.colorSeed});

  String _initials() {
    final parts = data.user.fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    final first = parts.first.characters.first;
    final last = parts.length > 1
        ? parts.last.replaceAll('.', '').characters.first
        : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final avatarBg = _kAvatarColors[colorSeed % _kAvatarColors.length];
    final avatarUrl = data.user.avatarUrl;
    final specialtyLabel = data.specialtyLabel(languageCode);
    final distance = data.distanceKm ?? 0;

    return Container(
      width: 180,
      padding: const EdgeInsetsDirectional.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: avatarBg,
              shape: BoxShape.circle,
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: avatarUrl.isEmpty
                ? Text(
                    _initials(),
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : AppNetworkImage(
                    imageUrl: avatarUrl,
                    fit: BoxFit.cover,
                    width: 56,
                    height: 56,
                    errorWidget: Center(
                      child: Text(
                        _initials(),
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(
              AppRoutes.professionalDetailFor(data.id.toString()),
            ),
            child: Text(
              data.user.fullName,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            specialtyLabel,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                LucideIcons.star,
                size: 14,
                color: AppColors.star,
              ),
              const SizedBox(width: 3),
              Text(
                data.avgRating.toStringAsFixed(1),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              const Icon(
                LucideIcons.mapPin,
                size: 12,
                color: AppColors.primary,
              ),
              const SizedBox(width: 3),
              Text(
                l10n.homeDistanceKm(distance.toStringAsFixed(1)),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.homeOrders(data.completedOrders),
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push(
              AppRoutes.requestServiceFor(data.id.toString()),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 34,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.plus,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        l10n.homeActionRequest,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyShimmer extends StatelessWidget {
  const _NearbyShimmer();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.md),
        itemBuilder: (_, _) => const ShimmerBox(
          width: 180,
          height: 216,
          radius: 20,
        ),
      ),
    );
  }
}

class _NearbyEmpty extends StatelessWidget {
  const _NearbyEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              LucideIcons.mapPin,
              size: 28,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              context.l10n.commonEmpty,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbyError extends StatelessWidget {
  final VoidCallback onRetry;
  const _NearbyError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.commonError,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: onRetry,
            behavior: HitTestBehavior.opaque,
            child: Text(
              context.l10n.commonRetry,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
