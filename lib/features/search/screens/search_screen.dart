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
import '../../home/data/models/nearby_professional_model.dart';
import '../../marketplace/data/models/product_model.dart';
import '../../marketplace/data/models/store_model.dart';
import '../../skill_showcase/data/models/skill_showcase_model.dart';
import '../data/models/search_result_model.dart';
import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus the search field when the screen opens.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final resultsAsync = ref.watch(searchResultsProvider);
    final currentType = ref.watch(searchTypeProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search bar + back button ──
            AnimatedEntrance(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xs,
                  end: AppSpacing.screenPadding,
                  top: AppSpacing.sm,
                  bottom: AppSpacing.xs,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => context.pop(),
                      icon: Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? LucideIcons.chevronRight
                            : LucideIcons.chevronLeft,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusMd),
                          border:
                              Border.all(color: AppColors.divider, width: 1.5),
                        ),
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              LucideIcons.search,
                              size: 20,
                              color: AppColors.textTertiary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                focusNode: _focusNode,
                                style: theme.textTheme.bodyMedium,
                                decoration: InputDecoration(
                                  hintText: l10n.homeSearchHint,
                                  hintStyle:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textTertiary,
                                    fontSize: 14,
                                  ),
                                  filled: false,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (value) {
                                  ref
                                      .read(searchQueryProvider.notifier)
                                      .state = value;
                                },
                              ),
                            ),
                            if (_controller.text.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  _controller.clear();
                                  ref
                                      .read(searchQueryProvider.notifier)
                                      .state = '';
                                },
                                child: const Icon(
                                  LucideIcons.x,
                                  size: 18,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ── Type filter chips ──
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              child: SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  children: SearchType.values.map((type) {
                    final isSelected = type == currentType;
                    return Padding(
                      padding:
                          const EdgeInsetsDirectional.only(end: AppSpacing.xs),
                      child: FilterChip(
                        label: Text(_typeLabel(type, l10n)),
                        selected: isSelected,
                        onSelected: (_) {
                          ref.read(searchTypeProvider.notifier).state = type;
                        },
                        selectedColor: AppColors.primary.withOpacity(0.15),
                        checkmarkColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.divider,
                        ),
                        labelStyle: theme.textTheme.bodySmall?.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusSm),
                        ),
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.xs),

            // ── Results ──
            Expanded(
              child: resultsAsync.when(
                loading: () => const _SearchShimmer(),
                error: (error, _) => _ErrorView(
                  onRetry: () => ref.invalidate(searchResultsProvider),
                ),
                data: (response) {
                  if (response == null) {
                    return _EmptyPrompt(l10n: l10n);
                  }
                  if (response.isEmpty) {
                    return _NoResults(l10n: l10n);
                  }
                  return _ResultsList(
                    response: response,
                    lang: lang,
                    l10n: l10n,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _typeLabel(SearchType type, AppLocalizations l10n) {
    switch (type) {
      case SearchType.all:
        return l10n.commonAll;
      case SearchType.professionals:
        return l10n.favoritesFilterProfessionals;
      case SearchType.stores:
        return l10n.favoritesFilterStores;
      case SearchType.products:
        return l10n.searchTypeProducts;
      case SearchType.skills:
        return l10n.favoritesFilterSkills;
    }
  }
}

// ─── Results List ───────────────────────────────────────────────────

class _ResultsList extends StatelessWidget {
  final SearchResponse response;
  final String lang;
  final AppLocalizations l10n;

  const _ResultsList({
    required this.response,
    required this.lang,
    required this.l10n,
  });

  // Keep the intro stagger snappy: at most 6 items get a cascading delay
  // of 30ms each, capped at 150ms. Items past that threshold (typically
  // off-screen and lazy-built by the sliver) appear instantly so scrolling
  // never reveals "waiting" items.
  static const int _maxStaggerCount = 6;
  static const int _staggerStepMs = 30;
  static const int _baseItemDelayMs = 80;

  Duration _itemDelay(int localIndex) {
    final stepped = localIndex < _maxStaggerCount
        ? _baseItemDelayMs + localIndex * _staggerStepMs
        : 0;
    return Duration(milliseconds: stepped);
  }

  @override
  Widget build(BuildContext context) {
    final slivers = <Widget>[];

    if (response.professionals.isNotEmpty) {
      slivers.add(_sectionHeaderSliver(
        title: l10n.favoritesFilterProfessionals,
        count: response.professionals.length,
        delayMs: 0,
      ));
      slivers.add(
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              return Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.md,
                ),
                child: AnimatedEntrance(
                  delay: _itemDelay(i),
                  child: _ProfessionalCard(
                    pro: response.professionals[i],
                    lang: lang,
                  ),
                ),
              );
            },
            childCount: response.professionals.length,
          ),
        ),
      );
    }

    if (response.stores.isNotEmpty) {
      slivers.add(_sectionHeaderSliver(
        title: l10n.favoritesFilterStores,
        count: response.stores.length,
        delayMs: 0,
      ));
      slivers.add(
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              return Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.md,
                ),
                child: AnimatedEntrance(
                  delay: _itemDelay(i),
                  child: _StoreCard(
                    store: response.stores[i],
                    lang: lang,
                  ),
                ),
              );
            },
            childCount: response.stores.length,
          ),
        ),
      );
    }

    if (response.products.isNotEmpty) {
      slivers.add(_sectionHeaderSliver(
        title: l10n.searchTypeProducts,
        count: response.products.length,
        delayMs: 0,
      ));
      slivers.add(
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.72,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              return AnimatedEntrance(
                delay: _itemDelay(i),
                child: _ProductCard(
                  product: response.products[i],
                  lang: lang,
                ),
              );
            },
            childCount: response.products.length,
          ),
        ),
      );
    }

    if (response.skills.isNotEmpty) {
      slivers.add(_sectionHeaderSliver(
        title: l10n.favoritesFilterSkills,
        count: response.skills.length,
        delayMs: 0,
      ));
      slivers.add(
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSpacing.md,
            mainAxisSpacing: AppSpacing.md,
            childAspectRatio: 0.78,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) {
              return AnimatedEntrance(
                delay: _itemDelay(i),
                child: _SkillCard(
                  skill: response.skills[i],
                  lang: lang,
                ),
              );
            },
            childCount: response.skills.length,
          ),
        ),
      );
    }

    slivers.add(const SliverToBoxAdapter(
      child: SizedBox(height: AppSpacing.xl),
    ));

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenPadding,
          ),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
      ],
    );
  }

  Widget _sectionHeaderSliver({
    required String title,
    required int count,
    required int delayMs,
  }) {
    return SliverToBoxAdapter(
      child: _SectionHeader(
        title: title,
        count: count,
        delayMs: delayMs,
      ),
    );
  }
}

