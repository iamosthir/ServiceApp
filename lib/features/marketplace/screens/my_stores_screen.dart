import 'dart:math';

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

class MyStoresScreen extends ConsumerWidget {
  const MyStoresScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final storesAsync = ref.watch(myStoresProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Header(l10n: l10n, theme: theme),
            Expanded(
              child: storesAsync.when(
                loading: () => const _ShimmerLoading(),
                error: (error, _) => _ErrorState(
                  message: l10n.commonError,
                  onRetry: () => ref.invalidate(myStoresProvider),
                ),
                data: (stores) {
                  if (stores.isEmpty) {
                    return _EmptyState(l10n: l10n, theme: theme);
                  }
                  return _StoresContent(stores: stores);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header ──────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;

  const _Header({required this.l10n, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 6),
          IconButton(
            icon: Icon(
              isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
              size: 24,
              color: theme.textTheme.bodyLarge?.color,
            ),
            onPressed: () => context.pop(),
            splashRadius: 22,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              l10n.myStoresTitle,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: Material(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => context.push(AppRoutes.marketplaceCreateStore),
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    LucideIcons.plus,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Main content ────────────────────────────────────────────────────────

class _StoresContent extends ConsumerWidget {
  final List<StoreModel> stores;

  const _StoresContent({required this.stores});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final filteredAsync = ref.watch(filteredMyStoresProvider);
    final filteredStores = filteredAsync.valueOrNull ?? stores;
    final langCode = Localizations.localeOf(context).languageCode;

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => ref.read(myStoresProvider.notifier).refresh(),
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
            child: _SummaryStats(l10n: l10n, theme: theme),
          ),
          const SizedBox(height: AppSpacing.base),

          // Filter chips
          AnimatedEntrance(
            delay: const Duration(milliseconds: 80),
            child: _FilterChips(l10n: l10n, allCount: stores.length),
          ),
          const SizedBox(height: AppSpacing.base),

          // Store cards
          ...filteredStores.asMap().entries.map((entry) {
            final index = entry.key;
            final store = entry.value;
            return AnimatedEntrance(
              delay: Duration(milliseconds: 160 + (index * 80)),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: 14,
                ),
                child: _StoreCard(
                  store: store,
                  langCode: langCode,
                  l10n: l10n,
                  theme: theme,
                ),
              ),
            );
          }),

          // Add new store card
          AnimatedEntrance(
            delay: Duration(
              milliseconds: 160 + (filteredStores.length * 80),
            ),
            child: _AddStoreCard(l10n: l10n),
          ),
          const SizedBox(height: AppSpacing.md),

          // Tips footer
          AnimatedEntrance(
            delay: Duration(
              milliseconds: 240 + (filteredStores.length * 80),
            ),
            child: _TipsFooter(l10n: l10n, theme: theme),
          ),
        ],
      ),
    );
  }
}

// ─── Summary stats ───────────────────────────────────────────────────────

class _SummaryStats extends ConsumerWidget {
  final AppLocalizations l10n;
  final ThemeData theme;

