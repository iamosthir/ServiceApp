import 'dart:async';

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
import 'widgets/filter_sheet.dart';

class ProfessionalsListScreen extends ConsumerStatefulWidget {
  final String? categorySlug;
  final String? subcategorySlug;

  const ProfessionalsListScreen({
    super.key,
    this.categorySlug,
    this.subcategorySlug,
  });

  @override
  ConsumerState<ProfessionalsListScreen> createState() =>
      _ProfessionalsListScreenState();
}

class _ProfessionalsListScreenState
    extends ConsumerState<ProfessionalsListScreen> {
  final Map<int, bool> _favoriteOverrides = <int, bool>{};
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String? _selectedSubSlug;

  ProfessionalListArgs get _args => ProfessionalListArgs(
        categorySlug: widget.categorySlug,
        subcategorySlug: _selectedSubSlug,
      );

  @override
  void initState() {
    super.initState();
    _selectedSubSlug = widget.subcategorySlug;
    _scrollController.addListener(_onScroll);
    // Reset any leftover query from a previous visit so the search
    // field and the list start aligned.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(professionalQueryProvider.notifier).state = '';
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      ref.read(professionalQueryProvider.notifier).state = value;
    });
  }

  void _clearQuery() {
    _searchDebounce?.cancel();
    _searchController.clear();
    ref.read(professionalQueryProvider.notifier).state = '';
  }

  void _onSubcategorySelected(String? slug) {
    if (_selectedSubSlug == slug) return;
    setState(() {
      _selectedSubSlug = slug;
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Trigger pagination when 80% of the list has been scrolled.
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      ref.read(professionalListProvider(_args).notifier).loadMore();
    }
  }

  bool _isFavorite(ProfessionalModel pro) =>
      _favoriteOverrides[pro.id] ?? false;

  void _toggleFavorite(ProfessionalModel pro) {
    setState(() {
      _favoriteOverrides[pro.id] = !_isFavorite(pro);
    });
  }

  Future<void> _openFilterSheet() async {
    final filters = ref.read(professionalFiltersProvider);
    final result = await showModalBottomSheet<ProfessionalFilters>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 350),
        reverseDuration: const Duration(milliseconds: 250),
      ),
      builder: (_) => FilterSheet(initial: filters),
    );
    if (result != null) {
      ref.read(professionalFiltersProvider.notifier).state = result;
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncDetail = widget.categorySlug != null
        ? ref.watch(categoryDetailProvider(widget.categorySlug!))
        : null;
    final asyncList = ref.watch(professionalListProvider(_args));
    final sort = ref.watch(professionalSortProvider);
    final filters = ref.watch(professionalFiltersProvider);

    final CategoryModel? subcategory = asyncDetail?.maybeWhen(
          data: (detail) {
            if (_selectedSubSlug == null) return null;
            for (final child in detail.children) {
              if (child.slug == _selectedSubSlug) return child;
            }
            return null;
          },
          orElse: () => null,
        );
    final CategoryModel? category = asyncDetail?.maybeWhen(
          data: (detail) => detail.category,
          orElse: () => null,
        );
    final List<CategoryModel> subcategories = asyncDetail?.maybeWhen(
          data: (detail) => detail.children,
          orElse: () => const <CategoryModel>[],
        ) ??
        const <CategoryModel>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: asyncList.when(
          // Initial load only — subsequent refetches keep the previous
          // list visible via maybeWhen on the data branch below.
          loading: () => const _LoadingView(),
          error: (e, _) => _ErrorView(
            onRetry: () => ref.invalidate(professionalListProvider(_args)),
          ),
          data: (state) => Column(
            children: [
              AnimatedEntrance(
                delay: const Duration(milliseconds: 0),
                child: _AppBar(
                  subcategory: subcategory,
                  category: category,
                  resultCount: state.total,
                ),
              ),
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.xl,
                  ),
                  children: [
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 80),
                      child: _SearchAndFilterRow(
                        controller: _searchController,
                        hasActiveFilters: filters.activeCount > 0,
                        onFilterTap: _openFilterSheet,
                        onQueryChanged: _onQueryChanged,
                        onClearQuery: _clearQuery,
                      ),
                    ),
                    if (widget.categorySlug != null &&
                        subcategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 120),
                        child: _SubcategoryChipsRow(
                          subcategories: subcategories,
                          selectedSlug: _selectedSubSlug,
                          onSelected: _onSubcategorySelected,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: _SortRow(
                        resultCount: state.total,
                        sort: sort,
                        onSortChanged: (m) => ref
                            .read(professionalSortProvider.notifier)
                            .state = m,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.screenPadding,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < state.items.length; i++) ...[
                            AnimatedEntrance(
                              delay: Duration(
                                milliseconds: 240 + ((i % 6) * 60),
                              ),
                              child: _ProfessionalCard(
                                pro: state.items[i],
                                isFavorite: _isFavorite(state.items[i]),
                                onFavoriteTap: () =>
                                    _toggleFavorite(state.items[i]),
                                onProfileTap: () => context.push(
                                  AppRoutes.professionalDetailFor(
                                    state.items[i].id.toString(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                          if (state.isLoadingMore)
                            const Padding(
                              padding:
                                  EdgeInsetsDirectional.only(top: 12, bottom: 12),
                              child: Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.4,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ),
                          if (state.items.isEmpty && !state.isLoadingMore)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                top: AppSpacing.xl,
                              ),
                              child: Center(
                                child: Text(
                                  context.l10n.commonEmpty,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBar extends StatelessWidget {
  final CategoryModel? subcategory;
  final CategoryModel? category;
  final int resultCount;

  const _AppBar({
    required this.subcategory,
    required this.category,
    required this.resultCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final title = subcategory?.name(languageCode) ??
        category?.name(languageCode) ??
        l10n.favoritesFilterProfessionals;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        AppSpacing.sm,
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
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.subcategoryProsCount(resultCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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

class _SearchAndFilterRow extends StatelessWidget {
  final TextEditingController controller;
  final bool hasActiveFilters;
  final VoidCallback onFilterTap;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;

  const _SearchAndFilterRow({
    required this.controller,
    required this.hasActiveFilters,
    required this.onFilterTap,
    required this.onQueryChanged,
    required this.onClearQuery,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Row(
        children: [
          Expanded(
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
                    child: TextField(
                      controller: controller,
                      onChanged: onQueryChanged,
                      textInputAction: TextInputAction.search,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                      ),
                      cursorColor: AppColors.primary,
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: l10n.proListSearchHint,
                        hintStyle: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      if (value.text.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onClearQuery,
                        child: const Padding(
                          padding: EdgeInsetsDirectional.only(start: 6),
                          child: Icon(
                            LucideIcons.x,
                            size: 16,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onFilterTap,
            behavior: HitTestBehavior.opaque,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.primaryDark,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    LucideIcons.slidersHorizontal,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
                if (hasActiveFilters)
                  PositionedDirectional(
                    top: 8,
                    end: 8,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.primaryDark,
                          width: 1.5,
                        ),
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

class _SubcategoryChipsRow extends StatelessWidget {
  final List<CategoryModel> subcategories;
  final String? selectedSlug;
  final ValueChanged<String?> onSelected;

  const _SubcategoryChipsRow({
    required this.subcategories,
    required this.selectedSlug,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        itemCount: subcategories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _ChipPill(
              label: l10n.commonAll,
              selected: selectedSlug == null,
              onTap: () => onSelected(null),
            );
          }
          final sub = subcategories[index - 1];
          return _ChipPill(
            label: sub.name(languageCode),
            selected: selectedSlug == sub.slug,
            onTap: () => onSelected(sub.slug),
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
        height: 34,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SortRow extends StatelessWidget {
  final int resultCount;
  final SortMode sort;
  final ValueChanged<SortMode> onSortChanged;

  const _SortRow({
    required this.resultCount,
    required this.sort,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$resultCount ',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  TextSpan(
                    text: l10n.proListResultCountSuffix,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _SortPill(
            label: l10n.proListSortNearest,
            icon: LucideIcons.mapPin,
            selected: sort == SortMode.nearest,
            onTap: () => onSortChanged(SortMode.nearest),
          ),
          const SizedBox(width: 6),
          _SortPill(
            label: l10n.proListSortTopRated,
            icon: LucideIcons.star,
            selected: sort == SortMode.topRated,
            onTap: () => onSortChanged(SortMode.topRated),
          ),
        ],
      ),
    );
  }
}

class _SortPill extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _SortPill({
    required this.label,
    required this.icon,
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
        height: 30,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 12,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  final ProfessionalModel pro;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onProfileTap;

  const _ProfessionalCard({
    required this.pro,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onProfileTap,
  });

  /// Tags rendered on the card. Built from the API's boolean flags and
  /// experience years since `professional_profiles` doesn't store an
  /// explicit tag list.
  List<_DisplayTag> _tagsFor(ProfessionalModel p) {
    final out = <_DisplayTag>[];
    if (p.isAvailable) out.add(_DisplayTag.available);
    if (p.isMobile) out.add(_DisplayTag.mobile);
    final years = p.experienceYears;
    if (years != null) {
      if (years >= 10) {
        out.add(_DisplayTag.exp10);
      } else if (years >= 8) {
        out.add(_DisplayTag.exp8);
      } else if (years >= 5) {
        out.add(_DisplayTag.exp5);
      } else if (years >= 3) {
        out.add(_DisplayTag.exp3);
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final avatarColor =
        kCategoryPalette[pro.id % kCategoryPalette.length].foreground;
    final avatarUrl = pro.user.avatarUrl;
    final tags = _tagsFor(pro);

    return GestureDetector(
      onTap: onProfileTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: avatarColor,
                    borderRadius: BorderRadius.circular(20),
                    image: avatarUrl.isNotEmpty
                        ? DecorationImage(
                            image: AppCachedImageProvider(avatarUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: avatarUrl.isNotEmpty
                      ? null
                      : Text(
                          _initialsFor(pro.user.fullName),
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
                if (pro.user.isOnline)
                  PositionedDirectional(
                    bottom: -2,
                    end: -2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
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
                          pro.user.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      _HeartButton(
                        liked: isFavorite,
                        onTap: onFavoriteTap,
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pro.specialtyLabel(languageCode),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            LucideIcons.star,
                            size: 14,
                            color: AppColors.star,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            pro.avgRating.toStringAsFixed(1),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      if (pro.distanceKm != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.mapPin,
                              size: 12,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              l10n.homeDistanceKm(
                                pro.distanceKm!.toStringAsFixed(1),
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      Text(
                        l10n.homeOrders(pro.completedOrders),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (tags.isNotEmpty)
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final tag in tags.take(3)) _Tag(tag: tag),
                      ],
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _SmallActionButton(
                          label: l10n.proListActionRequest,
                          icon: LucideIcons.plus,
                          variant: _ActionVariant.primary,
                          onTap: onProfileTap,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _SmallActionButton(
                          label: l10n.proListActionProfile,
                          icon: LucideIcons.fileText,
                          variant: _ActionVariant.outline,
                          onTap: onProfileTap,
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

class _HeartButton extends StatefulWidget {
  final bool liked;
  final VoidCallback onTap;

  const _HeartButton({required this.liked, required this.onTap});

  @override
  State<_HeartButton> createState() => _HeartButtonState();
}

class _HeartButtonState extends State<_HeartButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.0, end: 0.8)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween<double>(begin: 0.8, end: 1.2)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 35),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.2, end: 1.0)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 35),
    ]).animate(_controller);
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
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 32,
        height: 32,
        child: Center(
          child: ScaleTransition(
            scale: _scale,
            child: Icon(
              widget.liked ? Icons.favorite : Icons.favorite_border,
              size: 18,
              color:
                  widget.liked ? AppColors.error : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

enum _DisplayTag { available, busy, mobile, exp3, exp5, exp8, exp10 }

class _Tag extends StatelessWidget {
  final _DisplayTag tag;

  const _Tag({required this.tag});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    Color bg;
    Color fg;
    String label;
    switch (tag) {
      case _DisplayTag.available:
        bg = const Color(0xFFE8F8F0);
        fg = AppColors.primaryDark;
        label = l10n.proTagAvailable;
        break;
      case _DisplayTag.busy:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFF7F1D1D);
        label = l10n.proTagBusy;
        break;
      case _DisplayTag.mobile:
        bg = const Color(0xFFE6F1FB);
        fg = const Color(0xFF0C447C);
        label = l10n.proTagMobile;
        break;
      case _DisplayTag.exp3:
        bg = const Color(0xFFFFF3E8);
        fg = const Color(0xFF7C3A10);
        label = l10n.proTagExpYears(3);
        break;
      case _DisplayTag.exp5:
        bg = const Color(0xFFFFF3E8);
        fg = const Color(0xFF7C3A10);
        label = l10n.proTagExpYears(5);
        break;
      case _DisplayTag.exp8:
        bg = const Color(0xFFFFF3E8);
        fg = const Color(0xFF7C3A10);
        label = l10n.proTagExpYears(8);
        break;
      case _DisplayTag.exp10:
        bg = const Color(0xFFFFF3E8);
        fg = const Color(0xFF7C3A10);
        label = l10n.proTagExpYears(10);
        break;
    }
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: fg,
        ),
      ),
    );
  }
}

enum _ActionVariant { primary, outline }

class _SmallActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final _ActionVariant variant;
  final VoidCallback onTap;

  const _SmallActionButton({
    required this.label,
    required this.icon,
    required this.variant,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPrimary = variant == _ActionVariant.primary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isPrimary ? AppColors.primaryLight : AppColors.divider,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 14,
              color:
                  isPrimary ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color:
                    isPrimary ? AppColors.primary : AppColors.textSecondary,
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
          const ShimmerBox(width: 160, height: 22, radius: 8),
          const SizedBox(height: 8),
          const ShimmerBox(width: 100, height: 12, radius: 6),
          const SizedBox(height: AppSpacing.base),
          const ShimmerBox(height: 46, radius: 14),
          const SizedBox(height: AppSpacing.base),
          ...List.generate(
            4,
            (_) => const Padding(
              padding: EdgeInsetsDirectional.only(bottom: 10),
              child: ShimmerBox(height: 152, radius: 18),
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
