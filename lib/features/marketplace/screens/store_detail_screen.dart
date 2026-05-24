import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../../favorites/data/favorites_repository.dart';
import '../../favorites/providers/favorites_provider.dart';
import '../data/models/product_model.dart';
import '../data/models/store_model.dart';
import '../providers/marketplace_provider.dart';
import 'widgets/store_palette.dart';

class StoreDetailScreen extends ConsumerStatefulWidget {
  final String slug;

  const StoreDetailScreen({super.key, required this.slug});

  @override
  ConsumerState<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends ConsumerState<StoreDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  int? _loadingMoreForStoreId;
  FavoriteToggleKey? _favKey;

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
    if (position.pixels < position.maxScrollExtent * 0.8) return;
    final storeId = _loadingMoreForStoreId;
    if (storeId == null) return;
    ref.read(storeProductsProvider(storeId).notifier).loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final storeAsync = ref.watch(storeDetailProvider(widget.slug));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: storeAsync.when(
        data: (store) => _buildLoaded(context, store),
        loading: () => const _StoreDetailShimmer(),
        error: (e, _) => _StoreDetailError(
          onBack: () => context.pop(),
          onRetry: () => ref.invalidate(storeDetailProvider(widget.slug)),
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, StoreModel store) {
    _loadingMoreForStoreId = store.id;
    _favKey ??= FavoriteToggleKey(
      type: FavorableType.store,
      entityId: store.id,
    );
    final l10n = context.l10n;
    final productsAsync = ref.watch(storeProductsProvider(store.id));
    final palette = StorePalette.forStore(store);
    final favState = ref.watch(favoriteToggleProvider(_favKey!));
    final isFavorite = favState.valueOrNull?.isFavorited ?? false;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        SliverToBoxAdapter(
          child: _StoreBanner(
            store: store,
            palette: palette,
            favorite: isFavorite,
            onFavoriteTap: () =>
                ref.read(favoriteToggleProvider(_favKey!).notifier).toggle(),
            onBack: () => context.pop(),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedEntrance(
            delay: const Duration(milliseconds: 80),
            child: _StoreDescription(
              description: store.description(
                    Localizations.localeOf(context).languageCode,
                  ) ??
                  '',
            ),
          ),
        ),
        if (store.isPendingApproval)
          SliverToBoxAdapter(
            child: AnimatedEntrance(
              delay: const Duration(milliseconds: 120),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _PendingBadge(
                    label: l10n.marketplacePendingApproval,
                  ),
                ),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: AnimatedEntrance(
            delay: const Duration(milliseconds: 160),
            child: _StatsRow(store: store),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedEntrance(
            delay: const Duration(milliseconds: 240),
            child: _ContactRow(store: store),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedEntrance(
            delay: const Duration(milliseconds: 320),
            child: _SectionHeader(
              title: l10n.marketplaceProductsSection,
              count: productsAsync.valueOrNull?.total ?? store.totalProducts,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: AnimatedEntrance(
            delay: const Duration(milliseconds: 400),
            child: _ProductsSearchBar(hint: l10n.marketplaceProductSearchHint),
          ),
        ),
        ..._buildProductsSliver(context, store, productsAsync),
      ],
    );
  }

  List<Widget> _buildProductsSliver(
    BuildContext context,
    StoreModel store,
    AsyncValue<StoreProductsState> productsAsync,
  ) {
    return productsAsync.when(
      data: (state) {
        final products = state.items;
        if (products.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                  AppSpacing.screenPadding,
                  120,
                ),
                child: Center(
                  child: Text(
                    context.l10n.marketplaceEmptyProducts,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ),
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding,
              4,
              AppSpacing.screenPadding,
              16,
            ),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.72,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final product = products[index];
                  return AnimatedEntrance(
                    delay: Duration(milliseconds: 480 + (index * 60)),
                    child: _ProductCard(
                      product: product,
                      onTap: () => context.push(
                        AppRoutes.marketplaceProductDetailFor(product.slug),
                      ),
                    ),
                  );
                },
                childCount: products.length,
              ),
            ),
          ),
          if (state.isLoadingMore)
            const SliverPadding(
              padding: EdgeInsetsDirectional.symmetric(vertical: 12),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
          const SliverPadding(
            padding: EdgeInsetsDirectional.only(bottom: 100),
          ),
        ];
      },
      loading: () => [
        SliverPadding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screenPadding,
            4,
            AppSpacing.screenPadding,
            100,
          ),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.72,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, _) => AppShimmer(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.divider),
                  ),
                ),
              ),
              childCount: 4,
            ),
          ),
        ),
      ],
      error: (_, _) => [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding,
              AppSpacing.lg,
              AppSpacing.screenPadding,
              120,
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.cloudOff,
                    size: 32,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Could not load products',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => ref.invalidate(storeProductsProvider(store.id)),
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StoreDetailShimmer extends StatelessWidget {
  const _StoreDetailShimmer();

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return ListView(
      padding: EdgeInsets.only(top: topPadding),
      children: [
        AppShimmer(
          child: Container(height: 160, color: AppColors.divider),
        ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          child: AppShimmer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 24,
                  width: 200,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 14,
                  width: double.infinity,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 6),
                Container(
                  height: 14,
                  width: double.infinity,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 24),
                Container(
                  height: 60,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(14),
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

class _StoreDetailError extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRetry;

  const _StoreDetailError({required this.onBack, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onBack,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.divider),
                ),
                alignment: Alignment.center,
                child: Icon(
                  isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                  size: 18,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const Expanded(child: SizedBox()),
            Center(
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.cloudOff,
                    size: 40,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Could not load store',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: onRetry,
                    child: Container(
                      height: 38,
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 18,
                      ),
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
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
  }
}

class _StoreBanner extends StatelessWidget {
  final StoreModel store;
  final StorePalette palette;
  final bool favorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBack;

  const _StoreBanner({
    required this.store,
    required this.palette,
    required this.favorite,
    required this.onFavoriteTap,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final topPadding = MediaQuery.paddingOf(context).top;
    final coverUrl = store.coverImageUrl;
    final logoUrl = store.logoUrl;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;

    String typeLabel;
    IconData typeIcon;
    Color typeColor;
    switch (store.storeType) {
      case StoreType.handmade:
        typeLabel = l10n.marketplaceHandmadeCrafts;
        typeIcon = LucideIcons.sparkles;
        typeColor = const Color(0xFF8B5CF6);
        break;
      case StoreType.nonHandmade:
        typeLabel = l10n.marketplaceNonHandmadeStore;
        typeIcon = LucideIcons.store;
        typeColor = const Color(0xFF1D4ED8);
        break;
      case StoreType.mixed:
        typeLabel = l10n.marketplaceMixedStore;
        typeIcon = LucideIcons.package;
        typeColor = const Color(0xFFB45309);
        break;
    }

    final coverHeight = 160.0 + topPadding;
    const logoSize = 64.0;
    const logoOverlap = 34.0; // bottom half of logo below cover

    return SizedBox(
      height: coverHeight + logoOverlap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Cover image — fills only the top portion
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: coverHeight,
            child: coverUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: coverUrl,
                    fit: BoxFit.cover,
                  )
                : Container(color: palette.bannerBg),
          ),
          if (coverUrl.isEmpty)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: coverHeight,
              child: Align(
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.shoppingBag,
                  size: 48,
                  color: palette.bannerFg.withValues(alpha: 0.3),
                ),
              ),
            ),
          // Back / action buttons
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.base,
              topPadding + 8,
              AppSpacing.base,
              0,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RoundIconButton(
                  icon: isRtl
                      ? LucideIcons.chevronRight
                      : LucideIcons.chevronLeft,
                  onTap: onBack,
                ),
                const Spacer(),
                _RoundIconButton(
                  icon: LucideIcons.moreHorizontal,
                  onTap: () {},
                ),
                const SizedBox(width: 6),
                _RoundIconButton(
                  icon: favorite ? Icons.favorite : Icons.favorite_border,
                  color: favorite ? AppColors.error : AppColors.textPrimary,
                  onTap: onFavoriteTap,
                ),
              ],
            ),
          ),
          // Logo + store name — overlaps bottom edge of cover
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    width: logoSize,
                    height: logoSize,
                    decoration: BoxDecoration(
                      color: palette.logoBg,
                      borderRadius: BorderRadius.circular(20),
                      border:
                          Border.all(color: AppColors.background, width: 3),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: logoUrl.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.cover,
                            width: logoSize,
                            height: logoSize,
                          )
                        : Text(
                            store.initials,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(bottom: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.name(languageCode),
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(typeIcon, size: 12, color: typeColor),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  typeLabel,
                                  style:
                                      theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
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
      height: 24,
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
            size: 11,
            color: Color(0xFF92400E),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF92400E),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _RoundIconButton({
    required this.icon,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 18, color: color ?? AppColors.textPrimary),
      ),
    );
  }
}

