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
import '../data/models/store_model.dart';
import '../providers/marketplace_provider.dart';
import 'widgets/store_palette.dart';

class StoresListScreen extends ConsumerStatefulWidget {
  const StoresListScreen({super.key});

  @override
  ConsumerState<StoresListScreen> createState() => _StoresListScreenState();
}

class _StoresListScreenState extends ConsumerState<StoresListScreen> {
  final ScrollController _scrollController = ScrollController();
  final Set<String> _favoriteOverrides = <String>{};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      ref.read(storeListProvider.notifier).loadMore();
    }
  }

  bool _isFavorite(StoreModel store) =>
      _favoriteOverrides.contains(store.slug);

  void _toggleFavorite(StoreModel store) {
    setState(() {
      if (_favoriteOverrides.contains(store.slug)) {
        _favoriteOverrides.remove(store.slug);
      } else {
        _favoriteOverrides.add(store.slug);
      }
    });
  }

  Future<void> _refresh() async {
    await ref.read(storeListProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filter = ref.watch(storeListFilterProvider);
    final listAsync = ref.watch(storeListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: ListView(
            controller: _scrollController,
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xl),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Header drops down with a snappy curve.
              AnimatedEntrance(
                delay: const Duration(milliseconds: 0),
                duration: const Duration(milliseconds: 550),
                beginOffset: const Offset(0, -0.45),
                curve: Curves.easeOutCubic,
                child: _TopBar(
                  title: l10n.marketplaceTitle,
                  subtitle: l10n.marketplaceSubtitle,
                ),
              ),
              const SizedBox(height: 4),
              // Search bar pops in with an overshoot.
              AnimatedEntrance(
                delay: const Duration(milliseconds: 140),
                duration: const Duration(milliseconds: 600),
                beginOffset: Offset.zero,
                beginScale: 0.85,
                curve: Curves.easeOutCubic,
                scaleCurve: Curves.easeOutBack,
                child: _SearchBar(hint: l10n.marketplaceSearchHint),
              ),
              const SizedBox(height: AppSpacing.md),
              // Filter chips sweep in from the start edge.
              AnimatedEntrance(
                delay: const Duration(milliseconds: 280),
                duration: const Duration(milliseconds: 600),
                beginOffset: const Offset(-0.25, 0),
                curve: Curves.easeOutCubic,
                child: _FilterChipsRow(
                  filter: filter,
                  onChanged: (f) =>
                      ref.read(storeListFilterProvider.notifier).state = f,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: listAsync.when(
                  data: (state) => _StoreListBody(
                    state: state,
                    isFavorite: _isFavorite,
                    onFavoriteTap: _toggleFavorite,
                  ),
                  loading: () => const _StoreListShimmer(),
                  error: (e, _) => _StoreListError(
                    onRetry: _refresh,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreListBody extends StatelessWidget {
  final StoreListState state;
  final bool Function(StoreModel) isFavorite;
  final void Function(StoreModel) onFavoriteTap;

  const _StoreListBody({
    required this.state,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final stores = state.items;

    if (stores.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxl),
        child: Text(
          l10n.marketplaceEmptyStores,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      );
    }

    return Column(
      children: [
        for (var i = 0; i < stores.length; i++) ...[
          // Cards alternate sliding from start vs end edge with a scale pop.
          AnimatedEntrance(
            delay: Duration(milliseconds: 420 + ((i % 6) * 80)),
            duration: const Duration(milliseconds: 650),
            beginOffset: Offset(i.isEven ? -0.4 : 0.4, 0),
            beginScale: 0.85,
            curve: Curves.easeOutCubic,
            scaleCurve: Curves.easeOutBack,
            child: _StoreCard(
              store: stores[i],
              isFavorite: isFavorite(stores[i]),
              onFavoriteTap: () => onFavoriteTap(stores[i]),
              onTap: () => context.push(
                AppRoutes.marketplaceStoreDetailFor(stores[i].slug),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
        if (state.isLoadingMore)
          const Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }
}

class _StoreListShimmer extends StatelessWidget {
  const _StoreListShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          AppShimmer(
            child: Container(
              height: 240,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.divider),
              ),
            ),
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _StoreListError extends StatelessWidget {
  final Future<void> Function() onRetry;

  const _StoreListError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.xxl),
      child: Column(
        children: [
          const Icon(
            LucideIcons.cloudOff,
            size: 36,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 12),
          Text(
            'Could not load stores',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: onRetry,
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: 38,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Text(
                'Retry',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final String subtitle;

  const _TopBar({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        14,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.displaySmall?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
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
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        height: 46,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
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

class _FilterChipsRow extends StatelessWidget {
  final StoreListFilter filter;
  final ValueChanged<StoreListFilter> onChanged;

  const _FilterChipsRow({required this.filter, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 34,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        children: [
          _Chip(
            label: l10n.marketplaceFilterAll,
            selected: filter == StoreListFilter.all,
            onTap: () => onChanged(StoreListFilter.all),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: l10n.marketplaceFilterHandmade,
            icon: LucideIcons.sparkles,
            selected: filter == StoreListFilter.handmade,
            onTap: () => onChanged(StoreListFilter.handmade),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: l10n.marketplaceFilterProducts,
            icon: LucideIcons.shoppingBag,
            selected: filter == StoreListFilter.products,
            onTap: () => onChanged(StoreListFilter.products),
          ),
          const SizedBox(width: 8),
          _Chip(
            label: l10n.marketplaceFilterTopRated,
            icon: LucideIcons.star,
            selected: filter == StoreListFilter.topRated,
            onTap: () => onChanged(StoreListFilter.topRated),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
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
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryDark : AppColors.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? AppColors.primaryDark : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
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

class _StoreCard extends StatelessWidget {
  final StoreModel store;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onTap;

  const _StoreCard({
    required this.store,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final palette = StorePalette.forStore(store);
    final description = store.description(languageCode) ?? '';
    final locationName = store.governorate?.name(languageCode) ?? '';

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StoreBanner(
              store: store,
              palette: palette,
              isFavorite: isFavorite,
              onFavoriteTap: onFavoriteTap,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(0, -34),
                    child: _StoreLogo(store: store, palette: palette),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name(languageCode),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          description,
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
                                  size: 13,
                                  color: AppColors.star,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  store.avgRating.toStringAsFixed(1),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            _MetaDot(),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  LucideIcons.shoppingBag,
                                  size: 11,
                                  color: AppColors.textTertiary,
                                ),
                                const SizedBox(width: 3),
                                Text(
                                  l10n.marketplaceProductCount(
                                    store.totalProducts,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            if (locationName.isNotEmpty) ...[
                              _MetaDot(),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    LucideIcons.mapPin,
                                    size: 11,
                                    color: AppColors.primary,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    locationName,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 11,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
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
    );
  }
}

class _StoreBanner extends StatelessWidget {
  final StoreModel store;
  final StorePalette palette;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;

  const _StoreBanner({
    required this.store,
    required this.palette,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final coverUrl = store.coverImageUrl;
    return SizedBox(
      height: 110,
      child: Stack(
        children: [
          Positioned.fill(
            child: coverUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                  )
                : _bannerPlaceholder(),
          ),
          PositionedDirectional(
            top: 10,
            start: 10,
            child: _TypeBadge(type: store.storeType),
          ),
          PositionedDirectional(
            top: 10,
            end: 10,
            child: _StoreFavButton(
              liked: isFavorite,
              onTap: onFavoriteTap,
            ),
          ),
          if (store.isPendingApproval)
            PositionedDirectional(
              bottom: 10,
              start: 10,
              child: _PendingBadge(
                label: context.l10n.marketplacePendingApproval,
              ),
            ),
        ],
      ),
    );
  }

  Widget _bannerPlaceholder() {
    return Container(
      color: palette.bannerBg,
      alignment: Alignment.center,
      child: Icon(
        _bannerIcon(store.storeType),
        size: 36,
        color: palette.bannerFg.withValues(alpha: 0.5),
      ),
    );
  }

  IconData _bannerIcon(StoreType type) {
    switch (type) {
      case StoreType.handmade:
        return LucideIcons.shoppingBag;
      case StoreType.nonHandmade:
        return LucideIcons.store;
      case StoreType.mixed:
        return LucideIcons.package;
    }
  }
}

class _StoreLogo extends StatelessWidget {
  final StoreModel store;
  final StorePalette palette;

  const _StoreLogo({required this.store, required this.palette});

  @override
  Widget build(BuildContext context) {
    final logoUrl = store.logoUrl;
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: palette.logoBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.background, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.center,
      child: logoUrl.isNotEmpty
          ? AppNetworkImage(
              imageUrl: logoUrl,
              fit: BoxFit.cover,
              width: 48,
              height: 48,
            )
          : _initials(),
    );
  }

  Widget _initials() => Text(
        store.initials,
        style: const TextStyle(
          fontFamily: 'Poppins',
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      );
}

class _TypeBadge extends StatelessWidget {
  final StoreType type;

  const _TypeBadge({required this.type});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    Color bg;
    Color fg;
    String label;
    IconData icon;
    switch (type) {
      case StoreType.handmade:
        bg = const Color(0xFFF3E8FF);
        fg = const Color(0xFF6D28D9);
        label = l10n.marketplaceFilterHandmade;
        icon = LucideIcons.sparkles;
        break;
      case StoreType.nonHandmade:
        bg = const Color(0xFFE6F1FB);
        fg = const Color(0xFF1D4ED8);
        label = l10n.marketplaceFilterProducts;
        icon = LucideIcons.shoppingBag;
        break;
      case StoreType.mixed:
        bg = const Color(0xFFFFF3E8);
        fg = const Color(0xFFB45309);
        label = l10n.marketplaceTypeMixed;
        icon = LucideIcons.plus;
        break;
    }
    return Container(
      height: 24,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: fg),
          const SizedBox(width: 3),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingBadge extends StatelessWidget {
  final String label;

  const _PendingBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 22,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.clock,
            size: 10,
            color: Color(0xFF92400E),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF92400E),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreFavButton extends StatefulWidget {
  final bool liked;
  final VoidCallback onTap;

  const _StoreFavButton({required this.liked, required this.onTap});

  @override
  State<_StoreFavButton> createState() => _StoreFavButtonState();
}

class _StoreFavButtonState extends State<_StoreFavButton>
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
          tween: Tween<double>(begin: 1, end: 0.8)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween<double>(begin: 0.8, end: 1.2)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 35),
      TweenSequenceItem(
          tween: Tween<double>(begin: 1.2, end: 1)
              .chain(CurveTween(curve: Curves.elasticOut)),
          weight: 35),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _controller.forward(from: 0);
        widget.onTap();
      },
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: ScaleTransition(
          scale: _scale,
          child: Icon(
            widget.liked ? Icons.favorite : Icons.favorite_border,
            size: 16,
            color: widget.liked ? AppColors.error : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _MetaDot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: 3,
      decoration: const BoxDecoration(
        color: AppColors.divider,
        shape: BoxShape.circle,
      ),
    );
  }
}
