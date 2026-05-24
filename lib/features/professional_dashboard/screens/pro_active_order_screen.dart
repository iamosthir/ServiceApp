import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/order_status.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/data/service_request_repository.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';

class ProActiveOrderScreen extends ConsumerStatefulWidget {
  const ProActiveOrderScreen({super.key});

  @override
  ConsumerState<ProActiveOrderScreen> createState() =>
      _ProActiveOrderScreenState();
}

class _ProActiveOrderScreenState extends ConsumerState<ProActiveOrderScreen> {
  bool _broadcasting = true;
  bool _mutating = false;

  Future<void> _advance(ServiceRequestModel order, OrderStatus next) async {
    if (_mutating) return;
    setState(() => _mutating = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.updateStatus(
      uuid: order.uuid,
      status: next,
      // The completed transition requires a billable amount. Until we have
      // a dedicated final-price entry sheet we send the estimate forward
      // unchanged so the API stops 422'ing on missing field.
      finalPrice:
          next == OrderStatus.completed ? order.effectivePrice : null,
    );
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) => invalidateOrderCaches(ref, affectedUuid: order.uuid),
      failure: (e) => _showError(e),
    );
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }

  String _statusLabel(OrderStatus status, AppLocalizations l10n) {
    switch (status) {
      case OrderStatus.onTheWay:
        return l10n.proActiveStatusOnTheWay;
      case OrderStatus.arrived:
        return l10n.trackingStepArrived;
      case OrderStatus.inProgress:
        return l10n.orderStatusInProgress;
      case OrderStatus.completed:
        return l10n.orderStatusCompleted;
      default:
        return status.apiValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final activeAsync = ref.watch(currentActiveOrderProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: activeAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primary),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
              child: Text(
                l10n.ordersErrorTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.error),
              ),
            ),
          ),
          data: (order) {
            if (order == null) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SubScreenHeader(title: l10n.proActiveTitle),
                  const SizedBox(height: 80),
                  Center(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                      child: Text(
                        l10n.noActiveOrder,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SubScreenHeader(
                  title: l10n.proActiveTitle,
                  action: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.info,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _statusLabel(order.status, l10n),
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
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      AppSpacing.xs,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    children: [
                      AnimatedEntrance(
                        delay: Duration.zero,
                        child: _CustomerCard(order: order, l10n: l10n),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 80),
                        child: _LiveBroadcastToggle(
                          active: _broadcasting,
                          onToggle: () => setState(
                            () => _broadcasting = !_broadcasting,
                          ),
                          label: l10n.proActiveLiveBroadcast,
                          sub: l10n.proActiveBroadcastActive,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 160),
                        child: _NavButton(label: l10n.proActiveOpenMaps),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 240),
                        child: _ContactRow(
                          chat: l10n.trackingChat,
                          call: l10n.trackingCall,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 320),
                        child: _StatusButtons(
                          current: order.status,
                          mutating: _mutating,
                          onArrived: () =>
                              _advance(order, OrderStatus.arrived),
                          onStartWorking: () =>
                              _advance(order, OrderStatus.inProgress),
                          onComplete: () =>
                              _advance(order, OrderStatus.completed),
                          l10n: l10n,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final ServiceRequestModel order;
  final AppLocalizations l10n;

  const _CustomerCard({required this.order, required this.l10n});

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final languageCode = Localizations.localeOf(context).languageCode;
    final customerName = order.customer?.fullName ?? '—';
    final initial = order.customer?.initial ?? '?';
    final categoryName = order.category?.name(languageCode) ?? '—';
    final addressLabel = order.customerLocation?.address ?? '—';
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
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      AppColors.accentLight,
                      AppColors.accent.withValues(alpha: 0.25),
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accent,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      customerName,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      order.title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            height: 1,
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _DetailTile(
                  label: l10n.proActiveDistance,
                  value: addressLabel,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DetailTile(
                  label: l10n.proActiveEta,
                  value: '—',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DetailTile(
                  label: l10n.proActiveEstPrice,
                  value: _formatAmount(order.effectivePrice),
                  highlighted: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DetailTile(
                  label: l10n.proActiveCategory,
                  value: categoryName,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final String label;
  final String value;
  final bool highlighted;

  const _DetailTile({
    required this.label,
    required this.value,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dBackground : AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: highlighted
                  ? AppColors.primaryDark
                  : (isDark ? AppColors.dTextPrimary : AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveBroadcastToggle extends StatelessWidget {
  final bool active;
  final VoidCallback onToggle;
  final String label;
  final String sub;

  const _LiveBroadcastToggle({
    required this.active,
    required this.onToggle,
    required this.label,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: active ? AppColors.success : AppColors.textTertiary,
              borderRadius: BorderRadius.circular(14),
              boxShadow: active
                  ? [
                      BoxShadow(
                        color: AppColors.success.withValues(alpha: 0.5),
                        blurRadius: 20,
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.navigation,
              size: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  sub,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: active ? AppColors.success : AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: active ? AppColors.success : AppColors.divider,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: active
                    ? MainAxisAlignment.end
                    : MainAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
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

class _NavButton extends StatelessWidget {
  final String label;

  const _NavButton({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.info,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.info.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.navigation, size: 20, color: Colors.white),
          const SizedBox(width: 10),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final String chat;
  final String call;

  const _ContactRow({required this.chat, required this.call});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ContactBtn(
            label: chat,
            icon: LucideIcons.messageSquare,
            filled: false,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ContactBtn(
            label: call,
            icon: LucideIcons.phone,
            filled: true,
          ),
        ),
      ],
    );
  }
}

class _ContactBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;

  const _ContactBtn({
    required this.label,
    required this.icon,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: filled ? AppColors.primary : AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
      ),
      alignment: Alignment.center,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: filled ? Colors.white : AppColors.primary,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButtons extends StatelessWidget {
  final OrderStatus current;
  final bool mutating;
  final VoidCallback onArrived;
  final VoidCallback onStartWorking;
  final VoidCallback onComplete;
  final AppLocalizations l10n;

  const _StatusButtons({
    required this.current,
    required this.mutating,
    required this.onArrived,
    required this.onStartWorking,
    required this.onComplete,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Show each button as enabled only when it's the next valid forward
    // transition. Past actions are disabled (already done) and future ones
    // are disabled (waiting on the prior step).
    final canArrive = !mutating &&
        (current == OrderStatus.accepted || current == OrderStatus.onTheWay);
    final canStartWork = !mutating && current == OrderStatus.arrived;
    final canComplete = !mutating && current == OrderStatus.inProgress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.proActiveUpdateStatus,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        _StatusBtn(
          icon: LucideIcons.mapPin,
          label: l10n.proActiveBtnArrived,
          color: AppColors.warning,
          enabled: canArrive,
          onTap: onArrived,
        ),
        const SizedBox(height: 8),
        _StatusBtn(
          icon: LucideIcons.clock,
          label: l10n.proActiveBtnStartWorking,
          color: AppColors.info,
          enabled: canStartWork,
          onTap: onStartWorking,
        ),
        const SizedBox(height: 8),
        _StatusBtn(
          icon: LucideIcons.checkCircle,
          label: l10n.proActiveBtnMarkComplete,
          color: AppColors.success,
          enabled: canComplete,
          onTap: onComplete,
        ),
      ],
    );
  }
}

class _StatusBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _StatusBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: enabled ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: enabled
              ? null
              : Border.all(color: AppColors.divider, width: 1.5),
          boxShadow: enabled
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: enabled ? Colors.white : AppColors.textTertiary,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: enabled ? Colors.white : AppColors.textTertiary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
