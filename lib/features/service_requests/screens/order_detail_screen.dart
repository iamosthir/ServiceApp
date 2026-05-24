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

/// Full service-request detail surface reachable from both customer and
/// professional order lists. For professionals looking at a pending
/// request this screen also exposes the Accept / Reject / Chat actions
/// in a pinned bottom bar.
class OrderDetailScreen extends ConsumerStatefulWidget {
  final String orderUuid;

  const OrderDetailScreen({super.key, required this.orderUuid});

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
  bool _mutating = false;

  Future<void> _handleChat(ServiceRequestModel order) async {
    if (_mutating) return;
    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.initiateChat(order.uuid);
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (conversation) {
        final uuid = conversation.uuid;
        if (uuid.isEmpty) {
          _snack(context.l10n.orderChatErrorGeneric);
          return;
        }
        context.push(AppRoutes.chatRoomFor(uuid));
      },
      failure: (e) => _snack(e.toString()),
    );
  }

  Future<void> _handleAccept(ServiceRequestModel order) async {
    if (_mutating) return;
    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.acceptOrder(order.uuid);
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (accepted) {
        invalidateOrderCaches(ref, affectedUuid: accepted.uuid);
        _snack(context.l10n.orderDetailAcceptSuccess);
        final conversationUuid = accepted.conversation?.uuid;
        if (conversationUuid != null && conversationUuid.isNotEmpty) {
          context.push(AppRoutes.chatRoomFor(conversationUuid));
        }
      },
      failure: (e) => _snack(e.toString()),
    );
  }

  Future<void> _handleReject(ServiceRequestModel order) async {
    if (_mutating) return;
    final l10n = context.l10n;
    final reason = await _openReasonSheet(
      title: l10n.orderRejectDialogTitle,
      hint: l10n.orderRejectDialogHint,
      submitLabel: l10n.orderRejectDialogSubmit,
      requiredError: l10n.orderRejectReasonRequired,
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.rejectOrder(uuid: order.uuid, reason: reason.trim());
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: order.uuid);
        _snack(context.l10n.orderDetailRejectSuccess);
        if (context.canPop()) context.pop();
      },
      failure: (e) => _snack(e.toString()),
    );
  }

  Future<void> _handleAdvanceStatus(ServiceRequestModel order) async {
    if (_mutating) return;
    final next = _nextStatus(order.status);
    if (next == null) return;

    double? finalPrice;
    if (next == OrderStatus.completed) {
      final entered = await _openFinalPriceSheet(
        suggested: order.finalPrice ?? order.estimatedPrice,
      );
      if (entered == null || !mounted) return;
      finalPrice = entered;
    }

    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.updateStatus(
      uuid: order.uuid,
      status: next,
      finalPrice: finalPrice,
    );
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: order.uuid);
        _snack(context.l10n.orderDetailAdvanceSuccess);
      },
      failure: (e) => _snack(e.toString()),
    );
  }

  Future<void> _handleCancel(ServiceRequestModel order) async {
    if (_mutating) return;
    final l10n = context.l10n;
    final reason = await _openReasonSheet(
      title: l10n.orderCancelDialogTitle,
      hint: l10n.orderCancelDialogHint,
      submitLabel: l10n.orderCancelDialogSubmit,
      requiredError: l10n.orderCancelReasonRequired,
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.cancelOrder(uuid: order.uuid, reason: reason.trim());
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: order.uuid);
        _snack(context.l10n.orderDetailCancelSuccess);
        if (context.canPop()) context.pop();
      },
      failure: (e) => _snack(e.toString()),
    );
  }

  Future<String?> _openReasonSheet({
    required String title,
    required String hint,
    required String submitLabel,
    required String requiredError,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _ReasonSheet(
        title: title,
        hint: hint,
        submitLabel: submitLabel,
        requiredError: requiredError,
      ),
    );
  }

  Future<double?> _openFinalPriceSheet({double? suggested}) {
    return showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => _FinalPriceSheet(suggested: suggested),
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final orderAsync = ref.watch(orderDetailProvider(widget.orderUuid));
    final isProfessional =
        ref.watch(authStateProvider).currentUser?.isProfessional ?? false;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: orderAsync.when(
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubScreenHeader(title: l10n.orderDetailTitle),
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ],
          ),
          error: (e, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubScreenHeader(title: l10n.orderDetailTitle),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          LucideIcons.alertCircle,
                          size: 44,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          l10n.ordersErrorTitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: () => ref.invalidate(
                            orderDetailProvider(widget.orderUuid),
                          ),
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
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          data: (order) => _buildBody(
            context,
            l10n: l10n,
            order: order,
            isProfessional: isProfessional,
          ),
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required ServiceRequestModel order,
    required bool isProfessional,
  }) {
    final showProActions = isProfessional && !order.status.isFinal;
    // Customer-side quick chat: show an inline chat button on the party
    // card when there's an assigned professional and we're not in a
    // pending-pro-actions state.
    final showCustomerChat = !isProfessional &&
        order.professional != null &&
        !order.status.isFinal &&
        order.status != OrderStatus.pending;
    final canRate = !isProfessional &&
        order.status == OrderStatus.completed &&
        order.review == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SubScreenHeader(title: l10n.orderDetailTitle),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              ref.invalidate(orderDetailProvider(widget.orderUuid));
              await ref.read(orderDetailProvider(widget.orderUuid).future);
            },
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screenPadding,
                AppSpacing.xs,
                AppSpacing.screenPadding,
                showProActions ? 120 : AppSpacing.lg,
              ),
              children: [
                AnimatedEntrance(
                  delay: Duration.zero,
                  child: _HeroCard(order: order, l10n: l10n),
                ),
                if (canRate) ...[
                  const SizedBox(height: AppSpacing.md),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 40),
                    child: _RateOrderBanner(
                      label: l10n.orderRateNow,
                      onTap: () =>
                          context.push(AppRoutes.reviewFor(order.uuid)),
                    ),
                  ),
                ],
                if (!order.status.isFinal && order.status != OrderStatus.pending) ...[
                  const SizedBox(height: AppSpacing.md),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 60),
                    child: _ProgressStepper(status: order.status, l10n: l10n),
                  ),
                ],
                if (order.status.isActive) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 120),
                    child: _TrackLiveButton(
                      label: l10n.orderDetailTrackLive,
                      onTap: () => context
                          .push(AppRoutes.orderTrackingFor(order.uuid)),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.base),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 160),
                  child: _PartyCard(
                    title: isProfessional
                        ? l10n.orderDetailCustomer
                        : l10n.orderDetailProfessional,
                    user: isProfessional ? order.customer : order.professional,
                    onChat: showCustomerChat ? () => _handleChat(order) : null,
                  ),
                ),
                if (order.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 220),
                    child: _Section(
                      title: l10n.orderDetailDescription,
                      leadingIcon: LucideIcons.alignLeft,
                      child: Text(
                        order.description,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.55,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
                if (order.customerLocation?.address != null &&
                    order.customerLocation!.address!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 280),
                    child: _LocationCard(
                      address: order.customerLocation!.address!,
                      l10n: l10n,
                    ),
                  ),
                ],
                if (order.images.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 340),
                    child: _PhotosSection(images: order.images, l10n: l10n),
                  ),
                ],
                if ((order.notes ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _Section(
                      title: l10n.orderDetailNotes,
                      leadingIcon: LucideIcons.fileText,
                      child: Text(
                        order.notes!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.base),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 460),
                  child: _TimelineSection(
                    timestamps: order.timestamps,
                    l10n: l10n,
                  ),
                ),
                if ((order.rejectionReason ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 520),
                    child: _ReasonBanner(
                      title: l10n.orderDetailRejectionReason,
                      reason: order.rejectionReason!,
                      color: AppColors.error,
                    ),
                  ),
                ],
                if ((order.cancellationReason ?? '').isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 520),
                    child: _ReasonBanner(
                      title: l10n.orderDetailCancellationReason,
                      reason: order.cancellationReason!,
                      color: AppColors.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (showProActions)
          _ProActionBar(
            order: order,
            mutating: _mutating,
            onAccept: () => _handleAccept(order),
            onReject: () => _handleReject(order),
            onChat: () => _handleChat(order),
            onAdvance: () => _handleAdvanceStatus(order),
            onCancel: () => _handleCancel(order),
            l10n: l10n,
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Status helpers
// ---------------------------------------------------------------------------

({String label, Color color, IconData icon}) _statusMeta(
  OrderStatus status,
  AppLocalizations l10n,
) {
  switch (status) {
    case OrderStatus.pending:
      return (
        label: l10n.orderStatusPending,
        color: AppColors.warning,
        icon: LucideIcons.clock,
      );
    case OrderStatus.accepted:
      return (
        label: l10n.orderStatusAccepted,
        color: AppColors.info,
        icon: LucideIcons.checkCircle,
      );
    case OrderStatus.onTheWay:
      return (
        label: l10n.orderStatusOnTheWay,
        color: AppColors.info,
        icon: LucideIcons.navigation,
      );
    case OrderStatus.arrived:
      return (
        label: l10n.orderStatusArrived,
        color: AppColors.info,
        icon: LucideIcons.mapPin,
      );
    case OrderStatus.inProgress:
      return (
        label: l10n.orderStatusInProgress,
        color: AppColors.info,
        icon: LucideIcons.hammer,
      );
    case OrderStatus.completed:
      return (
        label: l10n.orderStatusCompleted,
        color: AppColors.success,
        icon: LucideIcons.checkCircle2,
      );
    case OrderStatus.cancelled:
      return (
        label: l10n.orderStatusCancelled,
        color: AppColors.error,
        icon: LucideIcons.xCircle,
      );
    case OrderStatus.rejected:
      return (
        label: l10n.orderStatusRejected,
        color: AppColors.error,
        icon: LucideIcons.xOctagon,
      );
  }
}

// ---------------------------------------------------------------------------
// Hero card — prominent status, title, category, price
// ---------------------------------------------------------------------------

class _HeroCard extends StatelessWidget {
  final ServiceRequestModel order;
  final AppLocalizations l10n;

  const _HeroCard({required this.order, required this.l10n});

  String _formatAmount(double? value) {
    if (value == null) return '—';
    final s = value.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final langCode = Localizations.localeOf(context).languageCode;
    final categoryName = order.category?.name(langCode) ?? '—';
    final meta = _statusMeta(order.status, l10n);
    final hasFinal = order.finalPrice != null;
    final priceLabel =
        hasFinal ? l10n.orderDetailFinalPrice : l10n.orderDetailEstPrice;
    final priceValue = l10n.orderPriceIqd(
      _formatAmount(hasFinal ? order.finalPrice : order.estimatedPrice),
    );

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusPill(meta: meta),
          const SizedBox(height: AppSpacing.md),
          Text(
            order.title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          _CategoryChip(name: categoryName),
          const SizedBox(height: AppSpacing.base),
          Container(
            height: 1,
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      priceLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textTertiary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      priceValue,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.dPrimary
                            : AppColors.primaryDark,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.dPrimaryLight
                      : AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  LucideIcons.wallet,
                  size: 20,
                  color: isDark ? AppColors.dPrimary : AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final ({String label, Color color, IconData icon}) meta;

  const _StatusPill({required this.meta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 12, 6),
      decoration: BoxDecoration(
        color: meta.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(meta.icon, size: 14, color: meta.color),
          const SizedBox(width: 6),
          Text(
            meta.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: meta.color,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String name;

  const _CategoryChip({required this.name});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(10, 5, 12, 5),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dBackground : AppColors.background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.layoutGrid,
            size: 12,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Progress stepper — horizontal steps for non-terminal orders
// ---------------------------------------------------------------------------

class _ProgressStepper extends StatelessWidget {
  final OrderStatus status;
  final AppLocalizations l10n;

  const _ProgressStepper({required this.status, required this.l10n});

  static const List<OrderStatus> _flow = [
    OrderStatus.accepted,
    OrderStatus.onTheWay,
    OrderStatus.arrived,
    OrderStatus.completed,
  ];

  int _currentIndex() {
    switch (status) {
      case OrderStatus.pending:
        return -1;
      case OrderStatus.accepted:
        return 0;
      case OrderStatus.onTheWay:
        return 1;
      case OrderStatus.arrived:
      case OrderStatus.inProgress:
        return 2;
      case OrderStatus.completed:
        return 3;
      case OrderStatus.cancelled:
      case OrderStatus.rejected:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final active = _currentIndex();
    final baseColor = isDark ? AppColors.dDivider : AppColors.divider;

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.base,
        AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: baseColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int i = 0; i < _flow.length; i++) ...[
            Expanded(
              child: _StepItem(
                meta: _statusMeta(_flow[i], l10n),
                isDone: i <= active,
                isCurrent: i == active,
              ),
            ),
            if (i < _flow.length - 1)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 13),
                child: Container(
                  width: 20,
                  height: 2,
                  color: i < active
                      ? AppColors.primary
                      : baseColor,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final ({String label, Color color, IconData icon}) meta;
  final bool isDone;
  final bool isCurrent;

  const _StepItem({
    required this.meta,
    required this.isDone,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final circleColor = isDone
        ? (isCurrent ? AppColors.primary : AppColors.primary)
        : (isDark ? AppColors.dBackground : AppColors.background);
    final iconColor = isDone
        ? Colors.white
        : AppColors.textTertiary;
    final labelColor = isDone
        ? (isDark ? AppColors.dTextPrimary : AppColors.textPrimary)
        : AppColors.textTertiary;

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: circleColor,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDone
                  ? AppColors.primary
                  : (isDark ? AppColors.dDivider : AppColors.divider),
              width: 1.5,
            ),
            boxShadow: isCurrent
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.32),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(meta.icon, size: 14, color: iconColor),
        ),
        const SizedBox(height: 6),
        Text(
          meta.label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: labelColor,
            height: 1.2,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Party card — customer / professional with optional inline chat action
// ---------------------------------------------------------------------------

class _PartyCard extends StatelessWidget {
  final String title;
  final OrderUserSummary? user;
  final VoidCallback? onChat;

  const _PartyCard({required this.title, required this.user, this.onChat});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final name = user?.fullName ?? '—';
    final initial = user?.initial ?? '?';
    final avatar = user?.avatarFullUrl;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          _Avatar(avatarUrl: avatar, initial: initial),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if ((user?.phone ?? '').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      const Icon(
                        LucideIcons.phone,
                        size: 11,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          user!.phone!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onChat != null) ...[
            const SizedBox(width: 8),
            _PartyActionBtn(
              icon: LucideIcons.messageCircle,
              color: AppColors.primary,
              onTap: onChat!,
            ),
          ],
        ],
      ),
    );
  }
}

class _PartyActionBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _PartyActionBtn({
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? avatarUrl;
  final String initial;

  const _Avatar({required this.avatarUrl, required this.initial});

  @override
  Widget build(BuildContext context) {
    final hasUrl = (avatarUrl ?? '').isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 52,
        height: 52,
        child: hasUrl
            ? AppNetworkImage(
                imageUrl: avatarUrl!,
                fit: BoxFit.cover,
              )
            : Container(
                decoration: BoxDecoration(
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
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section card — unified lightweight container
// ---------------------------------------------------------------------------

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final IconData? leadingIcon;

  const _Section({required this.title, required this.child, this.leadingIcon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leadingIcon != null) ...[
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.dBackground
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    leadingIcon,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.dTextPrimary
                        : AppColors.textPrimary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Location card — map-style placeholder with address
// ---------------------------------------------------------------------------

class _LocationCard extends StatelessWidget {
  final String address;
  final AppLocalizations l10n;

  const _LocationCard({required this.address, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 88,
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [
                  AppColors.primary.withValues(alpha: 0.08),
                  AppColors.primary.withValues(alpha: 0.16),
                ],
              ),
            ),
            child: Stack(
              children: [
                // decorative grid lines
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapGridPainter(
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.mapPin,
                      color: Colors.white,
                      size: 20,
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
                  l10n.orderDetailLocation.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  address,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.dTextPrimary
                        : AppColors.textPrimary,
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

class _MapGridPainter extends CustomPainter {
  final Color color;

  _MapGridPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) =>
      oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Photos gallery
// ---------------------------------------------------------------------------

class _PhotosSection extends StatelessWidget {
  final List<String> images;
  final AppLocalizations l10n;

  const _PhotosSection({required this.images, required this.l10n});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.dBackground
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.image,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.orderDetailPhotos,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isDark
                        ? AppColors.dTextPrimary
                        : AppColors.textPrimary,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.dBackground
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${images.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final url = images[i];
                return AnimatedEntrance(
                  delay: Duration(milliseconds: (i.clamp(0, 5) * 60)),
                  duration: const Duration(milliseconds: 400),
                  beginOffset: const Offset(0.15, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 104,
                      height: 104,
                      child: AppNetworkImage(
                        imageUrl: url.startsWith('http')
                            ? url
                            : ApiConfig.imageUrl(url),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Timeline
// ---------------------------------------------------------------------------

class _TimelineSection extends StatelessWidget {
  final OrderTimestamps timestamps;
  final AppLocalizations l10n;

  const _TimelineSection({required this.timestamps, required this.l10n});

  String _format(DateTime? d) {
    if (d == null) return '—';
    final local = d.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$y-$m-$day · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final entries = <(String, DateTime?)>[
      (l10n.orderDetailCreatedAt, timestamps.createdAt),
      (l10n.orderDetailAcceptedAt, timestamps.acceptedAt),
      (l10n.orderDetailStartedAt, timestamps.startedAt),
      (l10n.orderDetailCompletedAt, timestamps.completedAt),
    ];

    return _Section(
      title: l10n.orderDetailTimeline,
      leadingIcon: LucideIcons.clock,
      child: Column(
        children: [
          for (int i = 0; i < entries.length; i++)
            _TimelineRow(
              label: entries[i].$1,
              value: _format(entries[i].$2),
              filled: entries[i].$2 != null,
              isLast: i == entries.length - 1,
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  final String label;
  final String value;
  final bool filled;
  final bool isLast;

  const _TimelineRow({
    required this.label,
    required this.value,
    required this.filled,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 18,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsetsDirectional.only(top: 2),
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? AppColors.primary
                        : (isDark
                            ? AppColors.dBackground
                            : AppColors.background),
                    border: Border.all(
                      color: filled
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.dDivider
                              : AppColors.divider),
                      width: 2,
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsetsDirectional.symmetric(vertical: 2),
                      color: filled
                          ? AppColors.primary.withValues(alpha: 0.25)
                          : (isDark
                              ? AppColors.dDivider
                              : AppColors.divider),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                bottom: isLast ? 0 : AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: filled
                          ? (isDark
                              ? AppColors.dTextPrimary
                              : AppColors.textPrimary)
                          : AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 12,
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

// ---------------------------------------------------------------------------
// Reason banner
// ---------------------------------------------------------------------------

class _ReasonBanner extends StatelessWidget {
  final String title;
  final String reason;
  final Color color;

  const _ReasonBanner({
    required this.title,
    required this.reason,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.alertTriangle, size: 16, color: color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            reason,
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Pro action bar (pending)
// ---------------------------------------------------------------------------

class _ProActionBar extends StatelessWidget {
  final ServiceRequestModel order;
  final bool mutating;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onChat;
  final VoidCallback onAdvance;
  final VoidCallback onCancel;
  final AppLocalizations l10n;

  const _ProActionBar({
    required this.order,
    required this.mutating,
    required this.onAccept,
    required this.onReject,
    required this.onChat,
    required this.onAdvance,
    required this.onCancel,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isPending = order.status == OrderStatus.pending;
    final next = _nextStatus(order.status);
    final advanceLabel = next != null ? _advanceLabel(next, l10n) : '';

    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dDivider : AppColors.divider,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            _ActionBtn(
              icon: LucideIcons.messageCircle,
              onTap: mutating ? null : onChat,
              color: AppColors.info,
              outlined: true,
            ),
            const SizedBox(width: 10),
            _ActionBtn(
              icon: isPending ? LucideIcons.x : LucideIcons.ban,
              onTap: mutating ? null : (isPending ? onReject : onCancel),
              color: AppColors.error,
              outlined: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _PrimaryActionBtn(
                label: isPending
                    ? l10n.orderDetailAcceptBtn
                    : advanceLabel,
                icon: isPending
                    ? LucideIcons.check
                    : _advanceIcon(next),
                onTap: mutating || (!isPending && next == null)
                    ? null
                    : (isPending ? onAccept : onAdvance),
                loading: mutating,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Forward-only progression used by the pro-side "advance" button.
/// `arrived` jumps straight to `inProgress` (the backend treats them as
/// separate steps but the pro only ever moves forward through them).
OrderStatus? _nextStatus(OrderStatus current) {
  switch (current) {
    case OrderStatus.accepted:
      return OrderStatus.onTheWay;
    case OrderStatus.onTheWay:
      return OrderStatus.arrived;
    case OrderStatus.arrived:
      return OrderStatus.inProgress;
    case OrderStatus.inProgress:
      return OrderStatus.completed;
    case OrderStatus.pending:
    case OrderStatus.completed:
    case OrderStatus.cancelled:
    case OrderStatus.rejected:
      return null;
  }
}

String _advanceLabel(OrderStatus next, AppLocalizations l10n) {
  switch (next) {
    case OrderStatus.onTheWay:
      return l10n.orderDetailAdvanceToOnTheWay;
    case OrderStatus.arrived:
      return l10n.orderDetailAdvanceToArrived;
    case OrderStatus.inProgress:
      return l10n.orderDetailAdvanceToInProgress;
    case OrderStatus.completed:
      return l10n.orderDetailAdvanceToCompleted;
    case OrderStatus.pending:
    case OrderStatus.accepted:
    case OrderStatus.cancelled:
    case OrderStatus.rejected:
      return '';
  }
}

IconData _advanceIcon(OrderStatus? next) {
  switch (next) {
    case OrderStatus.onTheWay:
      return LucideIcons.navigation;
    case OrderStatus.arrived:
      return LucideIcons.mapPin;
    case OrderStatus.inProgress:
      return LucideIcons.hammer;
    case OrderStatus.completed:
      return LucideIcons.checkCircle2;
    case null:
    case OrderStatus.pending:
    case OrderStatus.accepted:
    case OrderStatus.cancelled:
    case OrderStatus.rejected:
      return LucideIcons.check;
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final bool outlined;

  const _ActionBtn({
    required this.icon,
    required this.onTap,
    required this.color,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: enabled ? 1.0 : 0.97,
        duration: const Duration(milliseconds: 100),
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: outlined ? color.withValues(alpha: 0.1) : color,
            borderRadius: BorderRadius.circular(16),
            border: outlined
                ? Border.all(color: color.withValues(alpha: 0.3), width: 1.5)
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: 22,
            color: outlined
                ? color
                : (enabled ? Colors.white : Colors.white.withValues(alpha: 0.6)),
          ),
        ),
      ),
    );
  }
}

class _PrimaryActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool loading;

  const _PrimaryActionBtn({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.loading,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null && !loading;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedScale(
        scale: enabled ? 1.0 : 0.98,
        duration: const Duration(milliseconds: 100),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.accent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: loading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Colors.white,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Track live CTA
// ---------------------------------------------------------------------------

class _RateOrderBanner extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RateOrderBanner({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.28),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.star,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.2,
                ),
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? LucideIcons.chevronLeft
                  : LucideIcons.chevronRight,
              size: 20,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrackLiveButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TrackLiveButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 58,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              AppColors.primary,
              AppColors.primaryDark,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.32),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.mapPin,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.2,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'LIVE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.9),
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              Directionality.of(context) == TextDirection.rtl
                  ? LucideIcons.chevronLeft
                  : LucideIcons.chevronRight,
              size: 20,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reject sheet buttons
// ---------------------------------------------------------------------------

class _SheetBtn extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;

  const _SheetBtn({
    required this.label,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: primary ? AppColors.accent : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: primary
              ? null
              : Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: primary ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stateful bottom sheets — own their controllers so the framework disposes
// them in the correct order (after every last rebuild during the sheet's
// exit animation). The earlier `controller.dispose` in `.whenComplete` ran
// too early and crashed the closing TextField.
// ---------------------------------------------------------------------------

class _ReasonSheet extends StatefulWidget {
  final String title;
  final String hint;
  final String submitLabel;
  final String requiredError;

  const _ReasonSheet({
    required this.title,
    required this.hint,
    required this.submitLabel,
    required this.requiredError,
  });

  @override
  State<_ReasonSheet> createState() => _ReasonSheetState();
}

class _ReasonSheetState extends State<_ReasonSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              widget.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              maxLines: 3,
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: widget.hint,
                filled: true,
                fillColor:
                    isDark ? AppColors.dBackground : AppColors.background,
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [
                Expanded(
                  child: _SheetBtn(
                    label: l10n.commonCancel,
                    primary: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _SheetBtn(
                    label: widget.submitLabel,
                    primary: true,
                    onTap: () {
                      final text = _controller.text.trim();
                      if (text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(widget.requiredError)),
                        );
                        return;
                      }
                      Navigator.of(context).pop(text);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FinalPriceSheet extends StatefulWidget {
  final double? suggested;

  const _FinalPriceSheet({this.suggested});

  @override
  State<_FinalPriceSheet> createState() => _FinalPriceSheetState();
}

class _FinalPriceSheetState extends State<_FinalPriceSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.suggested != null ? widget.suggested!.toInt().toString() : '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Text(
              l10n.orderCompleteDialogTitle,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: false,
                signed: false,
              ),
              autofocus: true,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                hintText: l10n.orderCompleteDialogHint,
                filled: true,
                fillColor:
                    isDark ? AppColors.dBackground : AppColors.background,
                contentPadding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            Row(
              children: [
                Expanded(
                  child: _SheetBtn(
                    label: l10n.commonCancel,
                    primary: false,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _SheetBtn(
                    label: l10n.orderCompleteDialogSubmit,
                    primary: true,
                    onTap: () {
                      final raw = _controller.text.trim();
                      if (raw.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.orderCompletePriceRequired),
                          ),
                        );
                        return;
                      }
                      final parsed = double.tryParse(raw);
                      if (parsed == null || parsed <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.orderCompletePriceInvalid),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).pop(parsed);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
