import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../l10n/l10n.dart';
import '../../../skill_showcase/data/models/skill_showcase_model.dart';
import 'section_header.dart';

class FeaturedSkills extends StatelessWidget {
  final List<SkillShowcaseModel> showcases;
  final int baseDelayMs;

  const FeaturedSkills({
    super.key,
    required this.showcases,
    this.baseDelayMs = 0,
  });

  static const List<Color> _accents = [
    AppColors.primary,
    AppColors.accent,
    Color(0xFF3B82F6),
    Color(0xFF8B5CF6),
    Color(0xFF10B981),
    Color(0xFFEC4899),
  ];

  static const List<Color> _backgrounds = [
    Color(0xFFE8F8F0),
    Color(0xFFFFF3E8),
    Color(0xFFE6F1FB),
    Color(0xFFF3E8FF),
    Color(0xFFD1FAE5),
    Color(0xFFFCE7F3),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: context.l10n.homeSectionFeatured,
          onSeeAll: () => context.push(AppRoutes.skillShowcase),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 208,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.screenPadding,
            ),
            itemCount: showcases.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
            itemBuilder: (context, index) {
              final delay = Duration(
                milliseconds: baseDelayMs + (index.clamp(0, 5) * 90),
              );
              return AnimatedEntrance(
                delay: delay,
                duration: const Duration(milliseconds: 700),
                beginOffset: const Offset(0.3, 0.15),
                beginScale: 0.8,
                curve: Curves.easeOutCubic,
                scaleCurve: Curves.easeOutBack,
                child: _SkillCard(
                  data: showcases[index],
                  accent: _accents[index % _accents.length],
                  background: _backgrounds[index % _backgrounds.length],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SkillCard extends StatelessWidget {
  final SkillShowcaseModel data;
  final Color accent;
  final Color background;

  const _SkillCard({
    required this.data,
    required this.accent,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final coverUrl = data.coverImageUrl;
    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 100,
              child: Stack(
                children: [
                  if (coverUrl.isNotEmpty)
                    Positioned.fill(
                      child: AppNetworkImage(
                        imageUrl: coverUrl,
                        fit: BoxFit.cover,
                        errorWidget: Container(
                          width: double.infinity,
                          color: background,
                          alignment: Alignment.center,
                          child: Icon(
                            LucideIcons.image,
                            size: 40,
                            color: accent,
                          ),
                        ),
                      ),
                    )
                  else
                    Container(
                      width: double.infinity,
                      color: background,
                      alignment: Alignment.center,
                      child: Icon(
                        LucideIcons.image,
                        size: 40,
                        color: accent,
                      ),
                    ),
                  if (data.approvalStatus == ShowcaseApprovalStatus.approved)
                    PositionedDirectional(
                      top: 8,
                      start: 8,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          l10n.homeBadgeVerified,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data.title(lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          data.ownerInitial,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          data.ownerName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.star,
                        size: 12,
                        color: AppColors.star,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        data.avgRating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        l10n.homeOrders(data.completedOrders),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: AppColors.textTertiary,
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