  const _SummaryStats({required this.l10n, required this.theme});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final counts = ref.watch(myStoresCountsProvider);
    return Row(
      children: [
        _StatCard(
          value: counts.total,
          label: l10n.myStoresTotal,
          color: AppColors.primary,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: counts.active,
          label: l10n.myStoresActive,
          color: AppColors.success,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: counts.pending,
          label: l10n.myStoresPending,
          color: AppColors.warning,
          theme: theme,
        ),
        const SizedBox(width: AppSpacing.sm),
        _StatCard(
          value: counts.rejected,
          label: l10n.myStoresRejected,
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
                color: isDark ? AppColors.dTextTertiary : AppColors.textTertiary,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Filter chips ────────────────────────────────────────────────────────

class _FilterChips extends ConsumerWidget {
  final AppLocalizations l10n;
  final int allCount;

  const _FilterChips({required this.l10n, required this.allCount});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(myStoreFilterProvider);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Chip(
            label: l10n.myStoresFilterAll(allCount),
            active: selected == MyStoreFilter.all,
            onTap: () =>
                ref.read(myStoreFilterProvider.notifier).state =
                    MyStoreFilter.all,
          ),
          const SizedBox(width: AppSpacing.sm),
          _Chip(
            label: l10n.myStoresFilterActive,
            active: selected == MyStoreFilter.active,
            onTap: () =>
                ref.read(myStoreFilterProvider.notifier).state =
                    MyStoreFilter.active,
          ),
          const SizedBox(width: AppSpacing.sm),
          _Chip(
            label: l10n.myStoresFilterPending,
            active: selected == MyStoreFilter.pending,
            onTap: () =>
                ref.read(myStoreFilterProvider.notifier).state =
                    MyStoreFilter.pending,
          ),
          const SizedBox(width: AppSpacing.sm),
          _Chip(
            label: l10n.myStoresFilterRejected,
            active: selected == MyStoreFilter.rejected,
            onTap: () =>
                ref.read(myStoreFilterProvider.notifier).state =
                    MyStoreFilter.rejected,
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

  const _Chip({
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
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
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

// ─── Store card ──────────────────────────────────────────────────────────

class _StoreCard extends StatelessWidget {
  final StoreModel store;
  final String langCode;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _StoreCard({
    required this.store,
    required this.langCode,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final borderColor = switch (store.approvalStatus) {
      StoreApprovalStatus.pending =>
        AppColors.warning.withValues(alpha: 0.2),
      StoreApprovalStatus.rejected =>
        AppColors.error.withValues(alpha: 0.2),
      StoreApprovalStatus.approved => Colors.transparent,
    };

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: borderColor != Colors.transparent
            ? Border.all(color: borderColor, width: 1.5)
            : null,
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
        children: [
          _CoverSection(store: store),
          _ContentSection(
            store: store,
            langCode: langCode,
            l10n: l10n,
            theme: theme,
          ),
        ],
      ),
    );
  }
}

// ─── Cover gradient ──────────────────────────────────────────────────────

class _CoverSection extends StatelessWidget {
  final StoreModel store;

  const _CoverSection({required this.store});

  @override
  Widget build(BuildContext context) {
    final gradient = _gradientForStatus(store.approvalStatus);
    final opacity =
        store.approvalStatus == StoreApprovalStatus.rejected ? 0.85 : 1.0;

    return SizedBox(
      height: 100,
      child: Stack(
        children: [
          // Cover image or gradient
          Positioned.fill(
            child: Opacity(
              opacity: opacity,
              child: store.coverImageUrl.isNotEmpty
                  ? AppNetworkImage(
                      imageUrl: store.coverImageUrl,
                      fit: BoxFit.cover,
                    )
                  : Container(decoration: BoxDecoration(gradient: gradient)),
            ),
          ),
          // Decorative circles
          PositionedDirectional(
            top: -20,
            end: -10,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -30,
            start: 20,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          // Status badge
          PositionedDirectional(
            top: 12,
            end: 12,
            child: _StatusBadge(status: store.approvalStatus),
          ),
        ],
      ),
    );
  }

  LinearGradient _gradientForStatus(StoreApprovalStatus status) {
    return switch (status) {
      StoreApprovalStatus.approved => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD1FAE5), Color(0xFF6EE7B7), Color(0xFF14A76C)],
        ),
      StoreApprovalStatus.pending => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEF3C7), Color(0xFFFDE68A), Color(0xFFF59E0B)],
        ),
      StoreApprovalStatus.rejected => const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEE2E2), Color(0xFFFCA5A5), Color(0xFFEF4444)],
        ),
    };
  }
}

// ─── Status badge ────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final StoreApprovalStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (color, label, icon) = switch (status) {
      StoreApprovalStatus.approved => (
          AppColors.success,
          l10n.myStoresStatusActive,
          null as Widget?,
        ),
      StoreApprovalStatus.pending => (
          AppColors.warning,
          l10n.myStoresStatusUnderReview,
          null as Widget?,
        ),
      StoreApprovalStatus.rejected => (
          AppColors.error,
          l10n.myStoresStatusRejected,
          Icon(LucideIcons.xCircle, size: 12, color: AppColors.error),
        ),
    };

    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon,
            const SizedBox(width: 5),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Content section ─────────────────────────────────────────────────────

class _ContentSection extends StatelessWidget {
  final StoreModel store;
  final String langCode;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _ContentSection({
    required this.store,
    required this.langCode,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _colorForStatus(store.approvalStatus);

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo + name row
          _LogoAndName(
            store: store,
            langCode: langCode,
            theme: theme,
            statusColor: statusColor,
          ),
          const SizedBox(height: 12),

          // Status-specific content
          if (store.approvalStatus == StoreApprovalStatus.approved)
            _ActiveContent(
              store: store,
              l10n: l10n,
              theme: theme,
            ),
          if (store.approvalStatus == StoreApprovalStatus.pending)
            _PendingContent(
              store: store,
              l10n: l10n,
              theme: theme,
            ),
          if (store.approvalStatus == StoreApprovalStatus.rejected)
            _RejectedContent(
              store: store,
              l10n: l10n,
              theme: theme,
            ),
        ],
      ),
    );
  }

  Color _colorForStatus(StoreApprovalStatus status) {
    return switch (status) {
      StoreApprovalStatus.approved => AppColors.primary,
      StoreApprovalStatus.pending => AppColors.warning,
      StoreApprovalStatus.rejected => AppColors.error,
    };
  }
}

