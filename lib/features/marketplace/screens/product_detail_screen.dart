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
import '../data/models/product_model.dart';
import '../data/models/store_model.dart';
import '../providers/marketplace_provider.dart';
import 'widgets/store_palette.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  final String slug;

  const ProductDetailScreen({super.key, required this.slug});

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  late final PageController _pageController;
  int _pageIndex = 0;
  bool _liked = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productAsync = ref.watch(productDetailProvider(widget.slug));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: productAsync.when(
        data: (product) => _buildLoaded(context, product),
        loading: () => const _ProductDetailShimmer(),
        error: (e, _) => _ProductDetailError(
          onBack: () => context.pop(),
          onRetry: () => ref.invalidate(productDetailProvider(widget.slug)),
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, ProductModel product) {
    final store = product.store;
    final gallery = product.galleryUrls;
    final tint = ProductTint.forKey(product.slug);
    final pageCount = gallery.isEmpty ? 1 : gallery.length;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _ImageGallery(
                gallery: gallery,
                tint: tint,
                pageController: _pageController,
                pageIndex: _pageIndex,
                totalPages: pageCount,
                liked: _liked,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                onLiked: () => setState(() => _liked = !_liked),
                onBack: () => context.pop(),
              ),
              if (gallery.length > 1)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 80),
                  child: _ThumbnailStrip(
                    gallery: gallery,
                    tint: tint,
                    activeIndex: _pageIndex,
                    onTap: (i) {
                      setState(() => _pageIndex = i);
                      _pageController.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                      );
                    },
                  ),
                ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: _PriceRow(product: product, store: store),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 240),
                child: _NameAndCategoryRow(product: product, store: store),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 320),
                child: _MetaRow(product: product, store: store),
              ),
              const _ProductDivider(),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 400),
                child: _DescriptionSection(
                  description: product.description(
                        Localizations.localeOf(context).languageCode,
                      ) ??
                      '',
                ),
              ),
              const _ProductDivider(),
              if (store != null)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 480),
                  child: _SellerCard(
                    store: store,
                    onTap: () => context.push(
                      AppRoutes.marketplaceStoreDetailFor(store.slug),
                    ),
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        _BottomBar(
          contactLabel: context.l10n.marketplaceContactSeller,
          phone: store?.phone,
          whatsapp: store?.whatsapp,
        ),
      ],
    );
  }
}

class _ProductDetailShimmer extends StatelessWidget {
  const _ProductDetailShimmer();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        AppShimmer(
          child: Container(
            height: 300 + MediaQuery.paddingOf(context).top,
            color: AppColors.divider,
          ),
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
                  height: 32,
                  width: 140,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 12),
                Container(
                  height: 22,
                  width: double.infinity,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 14,
                  width: 220,
                  color: AppColors.divider,
                ),
                const SizedBox(height: 24),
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ProductDetailError extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onRetry;

  const _ProductDetailError({required this.onBack, required this.onRetry});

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
                    'Could not load product',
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

class _ImageGallery extends StatelessWidget {
  final List<String> gallery;
  final ProductTint tint;
  final PageController pageController;
  final int pageIndex;
  final int totalPages;
  final bool liked;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onLiked;
  final VoidCallback onBack;

  const _ImageGallery({
    required this.gallery,
    required this.tint,
    required this.pageController,
    required this.pageIndex,
    required this.totalPages,
    required this.liked,
    required this.onPageChanged,
    required this.onLiked,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final topPadding = MediaQuery.paddingOf(context).top;

    return SizedBox(
      height: 300 + topPadding,
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView.builder(
              controller: pageController,
              onPageChanged: onPageChanged,
              itemCount: totalPages,
              itemBuilder: (context, i) {
                if (gallery.isEmpty) return _placeholder();
                return AppNetworkImage(
                  imageUrl: gallery[i],
                  fit: BoxFit.cover,
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.base,
              topPadding + 8,
              AppSpacing.base,
              0,
            ),
            child: Row(
              children: [
                _GalleryIconButton(
                  icon: isRtl
                      ? LucideIcons.chevronRight
                      : LucideIcons.chevronLeft,
                  onTap: onBack,
                ),
                const Spacer(),
                _GalleryIconButton(
                  icon: LucideIcons.share2,
                  onTap: () {},
                ),
                const SizedBox(width: 6),
                _GalleryIconButton(
                  icon: liked ? Icons.favorite : Icons.favorite_border,
                  color: liked ? AppColors.error : AppColors.textPrimary,
                  onTap: onLiked,
                ),
              ],
            ),
          ),
          if (totalPages > 1)
            PositionedDirectional(
              bottom: 12,
              start: 0,
              end: 0,
              child: Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < totalPages; i++) ...[
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        width: i == pageIndex ? 20 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == pageIndex
                              ? AppColors.primaryDark
                              : Colors.black.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      if (i != totalPages - 1) const SizedBox(width: 5),
                    ],
                  ],
                ),
              ),
            ),
          if (totalPages > 1)
            PositionedDirectional(
              bottom: 12,
              end: 16,
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${pageIndex + 1}/$totalPages',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: tint.bg,
      alignment: Alignment.center,
      child: Icon(
        LucideIcons.image,
        size: 64,
        color: tint.fg.withValues(alpha: 0.3),
      ),
    );
  }
}

