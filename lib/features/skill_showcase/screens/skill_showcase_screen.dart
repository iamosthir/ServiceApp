import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/skill_showcase_model.dart';
import '../providers/showcase_provider.dart';

enum _SkillFilter { all, art, crafts, tech, food }

class SkillShowcaseScreen extends ConsumerStatefulWidget {
  const SkillShowcaseScreen({super.key});

  @override
  ConsumerState<SkillShowcaseScreen> createState() =>
      _SkillShowcaseScreenState();
}

class _SkillShowcaseScreenState extends ConsumerState<SkillShowcaseScreen> {
  _SkillFilter _filter = _SkillFilter.all;
  final _scrollController = ScrollController();

  static const List<List<Color>> _gradients = [
    [Color(0xFFF3E8FF), Color(0xFFC4B5FD), Color(0xFF8B5CF6)],
    [Color(0xFFDBEAFE), Color(0xFF93C5FD), Color(0xFF3B82F6)],
    [Color(0xFFFEF3C7), Color(0xFFFDE68A), Color(0xFFF59E0B)],
    [Color(0xFFD1FAE5), Color(0xFF6EE7B7), Color(0xFF10B981)],
    [Color(0xFFFCE7F3), Color(0xFFFBCFE8), Color(0xFFEC4899)],
    [Color(0xFFE0E7FF), Color(0xFFC7D2FE), Color(0xFF6366F1)],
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
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.8) {
      ref.read(showcaseListProvider.notifier).loadMore();
    }
  }

  /// Client-side filter by category name until category ID mapping is
  /// established. The "All" chip shows everything.
  List<SkillShowcaseModel> _applyLocalFilter(List<SkillShowcaseModel> items) {
    if (_filter == _SkillFilter.all) return items;
    final keyword = switch (_filter) {
      _SkillFilter.art => 'art',
      _SkillFilter.crafts => 'craft',
      _SkillFilter.tech => 'tech',
      _SkillFilter.food => 'food',
      _SkillFilter.all => '',
    };
    return items.where((item) {
      final catName = (item.category?.nameEn ?? '').toLowerCase();
      return catName.contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final listAsync = ref.watch(showcaseListProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(
              title: l10n.skillShowcaseTitle,
              action: _PlusButton(
                onTap: () => context.push(AppRoutes.createSkillShowcase),
              ),
            ),
            AnimatedEntrance(
              delay: Duration.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                ),
                child: _SearchBar(hint: l10n.skillShowcaseSearchHint),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              child: SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  children: [
                    _Chip(
                      label: l10n.skillFilterAll,
                      active: _filter == _SkillFilter.all,
                      onTap: () => setState(() => _filter = _SkillFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: l10n.skillFilterArt,
                      active: _filter == _SkillFilter.art,
                      onTap: () => setState(() => _filter = _SkillFilter.art),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: l10n.skillFilterCrafts,
                      active: _filter == _SkillFilter.crafts,
                      onTap: () => setState(() => _filter = _SkillFilter.crafts),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: l10n.skillFilterTech,
                      active: _filter == _SkillFilter.tech,
                      onTap: () => setState(() => _filter = _SkillFilter.tech),
                    ),
                    const SizedBox(width: 8),
                    _Chip(
                      label: l10n.skillFilterFood,
                      active: _filter == _SkillFilter.food,
                      onTap: () => setState(() => _filter = _SkillFilter.food),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: listAsync.when(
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
                            ref.invalidate(showcaseListProvider),
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
                data: (listState) {
                  final visible = _applyLocalFilter(listState.items);
                  if (visible.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.commonEmpty,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(showcaseListProvider.notifier).refresh(),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.lg,
                      ),
                      itemCount: visible.length +
                          (listState.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, i) {
                        if (i >= visible.length) {
                          return const Padding(
                            padding: EdgeInsetsDirectional.all(AppSpacing.md),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primary,
                                strokeWidth: 2,
                              ),
                            ),
                          );
                        }
                        final item = visible[i];
                        final gradientIdx = i % _gradients.length;
                        return AnimatedEntrance(
                          key: ValueKey('skill-${item.id}'),
                          delay: Duration(milliseconds: 160 + (i * 80)),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: AppSpacing.md,
                            ),
                            child: i == 0
                                ? _FeaturedCard(
                                    item: item,
                                    lang: lang,
                                    gradient: _gradients[gradientIdx],
                                    onTap: () => context.push(
                                      AppRoutes.skillShowcaseDetailFor(
                                          item.id.toString()),
                                    ),
                                  )
                                : _CompactCard(
                                    item: item,
                                    lang: lang,
                                    gradient: _gradients[gradientIdx],
                                    iconColor: _iconColors[gradientIdx],
                                    onTap: () => context.push(
                                      AppRoutes.skillShowcaseDetailFor(
                                          item.id.toString()),
                                    ),
                                  ),
                          ),
                        );
                      },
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
          child: const Icon(LucideIcons.plus, size: 20, color: AppColors.primary),
        ),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final String hint;

  const _SearchBar({required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      height: 48,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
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
            child: TextField(
              decoration: InputDecoration(
                isCollapsed: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
              ),
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
              cursorColor: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _Chip({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final SkillShowcaseModel item;
  final String lang;
  final List<Color> gradient;
  final VoidCallback onTap;

  const _FeaturedCard({
    required this.item,
    required this.lang,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final coverUrl = item.coverImageUrl;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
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
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 160,
              child: Stack(
                children: [
                  if (coverUrl.isNotEmpty)
                    Positioned.fill(
                      child: AppNetworkImage(
                        imageUrl: coverUrl,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
                    _GradientPlaceholder(gradient: gradient),
                  PositionedDirectional(
                    top: 12,
                    end: 12,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.heart,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (item.category != null)
                    PositionedDirectional(
                      bottom: 12,
                      start: 12,
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.category!.name(lang),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.base),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title(lang),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description(lang) ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(14),
                              gradient: LinearGradient(
                                begin: AlignmentDirectional.topStart,
                                end: AlignmentDirectional.bottomEnd,
                                colors: [
                                  AppColors.primaryLight,
                                  AppColors.primary.withValues(alpha: 0.25),
                                ],
                              ),
                            ),
                            alignment: Alignment.center,
                            child: item.user?.avatarUrl.isNotEmpty == true
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: AppNetworkImage(
                                      imageUrl: item.user!.avatarUrl,
                                      width: 28,
                                      height: 28,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : const Icon(
                                    LucideIcons.user,
                                    size: 14,
                                    color: AppColors.primary,
                                  ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.ownerName,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            LucideIcons.star,
                            size: 14,
                            color: AppColors.star,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.avgRating.toStringAsFixed(1),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            l10n.favoritesReviewsCount(item.totalRatings),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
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

class _GradientPlaceholder extends StatelessWidget {
  final List<Color> gradient;

  const _GradientPlaceholder({required this.gradient});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: gradient,
        ),
      ),
      child: const Center(
        child: Icon(
          LucideIcons.image,
          size: 40,
          color: Color(0x99FFFFFF),
        ),
      ),
    );
  }
}

class _CompactCard extends StatelessWidget {
  final SkillShowcaseModel item;
  final String lang;
  final List<Color> gradient;
  final Color iconColor;
  final VoidCallback onTap;

  const _CompactCard({
    required this.item,
    required this.lang,
    required this.gradient,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final coverUrl = item.coverImageUrl;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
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
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                  Text(
                    item.title(lang),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.category?.name(lang) ?? '',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.description(lang) ?? '',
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
                        item.avgRating.toStringAsFixed(1),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        l10n.favoritesReviewsCount(item.totalRatings),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: AppColors.textTertiary,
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
                        l10n.skillOrdersCount(item.completedOrders),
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
    );
  }
}
