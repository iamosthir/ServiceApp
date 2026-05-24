import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/order_status.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/data/service_request_repository.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/tracking_models.dart';
import '../providers/tracking_provider.dart';
import '../widgets/live_map_view.dart';

enum _TrackStep { pending, accepted, onTheWay, arrived, working, done }

_TrackStep _trackStepFor(OrderStatus status) {
  switch (status) {
    case OrderStatus.pending:
      return _TrackStep.pending;
    case OrderStatus.accepted:
      return _TrackStep.accepted;
    case OrderStatus.onTheWay:
      return _TrackStep.onTheWay;
    case OrderStatus.arrived:
      return _TrackStep.arrived;
    case OrderStatus.inProgress:
      return _TrackStep.working;
    case OrderStatus.completed:
      return _TrackStep.done;
    case OrderStatus.cancelled:
    case OrderStatus.rejected:
      return _TrackStep.pending;
  }
}

class OrderTrackingScreen extends ConsumerWidget {
  final String orderId;

  const OrderTrackingScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final orderAsync = ref.watch(orderDetailProvider(orderId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: orderAsync.when(
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubScreenHeader(title: l10n.trackingTitle),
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
              SubScreenHeader(title: l10n.trackingTitle),
              const SizedBox(height: 80),
              Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                  child: Text(
                    l10n.ordersErrorTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error),
                  ),
                ),
              ),
            ],
          ),
          data: (order) => _OrderTrackingView(order: order),
        ),
      ),
    );
  }
}

class _OrderTrackingView extends ConsumerStatefulWidget {
  final ServiceRequestModel order;

  const _OrderTrackingView({required this.order});

  @override
  ConsumerState<_OrderTrackingView> createState() => _OrderTrackingViewState();
}

class _OrderTrackingViewState extends ConsumerState<_OrderTrackingView> {
  bool _cancelling = false;

