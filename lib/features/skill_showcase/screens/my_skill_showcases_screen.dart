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
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/skill_showcase_model.dart';
import '../providers/showcase_provider.dart';
import '../widgets/delete_skill_bottom_sheet.dart';
import '../widgets/my_skills_filter_sheet.dart';

class MySkillShowcasesScreen extends ConsumerWidget {
  const MySkillShowcasesScreen({super.key});

  static const List<List<Color>> _gradients = [
    [Color(0xFFF3E8FF), Color(0xFFC4B5FD)],
    [Color(0xFFDBEAFE), Color(0xFF93C5FD)],
    [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
    [Color(0xFFD1FAE5), Color(0xFF6EE7B7)],
    [Color(0xFFFCE7F3), Color(0xFFFBCFE8)],
    [Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
  ];

  static const List<Color> _iconColors = [
    Color(0xFF8B5CF6),
    Color(0xFF3B82F6),
    Color(0xFFF59E0B),
    Color(0xFF10B981),
    Color(0xFFEC4899),
    Color(0xFF6366F1),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final skillsAsync = ref.watch(mySkillsProvider);
    final filteredAsync = ref.watch(filteredMySkillsProvider);
    final categoryFilter = ref.watch(mySkillsCategoryFilterProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SubScreenHeader(
              title: l10n.mySkillsTitle,
              action: _PlusButton(
                onTap: () => context.push(AppRoutes.createSkillShowcase),
              ),
            ),
            Expanded(
              child: skillsAsync.when(
                loading: () => const _ShimmerLoading(),
                error: (error, _) => _ErrorState(
                  message: l10n.commonError,
                  onRetry: () => ref.invalidate(mySkillsProvider),
                ),
                data: (allSkills) {
                  if (allSkills.isEmpty) {
                    return _EmptyState(l10n: l10n, theme: theme);
                  }
                  final visible =
                      filteredAsync.valueOrNull ?? allSkills;
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(mySkillsProvider.notifier).refresh(),
                    child: ListView(
                      padding: const EdgeInsetsDirectional.only(
                        start: AppSpacing.screenPadding,
                        end: AppSpacing.screenPadding,
                        bottom: AppSpacing.screenPadding,
                      ),
                      children: [
                        // Summary stats
                        AnimatedEntrance(
                          delay: Duration.zero,
                          child: _SummaryStats(
                            l10n: l10n,
                            theme: theme,
                            skills: allSkills,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),

                        // Filter row
                        AnimatedEntrance(
                          delay: const Duration(milliseconds: 80),
                          child: _FilterRow(
                            activeCount: categoryFilter == null ? 0 : 1,
                            onTap: () => showMySkillsFilterSheet(context),
                            onClear: categoryFilter == null
                                ? null
                                : () => ref
                                    .read(mySkillsCategoryFilterProvider
                                        .notifier)
                                    .state = null,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.base),

                        if (visible.isEmpty)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              top: AppSpacing.xl,
                            ),
                            child: Center(
                              child: Text(
                                l10n.mySkillsNoMatch,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                        else
                          ...visible.asMap().entries.map((entry) {
                            final i = entry.key;
                            final skill = entry.value;
                            return AnimatedEntrance(
                              key: ValueKey('my-skill-${skill.id}'),
                              delay: Duration(milliseconds: 160 + (i * 80)),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 14,
                                ),
                                child: _MySkillCard(
                                  skill: skill,
                                  gradient: _gradients[i % _gradients.length],
                                  iconColor:
                                      _iconColors[i % _iconColors.length],
                                ),
                              ),
                            );
                          }),

                        // Add new skill card
                        AnimatedEntrance(
                          delay: Duration(
                            milliseconds: 160 + (visible.length * 80),
                          ),
                          child: _AddSkillCard(l10n: l10n),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Plus button in header ──────────────────────────────────────────────

class _PlusButton extends StatelessWidget {
  final VoidCallback onTap;

  const _PlusButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child:
              const Icon(LucideIcons.plus, size: 20, color: AppColors.primary),
        ),
      ),
    );
  }
}

// ─── Summary stats ──────────────────────────────────────────────────────

class _SummaryStats extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;
  final List<SkillShowcaseModel> skills;

  const _SummaryStats({
    required this.l10n,
    required this.theme,
    required this.skills,
  });

  @override
  Widget build(BuildContext context) {
    final total = skills.length;
    final approved = skills
        .where((s) => s.approvalStatus == ShowcaseApprovalStatus.approved)
        .length;
    final pending = skills
        .where((s) => s.approvalStatus == ShowcaseApprovalStatus.pending)
        .length;
    final rejected = skills
        .where((s) => s.approvalStatus == ShowcaseApprovalStatus.rejected)
        .length;

    return Row(
      children: [
        _StatCard(
          value: total,
          label: l10n.mySkillsTotal,
          color: AppColors.primary,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: approved,
          label: l10n.mySkillsActive,
          color: AppColors.success,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: pending,
          label: l10n.mySkillsPending,
          color: AppColors.warning,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: rejected,
          label: l10n.mySkillsRejected,
          color: AppColors.error,
          theme: theme,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final int value;
  final String label;
  final Color color;
  final ThemeData theme;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: 14,
          horizontal: 12,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.dTextTertiary
                    : AppColors.textTertiary,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Filter row ─────────────────────────────────────────────────────────

class _FilterRow extends StatelessWidget {
  final int activeCount;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _FilterRow({
    required this.activeCount,
    required this.onTap,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 48,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.dSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: activeCount > 0
                      ? AppColors.primary
                      : (isDark ? AppColors.dDivider : AppColors.divider),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    LucideIcons.slidersHorizontal,
                    size: 18,
                    color: activeCount > 0
                        ? AppColors.primary
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.mySkillsFilterButton,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: activeCount > 0
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (activeCount > 0)
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$activeCount',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (onClear != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onClear,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isDark ? AppColors.dSurface : AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.x,
                size: 18,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─── Skill card (owner view) ────────────────────────────────────────────

class _MySkillCard extends ConsumerWidget {
  final SkillShowcaseModel skill;
  final List<Color> gradient;
  final Color iconColor;

  const _MySkillCard({
    required this.skill,
    required this.gradient,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final coverUrl = skill.coverImageUrl;
    final title = skill.title(lang);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Thumbnail
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: coverUrl.isEmpty
                        ? LinearGradient(
                            begin: AlignmentDirectional.topStart,
                            end: AlignmentDirectional.bottomEnd,
                            colors: gradient,
                          )
                        : null,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: coverUrl.isNotEmpty
                      ? AppNetworkImage(
                          imageUrl: coverUrl,
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                        )
                      : Center(
                          child: Icon(
                            LucideIcons.image,
                            size: 32,
                            color: iconColor.withValues(alpha: 0.6),
                          ),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _StatusBadge(status: skill.approvalStatus),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        skill.category?.name(lang) ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        skill.description(lang) ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.star,
                            size: 12,
                            color: AppColors.star,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            skill.avgRating.toStringAsFixed(1),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '·',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textTertiary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.skillOrdersCount(skill.completedOrders),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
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
          // Action row
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.eye,
                    label: l10n.commonView,
                    onTap: () => context.push(
                      AppRoutes.skillShowcaseDetailFor(skill.id.toString()),
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                ),
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.edit3,
                    label: l10n.commonEdit,
                    onTap: () => context.push(
                      AppRoutes.editSkillShowcase,
                      extra: skill,
                    ),
                  ),
                ),
                Container(
                  width: 1,
                  height: 40,
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                ),
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.trash2,
                    label: l10n.commonDelete,
                    color: AppColors.error,
                    onTap: () => showDeleteSkillBottomSheet(
                      context,
                      skillId: skill.id,
                      skillTitle: title,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ShowcaseApprovalStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (color, bg, label) = switch (status) {
      ShowcaseApprovalStatus.approved => (
          AppColors.success,
          AppColors.success.withValues(alpha: 0.1),
          l10n.mySkillsStatusApproved,
        ),
      ShowcaseApprovalStatus.pending => (
          AppColors.warning,
          AppColors.warning.withValues(alpha: 0.1),
          l10n.mySkillsStatusPending,
        ),
      ShowcaseApprovalStatus.rejected => (
          AppColors.error,
          AppColors.error.withValues(alpha: 0.1),
          l10n.mySkillsStatusRejected,
        ),
    };
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: effectiveColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: effectiveColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Add skill card (tail) ──────────────────────────────────────────────

class _AddSkillCard extends StatelessWidget {
  final AppLocalizations l10n;

  const _AddSkillCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => context.push(AppRoutes.createSkillShowcase),
      child: CustomPaint(
        painter: const _DashedBorderPainter(
          color: AppColors.primary,
          strokeWidth: 2,
          radius: 20,
          dashLength: 6,
          dashSpace: 4,
        ),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 20,
            vertical: 28,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.plus,
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.mySkillsAddNew,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.mySkillsAddNewSub,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Empty state ────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;

  const _EmptyState({required this.l10n, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedEntrance(
              delay: Duration.zero,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.sparkles,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              child: Text(
                l10n.mySkillsEmptyTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 160),
              child: Text(
                l10n.mySkillsEmptySubtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.dTextSecondary
                      : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 240),
              child: GestureDetector(
                onTap: () => context.push(AppRoutes.createSkillShowcase),
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    l10n.mySkillsCreateFirst,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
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

// ─── Error state ────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              LucideIcons.alertTriangle,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              message,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  l10n.commonRetry,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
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

// ─── Shimmer loading ────────────────────────────────────────────────────

class _ShimmerLoading extends StatelessWidget {
  const _ShimmerLoading();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        physics: const NeverScrollableScrollPhysics(),
        children: [
          Row(
            children: List.generate(
              4,
              (_) => Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ShimmerBox(height: 60, radius: 16),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          ShimmerBox(height: 48, radius: 14),
          const SizedBox(height: AppSpacing.base),
          ...List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 14),
              child: ShimmerBox(height: 170, radius: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dashed border painter (shared) ─────────────────────────────────────

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double dashSpace;

  const _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashLength;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.radius != radius ||
      old.dashLength != dashLength ||
      old.dashSpace != dashSpace;
}
