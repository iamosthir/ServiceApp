import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/favorites_repository.dart';
import '../providers/favorites_provider.dart';

enum _FavFilter { all, professionals, stores, skills }

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  _FavFilter _localFilter = _FavFilter.all;

  FavorableType? _filterToType(_FavFilter filter) {
    switch (filter) {
      case _FavFilter.all:
        return null;
      case _FavFilter.professionals:
        return FavorableType.professionalProfile;
      case _FavFilter.stores:
        return FavorableType.store;
      case _FavFilter.skills:
        return FavorableType.skillShowcase;
    }
  }

  void _onFilterChanged(_FavFilter filter) {
    setState(() => _localFilter = filter);
    ref.read(favoritesFilterProvider.notifier).state = _filterToType(filter);
  }

  Future<void> _removeFavorite(FavoriteModel fav) async {
    final repo = ref.read(favoritesRepositoryProvider);
    // Optimistic removal via notifier.
    ref.read(favoritesListProvider.notifier).removeOptimistic(fav.id);
    await repo.removeFavorite(fav.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final asyncState = ref.watch(favoritesListProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.favoritesTitle),
            AnimatedEntrance(
              delay: Duration.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: l10n.favoritesFilterAll,
                        active: _localFilter == _FavFilter.all,
                        onTap: () => _onFilterChanged(_FavFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.favoritesFilterProfessionals,
                        active: _localFilter == _FavFilter.professionals,
                        onTap: () =>
                            _onFilterChanged(_FavFilter.professionals),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.favoritesFilterStores,
                        active: _localFilter == _FavFilter.stores,
                        onTap: () => _onFilterChanged(_FavFilter.stores),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.favoritesFilterSkills,
                        active: _localFilter == _FavFilter.skills,
                        onTap: () => _onFilterChanged(_FavFilter.skills),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: asyncState.when(
                loading: () => AppShimmer(
                  child: ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      0,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    children: List.generate(
                      4,
                      (_) => const Padding(
                        padding:
                            EdgeInsetsDirectional.only(bottom: AppSpacing.md),
                        child: ShimmerBox(height: 80, radius: 20),
                      ),
                    ),
                  ),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.alertCircle,
                          size: 48, color: AppColors.textTertiary),
                      const SizedBox(height: AppSpacing.base),
                      Text(l10n.commonError,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.base),
                      TextButton(
                        onPressed: () => ref
                            .read(favoritesListProvider.notifier)
                            .refresh(),
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return const _FavoritesEmpty();
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(favoritesListProvider.notifier).refresh(),
                    child: ListView.builder(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.lg,
                      ),
                      itemCount: state.items.length,
                      itemBuilder: (context, i) {
                        final fav = state.items[i];
                        return AnimatedEntrance(
                          key: ValueKey('fav-${fav.id}'),
                          delay: Duration(milliseconds: 80 + (i * 60)),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _FavCard(
                              item: fav,
                              lang: lang,
                              isFavorite: true,
                              onToggleFavorite: () => _removeFavorite(fav),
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

class _FilterChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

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

class _FavCard extends StatelessWidget {
  final FavoriteModel item;
  final String lang;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const _FavCard({
    required this.item,
    required this.lang,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  List<Color> _gradientColors() {
    switch (item.favorableType) {
      case FavorableType.professionalProfile:
        return [AppColors.primaryLight, AppColors.primary.withValues(alpha: 0.2)];
      case FavorableType.store:
        return [AppColors.accentLight, AppColors.accent.withValues(alpha: 0.2)];
      case FavorableType.skillShowcase:
        return [
          const Color(0xFFF3E8FF),
          const Color(0xFF8B5CF6).withValues(alpha: 0.2),
        ];
      default:
        return [AppColors.primaryLight, AppColors.primary.withValues(alpha: 0.2)];
    }
  }

  Color _iconColor() {
    switch (item.favorableType) {
      case FavorableType.professionalProfile:
        return AppColors.primary;
      case FavorableType.store:
        return AppColors.accent;
      case FavorableType.skillShowcase:
        return const Color(0xFF8B5CF6);
      default:
        return AppColors.primary;
    }
  }

  IconData _icon() {
    switch (item.favorableType) {
      case FavorableType.professionalProfile:
        return LucideIcons.user;
      case FavorableType.store:
        return LucideIcons.store;
      case FavorableType.skillShowcase:
        return LucideIcons.star;
      default:
        return LucideIcons.heart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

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
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: _gradientColors(),
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.center,
            child: Icon(_icon(), size: 22, color: _iconColor()),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name(lang),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.star,
                      size: 14,
                      color: AppColors.star,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      item.avgRating.toStringAsFixed(1),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.dTextPrimary
                            : AppColors.textPrimary,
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
          ),
          _HeartToggle(isFavorite: isFavorite, onTap: onToggleFavorite),
        ],
      ),
    );
  }
}

class _HeartToggle extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _HeartToggle({required this.isFavorite, required this.onTap});

  @override
  State<_HeartToggle> createState() => _HeartToggleState();
}

class _HeartToggleState extends State<_HeartToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 430),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.8), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.2), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 40),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: Icon(
          widget.isFavorite ? LucideIcons.heart : LucideIcons.heart,
          size: 20,
          color: widget.isFavorite
              ? AppColors.error
              : AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _FavoritesEmpty extends StatelessWidget {
  const _FavoritesEmpty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.heart,
              size: 48,
              color: AppColors.divider,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              l10n.favoritesEmptyTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.favoritesEmptyBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: AppColors.textTertiary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