// ─── Section Header ─────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final int delayMs;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.delayMs,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedEntrance(
      delay: Duration(milliseconds: delayMs),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(
          top: AppSpacing.base,
          bottom: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Shared Card Chrome ─────────────────────────────────────────────

BoxDecoration _cardDecoration() => BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      border: Border.all(color: AppColors.divider, width: 1),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0A000000),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    );

Widget _ratingPill(ThemeData theme, double value, {bool emphasized = false}) {
  return Container(
    padding: const EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.sm,
      vertical: 4,
    ),
    decoration: BoxDecoration(
      color: AppColors.warning.withOpacity(emphasized ? 0.16 : 0.12),
      borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(LucideIcons.star, size: 12, color: AppColors.warning),
        const SizedBox(width: 4),
        Text(
          value.toStringAsFixed(1),
          style: theme.textTheme.labelSmall?.copyWith(
            color: AppColors.warning,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

// ─── Professional Card ─────────────────────────────────────────────

class _ProfessionalCard extends StatelessWidget {
  final NearbyProfessionalModel pro;
  final String lang;

  const _ProfessionalCard({required this.pro, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarUrl = pro.user.avatarUrl;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.professionalDetailFor(pro.id.toString()),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          decoration: _cardDecoration(),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                    image: avatarUrl.isNotEmpty
                        ? DecorationImage(
                            image: AppCachedImageProvider(avatarUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  alignment: Alignment.center,
                  child: avatarUrl.isEmpty
                      ? Text(
                          pro.user.fullName.isNotEmpty
                              ? pro.user.fullName
                                  .substring(0, 1)
                                  .toUpperCase()
                              : '?',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pro.user.fullName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        pro.specialtyLabel(lang),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          if (pro.avgRating > 0)
                            _ratingPill(theme, pro.avgRating),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? LucideIcons.chevronLeft
                      : LucideIcons.chevronRight,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Store Card ────────────────────────────────────────────────────

class _StoreCard extends StatelessWidget {
  final StoreModel store;
  final String lang;

  const _StoreCard({required this.store, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final logoUrl = store.logoUrl;
    final description = store.description(lang) ?? '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.marketplaceStoreDetailFor(store.slug),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          decoration: _cardDecoration(),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(AppSpacing.md),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  child: Container(
                    width: 64,
                    height: 64,
                    color: AppColors.accentLight,
                    alignment: Alignment.center,
                    child: logoUrl.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: logoUrl,
                            fit: BoxFit.cover,
                          )
                        : Text(
                            store.initials,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.name(lang),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          if (store.avgRating > 0)
                            _ratingPill(theme, store.avgRating),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? LucideIcons.chevronLeft
                      : LucideIcons.chevronRight,
                  size: 18,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Product Card (grid) ───────────────────────────────────────────

class _ProductCard extends StatelessWidget {
  final ProductModel product;
  final String lang;

  const _ProductCard({required this.product, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = product.primaryImageUrl;
    final subtitle = product.store != null
        ? product.store!.name(lang)
        : (product.category?.name(lang) ?? '');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.marketplaceProductDetailFor(product.slug),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          decoration: _cardDecoration(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    color: AppColors.background,
                    alignment: Alignment.center,
                    child: imageUrl.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.cover,
                          )
                        : const Icon(
                            LucideIcons.package,
                            size: 32,
                            color: AppColors.textTertiary,
                          ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.name(lang),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 6),
                      if (product.price != null)
                        Text(
                          '\$${product.price!.toStringAsFixed(0)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Skill Card (grid) ─────────────────────────────────────────────

class _SkillCard extends StatelessWidget {
  final SkillShowcaseModel skill;
  final String lang;

  const _SkillCard({required this.skill, required this.lang});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final coverUrl = skill.coverImageUrl;
    final owner = skill.ownerName != '?' ? skill.ownerName : '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.skillShowcaseDetailFor(skill.id.toString()),
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Ink(
          decoration: _cardDecoration(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Stack(
                  children: [
                    AspectRatio(
                      aspectRatio: 4 / 3,
                      child: Container(
                        color: AppColors.accentLight,
                        alignment: Alignment.center,
                        child: coverUrl.isNotEmpty
                            ? AppNetworkImage(
                                imageUrl: coverUrl,
                                fit: BoxFit.cover,
                              )
                            : const Icon(
                                LucideIcons.sparkles,
                                size: 32,
                                color: AppColors.accent,
                              ),
                      ),
                    ),
                    if (skill.avgRating > 0)
                      PositionedDirectional(
                        top: AppSpacing.sm,
                        end: AppSpacing.sm,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface.withOpacity(0.95),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusPill),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                LucideIcons.star,
                                size: 12,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                skill.avgRating.toStringAsFixed(1),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        skill.title(lang),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          height: 1.25,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (owner.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          owner,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Empty Prompt (before typing) ───────────────────────────────────

class _EmptyPrompt extends StatelessWidget {
  final AppLocalizations l10n;
  const _EmptyPrompt({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: AnimatedEntrance(
        delay: const Duration(milliseconds: 160),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.search,
              size: 56,
              color: AppColors.textTertiary.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              l10n.searchPromptTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.searchPromptSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── No Results ─────────────────────────────────────────────────────

class _NoResults extends StatelessWidget {
  final AppLocalizations l10n;
  const _NoResults({required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: AnimatedEntrance(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.searchX,
              size: 56,
              color: AppColors.textTertiary.withOpacity(0.5),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              l10n.searchNoResults,
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.searchNoResultsSubtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Error View ─────────────────────────────────────────────────────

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
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.error,
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              context.l10n.commonError,
              style: theme.textTheme.titleLarge,
            ),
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

// ─── Shimmer Loading ────────────────────────────────────────────────

class _SearchShimmer extends StatelessWidget {
  const _SearchShimmer();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.base,
        ),
        children: List.generate(
          6,
          (_) => const Padding(
            padding: EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                ShimmerBox(width: 48, height: 48, radius: 24),
                SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 14, width: 160, radius: 7),
                      SizedBox(height: 6),
                      ShimmerBox(height: 10, width: 100, radius: 5),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