  Future<void> _cancel() async {
    if (_cancelling) return;
    final l10n = context.l10n;
    final reason = await _promptCancellationReason(l10n);
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    setState(() => _cancelling = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.cancelOrder(
      uuid: widget.order.uuid,
      reason: reason.trim(),
    );
    if (!mounted) return;
    setState(() => _cancelling = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: widget.order.uuid);
        if (mounted) Navigator.of(context).maybePop();
      },
      failure: (e) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      ),
    );
  }

  Future<String?> _promptCancellationReason(AppLocalizations l10n) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.cancelOrderTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: l10n.cancelOrderHint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancelOrderKeep),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(l10n.cancelOrderConfirm),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double? amount) {
    if (amount == null || amount <= 0) return '—';
    final s = amount.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return '${buf.toString()} IQD';
  }

  String _formatTime(DateTime? dt) {
    if (dt == null) return '—';
    final local = dt.toLocal();
    final hour = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final h12 = hour == 0
        ? 12
        : hour > 12
            ? hour - 12
            : hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    return '$h12:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final order = widget.order;
    final currentStep = _trackStepFor(order.status);
    final shortId = order.uuid.length >= 8
        ? order.uuid.substring(0, 8).toUpperCase()
        : order.uuid;
    final canCancel = !order.status.isFinal;
    // Customer-only Rate CTA. Shows once the order is marked completed and
    // no review has been submitted yet — the `review` field comes back from
    // the order-detail endpoint and is `null` until the customer posts one.
    final isProfessional =
        ref.watch(authStateProvider).currentUser?.isProfessional ?? false;
    final canRate = !isProfessional &&
        order.status == OrderStatus.completed &&
        order.review == null;

    // Keep WebSocket subscriptions alive for the life of this screen.
    // The status stream provider invalidates `orderDetailProvider` on
    // every push, so the stepper re-renders without manual plumbing.
    ref.watch(serviceRequestStatusStreamProvider(order.uuid));

    // Surface ProfessionalArrived broadcasts as a snackbar. The arrival
    // event is one-shot and idempotent — a duplicate from a server retry
    // just shows the snackbar twice, which is harmless.
    ref.listen<AsyncValue<ProfessionalArrivalEvent>>(
      professionalArrivalProvider(order.uuid),
      (_, next) {
        next.whenData((event) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: AppColors.success,
              content: Text(
                event.professionalName.isNotEmpty
                    ? '${event.professionalName} ${l10n.trackingStepArrived.toLowerCase()}'
                    : l10n.trackingStepArrived,
              ),
            ),
          );
        });
      },
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SubScreenHeader(
          title: l10n.trackingTitle,
          action: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 5,
            ),
            decoration: BoxDecoration(
              color: AppColors.warning,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              shortId,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            children: [
              AnimatedEntrance(
                delay: Duration.zero,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    0,
                    AppSpacing.screenPadding,
                    AppSpacing.base,
                  ),
                  child: _Stepper(current: currentStep),
                ),
              ),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: LiveMapView(order: order),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _EtaRow(orderUuid: order.uuid),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 240),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _ProCard(order: order),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 320),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: const _ContactButtons(),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 400),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                  ),
                  child: _OrderDetails(
                    order: order,
                    formattedPrice: _formatAmount(order.effectivePrice),
                    requestedTime: _formatTime(order.timestamps.createdAt),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.base),
              if (canCancel)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 480),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: _CancelButton(
                      label: l10n.trackingCancelOrder,
                      enabled: !_cancelling,
                      onTap: _cancel,
                    ),
                  ),
                ),
              if (canRate)
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 480),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.screenPadding,
                    ),
                    child: _RateCtaButton(
                      label: l10n.orderRateNow,
                      onTap: () =>
                          context.push(AppRoutes.reviewFor(order.uuid)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── STEPPER ─────────────────────────────────────────────────────────────

class _Stepper extends StatelessWidget {
  final _TrackStep current;

  const _Stepper({required this.current});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final steps = <(String, IconData, _TrackStep)>[
      (l10n.trackingStepPending, LucideIcons.check, _TrackStep.pending),
      (l10n.trackingStepAccepted, LucideIcons.check, _TrackStep.accepted),
      (l10n.trackingStepOnTheWay, LucideIcons.navigation, _TrackStep.onTheWay),
      (l10n.trackingStepArrived, LucideIcons.mapPin, _TrackStep.arrived),
      (l10n.trackingStepWorking, LucideIcons.clock, _TrackStep.working),
      (l10n.trackingStepDone, LucideIcons.checkCircle, _TrackStep.done),
    ];
    final currentIndex = current.index;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final lineInset = width * 0.08;
        final progress = (currentIndex) / (steps.length - 1);
        return SizedBox(
          height: 62,
          child: Stack(
            children: [
              Positioned(
                top: 14,
                left: lineInset,
                right: lineInset,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: progress.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < steps.length; i++)
                    Expanded(
                      child: _StepItem(
                        label: steps[i].$1,
                        icon: steps[i].$2,
                        state: i < currentIndex
                            ? _StepState.done
                            : i == currentIndex
                                ? _StepState.active
                                : _StepState.pending,
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _StepState { done, active, pending }

class _StepItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final _StepState state;

  const _StepItem({
    required this.label,
    required this.icon,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final size = state == _StepState.active ? 32.0 : 28.0;
    Color bg;
    Color fg;
    Color labelColor;
    FontWeight labelWeight;
    switch (state) {
      case _StepState.done:
        bg = AppColors.primary;
        fg = Colors.white;
        labelColor = AppColors.primary;
        labelWeight = FontWeight.w600;
        break;
      case _StepState.active:
        bg = AppColors.accent;
        fg = Colors.white;
        labelColor = AppColors.accent;
        labelWeight = FontWeight.w700;
        break;
      case _StepState.pending:
        bg = AppColors.divider;
        fg = AppColors.textTertiary;
        labelColor = AppColors.textTertiary;
        labelWeight = FontWeight.w500;
        break;
    }

    return Column(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            boxShadow: state == _StepState.active
                ? [
                    BoxShadow(
                      color: AppColors.accent.withValues(alpha: 0.2),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Icon(
            state == _StepState.done ? LucideIcons.check : icon,
            size: state == _StepState.active ? 16 : 14,
            color: fg,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 9,
            fontWeight: labelWeight,
            color: labelColor,
          ),
        ),
      ],
    );
  }
}

// ─── ETA ROW ─────────────────────────────────────────────────────────────

class _EtaRow extends ConsumerWidget {
  const _EtaRow({required this.orderUuid});

  final String orderUuid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final update = ref.watch(liveTrackingProvider(orderUuid)).valueOrNull;
    final etaText = _formatEta(update?.etaMinutes);
    final distanceText = _formatDistance(update?.distanceKm);
    return Row(
      children: [
        Expanded(
          child: _EtaCard(
            icon: LucideIcons.clock,
            label: l10n.trackingEtaLabel,
            value: etaText,
            unit: l10n.trackingEtaUnit,
            bg: AppColors.primaryLight,
            fg: AppColors.primary,
            valueColor: AppColors.primaryDark,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _EtaCard(
            icon: LucideIcons.navigation,
            label: l10n.trackingDistanceLabel,
            value: distanceText,
            unit: l10n.trackingDistanceUnit,
            bg: AppColors.accentLight,
            fg: AppColors.accent,
            valueColor: const Color(0xFF9A5A20),
          ),
        ),
      ],
    );
  }

  String _formatEta(double? minutes) {
    if (minutes == null || minutes.isNaN || minutes < 0) return '—';
    final rounded = minutes.round();
    return rounded.toString();
  }

  String _formatDistance(double? km) {
    if (km == null || km.isNaN || km < 0) return '—';
    if (km >= 10) return km.toStringAsFixed(0);
    return km.toStringAsFixed(1);
  }
}

class _EtaCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color bg;
  final Color fg;
  final Color valueColor;

  const _EtaCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.bg,
    required this.fg,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PRO CARD ────────────────────────────────────────────────────────────

class _ProCard extends StatelessWidget {
  final ServiceRequestModel order;

  const _ProCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final languageCode = Localizations.localeOf(context).languageCode;
    final professionalName = order.professional?.fullName ?? '—';
    final categoryName = order.category?.name(languageCode) ?? '—';
    return Container(
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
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
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
              ),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.user,
              size: 26,
              color: Color(0xFF0284C7),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professionalName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.star,
                      size: 14,
                      color: AppColors.star,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '4.8',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        categoryName,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withValues(alpha: 0.9),
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── CONTACT BUTTONS ─────────────────────────────────────────────────────

class _ContactButtons extends StatelessWidget {
  const _ContactButtons();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _ContactBtn(
            icon: LucideIcons.messageSquare,
            label: l10n.trackingChat,
            filled: false,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ContactBtn(
            icon: LucideIcons.phone,
            label: l10n.trackingCall,
            filled: true,
          ),
        ),
      ],
    );
  }
}

class _ContactBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool filled;

  const _ContactBtn({
    required this.icon,
    required this.label,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: filled ? Colors.white : AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── ORDER DETAILS ───────────────────────────────────────────────────────

class _OrderDetails extends StatelessWidget {
  final ServiceRequestModel order;
  final String formattedPrice;
  final String requestedTime;

  const _OrderDetails({
    required this.order,
    required this.formattedPrice,
    required this.requestedTime,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final categoryName = order.category?.name(languageCode) ?? '—';
    return Container(
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.trackingOrderDetails,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _DetailRow(
            label: l10n.trackingService,
            value: order.title,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            label: l10n.trackingCategory,
            value: categoryName,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            label: l10n.trackingEstimatedPrice,
            value: formattedPrice,
            highlighted: true,
          ),
          const SizedBox(height: 8),
          _DetailRow(
            label: l10n.trackingRequested,
            value: l10n.trackingRequestedAt(requestedTime),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;

  const _DetailRow({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: AppColors.textTertiary,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
              color: highlighted
                  ? AppColors.primaryDark
                  : (theme.brightness == Brightness.dark
                      ? AppColors.dTextPrimary
                      : AppColors.textPrimary),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── CANCEL BUTTON ───────────────────────────────────────────────────────

class _RateCtaButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _RateCtaButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.star, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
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

class _CancelButton extends StatelessWidget {
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  const _CancelButton({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.lg,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.xCircle, size: 18, color: AppColors.error),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
