import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/config/api_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/order_status.dart';
import '../data/models/service_request_model.dart';
import '../data/service_request_repository.dart';
import '../providers/service_request_provider.dart';

enum _OrderFilter { all, active, completed, cancelled }

class MyOrdersScreen extends ConsumerStatefulWidget {
  const MyOrdersScreen({super.key});

  @override
  ConsumerState<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends ConsumerState<MyOrdersScreen> {
  _OrderFilter _filter = _OrderFilter.all;
  bool _initiatingChat = false;

  Future<void> _openChat(ServiceRequestModel order) async {
    if (_initiatingChat) return;
    setState(() => _initiatingChat = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.initiateChat(order.uuid);
    if (!mounted) return;
    setState(() => _initiatingChat = false);
    result.when(
      success: (conversation) {
        final uuid = conversation.uuid;
        if (uuid.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.l10n.orderChatErrorGeneric)),
          );
          return;
        }
        context.push(AppRoutes.chatRoomFor(uuid));
      },
      failure: (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      },
    );
  }

  bool _matchesFilter(ServiceRequestModel order) {
    final status = order.status;
    switch (_filter) {
      case _OrderFilter.all:
        return true;
      case _OrderFilter.active:
        // The "active" tab covers everything in flight on the customer side
        // — pending hasn't been picked up yet, the rest are post-acceptance.
        return status == OrderStatus.pending || status.isActive;
      case _OrderFilter.completed:
        return status == OrderStatus.completed;
      case _OrderFilter.cancelled:
        return status == OrderStatus.cancelled ||
            status == OrderStatus.rejected;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isProfessional =
        ref.watch(authStateProvider).currentUser?.isProfessional ?? false;
    final ordersProvider = isProfessional
        ? myProfessionalOrdersProvider
        : myCustomerOrdersProvider;
    final ordersAsync = ref.watch(ordersProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.myOrdersTitle),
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
                        label: l10n.ordersFilterAll,
                        active: _filter == _OrderFilter.all,
                        onTap: () =>
                            setState(() => _filter = _OrderFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.ordersFilterActive,
                        active: _filter == _OrderFilter.active,
                        onTap: () =>
                            setState(() => _filter = _OrderFilter.active),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.ordersFilterCompleted,
                        active: _filter == _OrderFilter.completed,
                        onTap: () =>
                            setState(() => _filter = _OrderFilter.completed),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: l10n.ordersFilterCancelled,
                        active: _filter == _OrderFilter.cancelled,
                        onTap: () =>
                            setState(() => _filter = _OrderFilter.cancelled),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  ref.invalidate(ordersProvider);
                  await ref.read(ordersProvider.future);
                },
                child: ordersAsync.when(
                  loading: () => const _OrdersLoading(),
                  error: (e, _) => _OrdersError(
                    message: l10n.ordersErrorTitle,
                    onRetry: () => ref.invalidate(ordersProvider),
                  ),
                  data: (orders) {
                    final visible = orders.where(_matchesFilter).toList();
                    if (visible.isEmpty) {
                      return _OrdersEmpty(message: l10n.ordersEmpty);
                    }
                    return ListView.builder(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.lg,
                      ),
                      itemCount: visible.length,
                      itemBuilder: (context, i) {
                        final order = visible[i];
                        return AnimatedEntrance(
                          key: ValueKey('order-${order.uuid}'),
                          delay: Duration(milliseconds: 80 + (i * 60)),
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: AppSpacing.md,
                            ),
                            child: _OrderCard(
                              order: order,
                              isProfessional: isProfessional,
                              onTap: () => context.push(
                                AppRoutes.orderDetailFor(order.uuid),
                              ),
                              onChatTap: () => _openChat(order),
                              onRateTap: () => context.push(
                                AppRoutes.reviewFor(order.uuid),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersLoading extends StatelessWidget {
  const _OrdersLoading();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      children: const [
        SizedBox(height: 80),
        Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrdersError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _OrdersError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        80,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      children: [
        Icon(
          LucideIcons.alertCircle,
          size: 40,
          color: AppColors.error,
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: GestureDetector(
            onTap: onRetry,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                l10n.commonRetry,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrdersEmpty extends StatelessWidget {
  final String message;

  const _OrdersEmpty({required this.message});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        80,
        AppSpacing.screenPadding,
        AppSpacing.lg,
      ),
      children: [
        const Icon(
          LucideIcons.inbox,
          size: 44,
          color: AppColors.textTertiary,
        ),
        const SizedBox(height: 12),
        Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textTertiary,
          ),
        ),
      ],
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

class _OrderCard extends StatelessWidget {
  final ServiceRequestModel order;
  final bool isProfessional;
  final VoidCallback onTap;
  final VoidCallback onChatTap;
  final VoidCallback onRateTap;

  const _OrderCard({
    required this.order,
    required this.isProfessional,
    required this.onTap,
    required this.onChatTap,
    required this.onRateTap,
  });

  (String, Color, Color) _statusInfo(AppLocalizations l10n) {
    switch (order.status) {
      case OrderStatus.pending:
        return (
          l10n.orderStatusPending,
          AppColors.warning.withValues(alpha: 0.12),
          AppColors.warning,
        );
      case OrderStatus.accepted:
        return (
          l10n.orderStatusAccepted,
          AppColors.info.withValues(alpha: 0.12),
          AppColors.info,
        );
      case OrderStatus.onTheWay:
        return (
          l10n.orderStatusOnTheWay,
          AppColors.info.withValues(alpha: 0.12),
          AppColors.info,
        );
      case OrderStatus.arrived:
        return (
          l10n.orderStatusArrived,
          AppColors.info.withValues(alpha: 0.12),
          AppColors.info,
        );
      case OrderStatus.inProgress:
        return (
          l10n.orderStatusInProgress,
          AppColors.info.withValues(alpha: 0.12),
          AppColors.info,
        );
      case OrderStatus.completed:
        return (
          l10n.orderStatusCompleted,
          AppColors.success.withValues(alpha: 0.12),
          AppColors.success,
        );
      case OrderStatus.cancelled:
        return (
          l10n.orderStatusCancelled,
          AppColors.error.withValues(alpha: 0.12),
          AppColors.error,
        );
      case OrderStatus.rejected:
        return (
          l10n.orderStatusRejected,
          AppColors.error.withValues(alpha: 0.12),
          AppColors.error,
        );
    }
  }

  String _formatRelative(DateTime? date, AppLocalizations l10n) {
    if (date == null) return '';
    final diff = DateTime.now().difference(date.toLocal());
    if (diff.inMinutes < 1) return l10n.orderTimeJustNow;
    if (diff.inMinutes < 60) return l10n.orderTimeMinutesAgo(diff.inMinutes);
    if (diff.inHours < 24) return l10n.orderTimeHoursAgo(diff.inHours);
    return l10n.orderTimeDaysAgo(diff.inDays);
  }

  String _formatAmount(num? amount) {
    if (amount == null) return '0';
    final str = amount.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
      buf.write(str[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final langCode = Localizations.localeOf(context).languageCode;
    final (statusLabel, bgColor, fgColor) = _statusInfo(l10n);
    final isCancelled = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.rejected;
    // Pros look at the customer, customers look at the professional.
    final counterpartyName = isProfessional
        ? (order.customer?.fullName ?? '—')
        : (order.professional?.fullName ?? '—');
    final categoryName = order.category?.name(langCode);
    final address = order.customerLocation?.address;
    final timeLabel = _formatRelative(order.timestamps.createdAt, l10n);
    final priceLabel = _formatAmount(order.effectivePrice);
    final showChatIcon = isProfessional && !order.status.isFinal;
    final hasImages = order.images.isNotEmpty;
    final hasAddress = address != null && address.isNotEmpty;
    // Customers can review a completed order exactly once. The professional
    // side never sees this CTA — reviews flow one direction in the current
    // API.
    final canRate = !isProfessional &&
        order.status == OrderStatus.completed &&
        order.review == null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.dDivider : AppColors.divider,
            width: 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            isProfessional
                                ? LucideIcons.user
                                : LucideIcons.briefcase,
                            size: 12,
                            color: AppColors.textTertiary,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              counterpartyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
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
                const SizedBox(width: AppSpacing.sm),
                if (showChatIcon) ...[
                  _ChatIconButton(onTap: onChatTap),
                  const SizedBox(width: AppSpacing.sm),
                ],
                _StatusBadge(label: statusLabel, bg: bgColor, fg: fgColor),
              ],
            ),
            if (categoryName != null && categoryName.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              _CategoryPill(name: categoryName, isDark: isDark),
            ],
            if (hasImages) ...[
              const SizedBox(height: AppSpacing.md),
              _PhotoStrip(images: order.images, l10n: l10n),
            ],
            if (hasAddress) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Icon(
                    LucideIcons.mapPin,
                    size: 13,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Container(
              height: 1,
              color: isDark ? AppColors.dDivider : AppColors.divider,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Icon(
                  LucideIcons.clock,
                  size: 13,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: 4),
                Text(
                  timeLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
                const Spacer(),
                Text(
                  l10n.orderPriceIqd(priceLabel),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: isCancelled
                        ? AppColors.primaryDark.withValues(alpha: 0.45)
                        : AppColors.primaryDark,
                    decoration:
                        isCancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? LucideIcons.chevronLeft
                      : LucideIcons.chevronRight,
                  size: 16,
                  color: AppColors.textTertiary,
                ),
              ],
            ),
            if (canRate) ...[
              const SizedBox(height: AppSpacing.md),
              _RateCta(
                label: l10n.orderRateNow,
                onTap: onRateTap,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RateCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RateCta({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.star, size: 15, color: Colors.white),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String name;
  final bool isDark;

  const _CategoryPill({required this.name, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dBackground : AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.layoutGrid,
            size: 11,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 5),
          Text(
            name,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoStrip extends StatelessWidget {
  final List<String> images;
  final AppLocalizations l10n;

  static const int _maxVisible = 3;

  const _PhotoStrip({required this.images, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final visible = images.take(_maxVisible).toList();
    final overflow = images.length - visible.length;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          for (int i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AppNetworkImage(
                      imageUrl: visible[i].startsWith('http')
                          ? visible[i]
                          : ApiConfig.imageUrl(visible[i]),
                      fit: BoxFit.cover,
                    ),
                    if (i == visible.length - 1 && overflow > 0)
                      Container(
                        color: Colors.black.withValues(alpha: 0.45),
                        alignment: Alignment.center,
                        child: Text(
                          l10n.orderPhotosMore(overflow),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatIconButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ChatIconButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.messageCircle,
          size: 18,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;

  const _StatusBadge({
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: fg,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