class _GalleryIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;

  const _GalleryIconButton({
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

class _ThumbnailStrip extends StatelessWidget {
  final List<String> gallery;
  final ProductTint tint;
  final int activeIndex;
  final ValueChanged<int> onTap;

  const _ThumbnailStrip({
    required this.gallery,
    required this.tint,
    required this.activeIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screenPadding,
          12,
          AppSpacing.screenPadding,
          0,
        ),
        itemCount: gallery.length,
        separatorBuilder: (context, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final selected = i == activeIndex;
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: tint.bg.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.primary : Colors.transparent,
                  width: 2,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: AppNetworkImage(
                imageUrl: gallery[i],
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final ProductModel product;
  final StoreModel? store;

  const _PriceRow({required this.product, required this.store});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final showBadge = store?.storeType == StoreType.handmade;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        16,
        AppSpacing.screenPadding,
        8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              product.price == null
                  ? l10n.marketplaceContactForPrice
                  : '\$${product.price!.toStringAsFixed(0)}',
              style: theme.textTheme.displayMedium?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: product.price == null
                    ? AppColors.textTertiary
                    : AppColors.primaryDark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (showBadge)
            Container(
              height: 26,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.sparkles,
                    size: 12,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.marketplaceFilterHandmade,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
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

class _NameAndCategoryRow extends StatelessWidget {
  final ProductModel product;
  final StoreModel? store;

  const _NameAndCategoryRow({required this.product, required this.store});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final categoryName = product.category?.name(languageCode) ?? '';
    final storeName = store?.name(languageCode);

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name(languageCode),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              if (categoryName.isNotEmpty)
                Flexible(
                  child: Text(
                    categoryName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (storeName != null && storeName.isNotEmpty) ...[
                if (categoryName.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    storeName,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final ProductModel product;
  final StoreModel? store;

  const _MetaRow({required this.product, required this.store});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final daysAgo = product.createdAt == null
        ? 0
        : DateTime.now().difference(product.createdAt!).inDays;
    final locationName = store?.governorate?.name(languageCode);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        10,
        AppSpacing.screenPadding,
        16,
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 6,
        children: [
          if (locationName != null && locationName.isNotEmpty)
            _MetaItem(
              icon: LucideIcons.mapPin,
              label: locationName,
              iconColor: AppColors.primary,
            ),
          _MetaItem(
            icon: LucideIcons.eye,
            label: l10n.marketplaceViewsCount(product.viewCount),
          ),
          _MetaItem(
            icon: LucideIcons.clock,
            label: l10n.marketplacePostedAgo(daysAgo),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? iconColor;

  const _MetaItem({required this.icon, required this.label, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: iconColor ?? AppColors.textTertiary),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _ProductDivider extends StatelessWidget {
  const _ProductDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Divider(color: Color(0xFFF3F4F6), height: 1, thickness: 1),
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  final String description;

  const _DescriptionSection({required this.description});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        16,
        AppSpacing.screenPadding,
        16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.marketplaceDescriptionHeader,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              height: 1.7,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerCard extends StatelessWidget {
  final StoreModel store;
  final VoidCallback onTap;

  const _SellerCard({required this.store, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final palette = StorePalette.forStore(store);
    final logoUrl = store.logoUrl;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        16,
        AppSpacing.screenPadding,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.marketplaceSellerHeader,
            style: theme.textTheme.titleSmall?.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsetsDirectional.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: palette.logoBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.center,
                    child: logoUrl.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.cover,
                            width: 44,
                            height: 44,
                          )
                        : Text(
                            store.initials,
                            style: const TextStyle(
                              fontFamily: 'Poppins',
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name(languageCode),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.star,
                              size: 11,
                              color: AppColors.star,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                l10n.marketplaceSellerSummary(
                                  store.avgRating.toStringAsFixed(1),
                                  store.totalProducts,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      isRtl
                          ? LucideIcons.chevronLeft
                          : LucideIcons.chevronRight,
                      size: 14,
                      color: AppColors.textTertiary,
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

class _BottomBar extends StatelessWidget {
  final String contactLabel;
  final String? phone;
  final String? whatsapp;

  const _BottomBar({
    required this.contactLabel,
    required this.phone,
    required this.whatsapp,
  });

  Future<void> _callPhone() async {
    if (phone == null || phone!.isEmpty) return;
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWhatsApp() async {
    final num = whatsapp ?? phone;
    if (num == null || num.isEmpty) return;
    final cleaned = num.replaceAll(RegExp(r'[^0-9+]'), '');
    await launchUrl(
      Uri.parse('https://wa.me/$cleaned'),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        12,
        AppSpacing.screenPadding,
        12 + MediaQuery.paddingOf(context).bottom,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        children: [
          _BottomIconButton(
            icon: LucideIcons.messageCircle,
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            outlined: true,
            onTap: () {},
          ),
          const SizedBox(width: 10),
          _BottomIconButton(
            icon: LucideIcons.messageSquare,
            color: Colors.white,
            backgroundColor: const Color(0xFF25D366),
            onTap: _openWhatsApp,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: _callPhone,
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: AppColors.accentShadow,
                      blurRadius: 16,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.phone,
                      size: 18,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      contactLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomIconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;
  final bool outlined;

  const _BottomIconButton({
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(18),
          border: outlined
              ? Border.all(color: AppColors.divider, width: 1.5)
              : null,
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 22, color: color),
      ),
    );
  }
}