// ─── Logo + name ─────────────────────────────────────────────────────────

class _LogoAndName extends StatelessWidget {
  final StoreModel store;
  final String langCode;
  final ThemeData theme;
  final Color statusColor;

  const _LogoAndName({
    required this.store,
    required this.langCode,
    required this.theme,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final govName = store.governorate?.name(langCode) ?? '';
    final typeName = _storeTypeLabel(context, store.storeType);
    final subtitle =
        [typeName, if (govName.isNotEmpty) govName].join(' \u00b7 ');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 68),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.name(langCode),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.dTextTertiary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        // Overlapping logo
        PositionedDirectional(
          top: -42,
          start: 0,
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: isDark ? AppColors.dSurface : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark ? AppColors.dSurface : AppColors.surface,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: store.logoUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: store.logoUrl,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.circular(13),
                  )
                : Center(
                    child: Icon(
                      LucideIcons.shoppingBag,
                      size: 28,
                      color: statusColor,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  String _storeTypeLabel(BuildContext context, StoreType type) {
    final l10n = context.l10n;
    return switch (type) {
      StoreType.handmade => l10n.marketplaceTypeHandmade,
      StoreType.nonHandmade => l10n.marketplaceTypeNonHandmade,
      StoreType.mixed => l10n.marketplaceTypeMixed,
    };
  }
}

// ─── Active store content ────────────────────────────────────────────────

class _ActiveContent extends StatelessWidget {
  final StoreModel store;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _ActiveContent({
    required this.store,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Stats row
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: 10,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _StatItem(
                    value: '${store.totalProducts}',
                    label: l10n.marketplaceStatProducts,
                  ),
                ),
                Container(
                  width: 1,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
                Expanded(
                  child: _StatItem(
                    value: store.avgRating > 0
                        ? store.avgRating.toStringAsFixed(1)
                        : '-',
                    label: l10n.marketplaceStatRating,
                    showStar: store.avgRating > 0,
                  ),
                ),
                Container(
                  width: 1,
                  color: AppColors.primary.withValues(alpha: 0.2),
                ),
                Expanded(
                  child: _StatItem(
                    value: '${store.totalSales}',
                    label: l10n.marketplaceStatSales,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Action buttons
        Row(
          children: [
            Expanded(
              child: _CardActionButton(
                label: l10n.commonEdit,
                icon: LucideIcons.edit3,
                onTap: () => context.push(
                  AppRoutes.marketplaceEditStore,
                  extra: store,
                ),
                variant: _ActionVariant.outline,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresAddProduct,
                icon: LucideIcons.plusCircle,
                onTap: () => context.push(
                  AppRoutes.marketplaceAddProductFor(store.slug),
                ),
                variant: _ActionVariant.accent,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresShowStore,
                icon: LucideIcons.eye,
                onTap: () => context
                    .push(AppRoutes.marketplaceStoreDetailFor(store.slug)),
                variant: _ActionVariant.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final bool showStar;

  const _StatItem({
    required this.value,
    required this.label,
    this.showStar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showStar) ...[
              const Icon(LucideIcons.star, size: 12, color: AppColors.star),
              const SizedBox(width: 4),
            ],
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

// ─── Pending store content ───────────────────────────────────────────────

class _PendingContent extends StatelessWidget {
  final StoreModel store;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _PendingContent({
    required this.store,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Review info box
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.warning.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsetsDirectional.only(top: 1),
                child: Icon(
                  LucideIcons.clock,
                  size: 18,
                  color: AppColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myStoresAwaitingReview,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9A5A20),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.myStoresSubmittedAgo,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF9A5A20),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Action buttons
        Row(
          children: [
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresEditSubmission,
                icon: LucideIcons.edit3,
                onTap: () => context.push(
                  AppRoutes.marketplaceEditStore,
                  extra: store,
                ),
                variant: _ActionVariant.outline,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresShowStore,
                icon: LucideIcons.eye,
                onTap: () => context
                    .push(AppRoutes.marketplaceStoreDetailFor(store.slug)),
                variant: _ActionVariant.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ─── Rejected store content ──────────────────────────────────────────────

class _RejectedContent extends ConsumerWidget {
  final StoreModel store;
  final AppLocalizations l10n;
  final ThemeData theme;

  const _RejectedContent({
    required this.store,
    required this.l10n,
    required this.theme,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Rejection reason box
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsetsDirectional.only(top: 1),
                child: Icon(
                  LucideIcons.alertCircle,
                  size: 18,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myStoresRejectionReason,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                    if (store.rejectionReason != null &&
                        store.rejectionReason!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        store.rejectionReason!,
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.brightness == Brightness.dark
                              ? AppColors.dTextSecondary
                              : AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // Action buttons
        Row(
          children: [
            Expanded(
              child: _CardActionButton(
                label: l10n.commonDelete,
                icon: LucideIcons.trash2,
                onTap: () => _confirmDelete(context, ref),
                variant: _ActionVariant.errorOutline,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresShowStore,
                icon: LucideIcons.eye,
                onTap: () => context
                    .push(AppRoutes.marketplaceStoreDetailFor(store.slug)),
                variant: _ActionVariant.outline,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _CardActionButton(
                label: l10n.myStoresFixResubmit,
                icon: LucideIcons.refreshCw,
                onTap: () => context.push(
                  AppRoutes.marketplaceEditStore,
                  extra: store,
                ),
                variant: _ActionVariant.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.commonDelete),
        content: Text(
          '${l10n.commonConfirm}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ref.read(myStoresProvider.notifier).deleteStore(store.id);
            },
            child: Text(
              l10n.commonDelete,
              style: const TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Card action button ──────────────────────────────────────────────────

enum _ActionVariant { primary, outline, errorOutline, accent }

class _CardActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final _ActionVariant variant;

  const _CardActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.variant,
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor, borderColor, shadow) = switch (variant) {
      _ActionVariant.primary => (
          AppColors.primary,
          Colors.white,
          Colors.transparent,
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ),
      _ActionVariant.outline => (
          Colors.transparent,
          AppColors.textPrimary,
          AppColors.divider,
          const BoxShadow(color: Colors.transparent),
        ),
      _ActionVariant.errorOutline => (
          Colors.transparent,
          AppColors.error,
          AppColors.error,
          const BoxShadow(color: Colors.transparent),
        ),
      _ActionVariant.accent => (
          AppColors.accent,
          Colors.white,
          Colors.transparent,
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ),
    };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 40,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: borderColor != Colors.transparent
              ? Border.all(color: borderColor, width: 1.5)
              : null,
          boxShadow: shadow.color != Colors.transparent ? [shadow] : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: fgColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Add new store card ──────────────────────────────────────────────────

class _AddStoreCard extends StatelessWidget {
  final AppLocalizations l10n;

  const _AddStoreCard({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRoutes.marketplaceCreateStore),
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
              l10n.myStoresCreateNew,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.myStoresCreateNewSub,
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

// ─── Tips footer ─────────────────────────────────────────────────────────

class _TipsFooter extends StatelessWidget {
  final AppLocalizations l10n;
  final ThemeData theme;

  const _TipsFooter({required this.l10n, required this.theme});

  @override
  Widget build(BuildContext context) {
    final isDark = theme.brightness == Brightness.dark;
    final tips = [l10n.myStoresTip1, l10n.myStoresTip2, l10n.myStoresTip3];
    final tip = tips[Random().nextInt(tips.length)];

    return Container(
      padding: const EdgeInsetsDirectional.all(16),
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.sun,
              size: 18,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.myStoresQuickTip,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tip,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark
                        ? AppColors.dTextSecondary
                        : AppColors.textSecondary,
                    height: 1.5,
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

// ─── Empty state ─────────────────────────────────────────────────────────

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
                  LucideIcons.store,
                  size: 48,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              child: Text(
                l10n.myStoresEmptyTitle,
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
                l10n.myStoresEmptySubtitle,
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
                onTap: () =>
                    context.push(AppRoutes.marketplaceCreateStore),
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
                    l10n.myStoresCreateFirst,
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

// ─── Error state ─────────────────────────────────────────────────────────

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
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
              style: TextStyle(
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
                  AppLocalizations.of(context).commonRetry,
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

// ─── Shimmer loading ─────────────────────────────────────────────────────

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
          // Stat cards shimmer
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
          // Filter chips shimmer
          Row(
            children: List.generate(
              4,
              (_) => Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: ShimmerBox(width: 72, height: 36, radius: 16),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          // Store cards shimmer
          ...List.generate(
            3,
            (_) => Padding(
              padding: const EdgeInsetsDirectional.only(bottom: 14),
              child: ShimmerBox(height: 220, radius: 20),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Dashed border painter ───────────────────────────────────────────────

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
    final metrics = path.computeMetrics().toList();
    for (final metric in metrics) {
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
