import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../l10n/l10n.dart';
import '../../../shell/main_shell.dart';
import '../../data/models/category_model.dart';
import 'section_header.dart';

class _TilePalette {
  final Color background;
  final Color foreground;
  const _TilePalette(this.background, this.foreground);
}

const List<_TilePalette> _kTilePalettes = [
  _TilePalette(Color(0xFFE8F8F0), AppColors.primary),
  _TilePalette(Color(0xFFFFF3E8), AppColors.accent),
  _TilePalette(Color(0xFFFEF2F2), Color(0xFFEF4444)),
  _TilePalette(Color(0xFFE6F1FB), Color(0xFF3B82F6)),
  _TilePalette(Color(0xFFF3E8FF), Color(0xFF8B5CF6)),
  _TilePalette(Color(0xFFFFF7ED), Color(0xFFD97706)),
  _TilePalette(Color(0xFFECFDF5), Color(0xFF059669)),
  _TilePalette(Color(0xFFF1F5F9), AppColors.textSecondary),
];

class CategoryGrid extends StatelessWidget {
  final List<CategoryModel> categories;
  final int baseDelayMs;

  const CategoryGrid({
    super.key,
    required this.categories,
    this.baseDelayMs = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.homeSectionCategories,
          onSeeAll: () =>
              MainShellScope.of(context).goBranch(MainShellBranches.categories),
        ),
        const SizedBox(height: AppSpacing.md),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final category = categories[index];
              // Stagger by row so all 4 in a row arrive close together but
              // each row trails the previous one — feels more orchestrated
              // than a strict left-to-right sweep.
              final col = index % 4;
              final row = index ~/ 4;
              final delay = Duration(
                milliseconds: baseDelayMs + (row * 120) + (col * 50),
              );
              // Alternate tiles slide in from start vs. end edge — auto-mirrors
              // in RTL because Offset.dx is treated directionally by SlideTransition.
              final fromStart = col.isEven;
              final palette = _kTilePalettes[index % _kTilePalettes.length];
              return AnimatedEntrance(
                delay: delay,
                duration: const Duration(milliseconds: 600),
                beginOffset: Offset(fromStart ? -0.45 : 0.45, 0),
                beginScale: 0.7,
                curve: Curves.easeOutCubic,
                scaleCurve: Curves.easeOutBack,
                child: _CategoryTile(
                  label: category.name(languageCode),
                  iconUrl: category.iconUrl,
                  palette: palette,
                  onTap: () => context.push(
                    AppRoutes.categoryProfessionalsFor(category.slug),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String label;
  final String iconUrl;
  final _TilePalette palette;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.label,
    required this.iconUrl,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: iconUrl.isEmpty
              ? Icon(
                  LucideIcons.layoutGrid,
                  size: 26,
                  color: palette.foreground,
                )
              : AppNetworkImage(
                  imageUrl: iconUrl,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                  errorWidget: Icon(
                    LucideIcons.layoutGrid,
                    size: 26,
                    color: palette.foreground,
                  ),
                ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
            height: 1.2,
          ),
        ),
      ],
      ),
    );
  }
}