class _StoreDescription extends StatelessWidget {
  final String description;

  const _StoreDescription({required this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        10,
        AppSpacing.screenPadding,
        14,
      ),
      child: Text(
        description,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodySmall?.copyWith(
          fontSize: 13,
          height: 1.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final StoreModel store;

  const _StatsRow({required this.store});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final yearsActive = store.createdAt == null
        ? 0
        : (DateTime.now().difference(store.createdAt!).inDays / 365)
            .floor()
            .clamp(0, 99);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.divider,
          borderRadius: BorderRadius.circular(14),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              child: _StatCell(
                label: l10n.marketplaceStatRating,
                value: store.avgRating.toStringAsFixed(1),
                leading: const Icon(
                  LucideIcons.star,
                  size: 14,
                  color: AppColors.star,
                ),
              ),
            ),
            const SizedBox(width: 1),
            Expanded(
              child: _StatCell(
                label: l10n.marketplaceStatProducts,
                value: '${store.totalProducts}',
              ),
            ),
            const SizedBox(width: 1),
            Expanded(
              child: _StatCell(
                label: l10n.marketplaceStatSales,
                value: '0',
              ),
            ),
            const SizedBox(width: 1),
            Expanded(
              child: _StatCell(
                label: l10n.marketplaceStatActive,
                value: l10n.marketplaceYearsActiveShort(yearsActive),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;
  final Widget? leading;

  const _StatCell({required this.label, required this.value, this.leading});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsetsDirectional.symmetric(vertical: 10, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 3),
              ],
              Text(
                value,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final StoreModel store;

  const _ContactRow({required this.store});

  Future<void> _launch(String? scheme, String? value) async {
    if (value == null || value.isEmpty) return;
    final uri = Uri.parse('$scheme:$value');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        8,
        AppSpacing.screenPadding,
        16,
      ),
      child: Row(
        children: [
          Expanded(
            child: _ContactButton(
              icon: LucideIcons.phone,
              label: l10n.marketplaceActionCall,
              onTap: () => _launch('tel', store.phone),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ContactButton(
              icon: LucideIcons.messageCircle,
              label: l10n.marketplaceActionWhatsApp,
              foreground: const Color(0xFF25D366),
              onTap: () {
                final num = store.whatsapp ?? store.phone;
                if (num == null || num.isEmpty) return;
                final cleaned = num.replaceAll(RegExp(r'[^0-9+]'), '');
                launchUrl(
                  Uri.parse('https://wa.me/$cleaned'),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ContactButton(
              icon: LucideIcons.messageSquare,
              label: l10n.marketplaceActionChat,
              foreground: AppColors.primary,
              onTap: () {},
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? foreground;

  const _ContactButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = foreground ?? AppColors.textPrimary;
    final borderColor = foreground ?? AppColors.divider;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 10,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductsSearchBar extends StatelessWidget {
  final String hint;

  const _ProductsSearchBar({required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        12,
      ),
      child: Container(
        height: 42,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(
              LucideIcons.search,
              size: 16,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final product = widget.product;
    final tint = ProductTint.forKey(product.slug);
    final priceLabel = product.price == null
        ? l10n.marketplaceContactForPrice
        : '\$${product.price!.toStringAsFixed(0)}';
    final imageUrl = product.primaryImageUrl;
    final categoryName = product.category?.name(
          Localizations.localeOf(context).languageCode,
        ) ??
        '';
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 120,
                  width: double.infinity,
                  child: imageUrl.isNotEmpty
                      ? AppNetworkImage(
                          imageUrl: imageUrl,
                          fit: BoxFit.cover,
                        )
                      : _placeholder(tint),
                ),
                PositionedDirectional(
                  bottom: 8,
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
                      priceLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsetsDirectional.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name(
                      Localizations.localeOf(context).languageCode,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    categoryName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.eye,
                              size: 10,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                '${product.viewCount}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 10,
                                  color: AppColors.textTertiary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _liked = !_liked),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: _liked
                                ? const Color(0xFFFEF2F2)
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            _liked ? Icons.favorite : Icons.favorite_border,
                            size: 14,
                            color: _liked
                                ? AppColors.error
                                : AppColors.textTertiary,
                          ),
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

  Widget _placeholder(ProductTint tint) {
    return Container(
      color: tint.bg,
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.image,
        size: 32,
        color: tint.fg.withValues(alpha: 0.4),
      ),
    );
  }
}
