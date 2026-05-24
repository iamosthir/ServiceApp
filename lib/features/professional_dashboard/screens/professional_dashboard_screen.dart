import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../data/dashboard_repository.dart';
import '../providers/dashboard_provider.dart';

class ProfessionalDashboardScreen extends ConsumerStatefulWidget {
  const ProfessionalDashboardScreen({super.key});

  @override
  ConsumerState<ProfessionalDashboardScreen> createState() =>
      _ProfessionalDashboardScreenState();
}

class _ProfessionalDashboardScreenState
    extends ConsumerState<ProfessionalDashboardScreen> {
  bool _available = true;
  bool _mutating = false;

  Future<void> _accept(ServiceRequestModel order) async {
    if (_mutating) return;
    setState(() => _mutating = true);
    final repo = ref.read(dashboardRepositoryProvider);
    final result = await repo.acceptIncoming(order.uuid);
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: order.uuid);
        ref.invalidate(incomingRequestsProvider);
      },
      failure: (e) => _showError(e),
    );
  }

  Future<void> _reject(ServiceRequestModel order) async {
    if (_mutating) return;
    final reason = await _promptReason(
      title: context.l10n.rejectRequestTitle,
      hint: context.l10n.rejectRequestHint,
      confirmLabel: context.l10n.rejectRequestConfirm,
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    setState(() => _mutating = true);
    final repo = ref.read(dashboardRepositoryProvider);
    final result = await repo.rejectIncoming(
      uuid: order.uuid,
      reason: reason.trim(),
    );
    if (!mounted) return;
    setState(() => _mutating = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: order.uuid);
        ref.invalidate(incomingRequestsProvider);
      },
      failure: (e) => _showError(e),
    );
  }

  Future<String?> _promptReason({
    required String title,
    required String hint,
    required String confirmLabel,
  }) {
    final controller = TextEditingController();
    final l10n = context.l10n;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: hint,
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(controller.text),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  void _showError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(error.toString())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final incomingAsync = ref.watch(incomingRequestsProvider);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.base),
          children: [
            AnimatedEntrance(
              delay: Duration.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: _Greeting(
                  greeting: l10n.proDashGreeting,
                  name: 'Hassan',
                  available: _available,
                  availableLabel: _available
                      ? l10n.proDashAvailable
                      : l10n.proDashUnavailable,
                  onToggle: () => setState(() => _available = !_available),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _StatsRow(
                  thisMonth: l10n.proDashStatThisMonth,
                  iqdEarned: l10n.proDashStatIqdEarned,
                  rating: l10n.proDashStatRating,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 160),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _QuickActions(l10n: l10n),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 240),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.proDashIncomingRequests,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding:
                              const EdgeInsetsDirectional.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            incomingAsync.maybeWhen(
                              data: (items) => '${items.length}',
                              orElse: () => '0',
                            ),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      l10n.proDashSeeAll,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...incomingAsync.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsetsDirectional.symmetric(vertical: 24),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
              error: (e, _) => [
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screenPadding,
                    vertical: AppSpacing.md,
                  ),
                  child: Text(
                    l10n.ordersErrorTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ],
              data: (orders) {
                if (orders.isEmpty) {
                  return [
                    Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: AppSpacing.md,
                      ),
                      child: Text(
                        l10n.incomingRequestsEmpty,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ),
                  ];
                }
                final palettes = [
                  (AppColors.accentLight, AppColors.accent),
                  (AppColors.primaryLight, AppColors.primary),
                ];
                return [
                  for (int i = 0; i < orders.length; i++) ...[
                    AnimatedEntrance(
                      key: ValueKey('incoming-${orders[i].uuid}'),
                      delay: Duration(milliseconds: 320 + (i * 80)),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.screenPadding,
                        ),
                        child: _RequestCard(
                          order: orders[i],
                          initialBg: palettes[i % palettes.length].$1,
                          initialFg: palettes[i % palettes.length].$2,
                          isNew: i == 0,
                          newLabel: context.l10n.proDashRequestNew,
                          mutating: _mutating,
                          onAccept: () => _accept(orders[i]),
                          onDecline: () => _reject(orders[i]),
                        ),
                      ),
                    ),
                    if (i < orders.length - 1)
                      const SizedBox(height: AppSpacing.md),
                  ],
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  final String greeting;
  final String name;
  final bool available;
  final String availableLabel;
  final VoidCallback onToggle;

  const _Greeting({
    required this.greeting,
    required this.name,
    required this.available,
    required this.availableLabel,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textTertiary,
                ),
              ),
              Text(
                '$name 👋',
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onToggle,
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: available
                  ? AppColors.primaryLight
                  : AppColors.divider.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color:
                        available ? AppColors.success : AppColors.textTertiary,
                    shape: BoxShape.circle,
                    boxShadow: available
                        ? [
                            BoxShadow(
                              color: AppColors.success.withValues(alpha: 0.9),
                              blurRadius: 12,
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  availableLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color:
                        available ? AppColors.primary : AppColors.textTertiary,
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

class _StatsRow extends StatelessWidget {
  final String thisMonth;
  final String iqdEarned;
  final String rating;

  const _StatsRow({
    required this.thisMonth,
    required this.iqdEarned,
    required this.rating,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            bg: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [AppColors.primary, AppColors.primaryDark],
            ),
            value: '12',
            valueColor: Colors.white,
            label: thisMonth,
            labelColor: Colors.white.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            solidColor: AppColors.accentLight,
            value: '845K',
            valueColor: const Color(0xFF9A5A20),
            label: iqdEarned,
            labelColor: AppColors.accent,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            solidColor: Theme.of(context).brightness == Brightness.dark
                ? AppColors.dSurface
                : AppColors.surface,
            value: '4.8',
            valueColor: Theme.of(context).brightness == Brightness.dark
                ? AppColors.dTextPrimary
                : AppColors.textPrimary,
            label: rating,
            labelColor: AppColors.textTertiary,
            hasShadow: true,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final Gradient? bg;
  final Color? solidColor;
  final String value;
  final Color valueColor;
  final String label;
  final Color labelColor;
  final bool hasShadow;

  const _StatCard({
    this.bg,
    this.solidColor,
    required this.value,
    required this.valueColor,
    required this.label,
    required this.labelColor,
    this.hasShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: solidColor,
        gradient: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: hasShadow
            ? const [
                BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 12,
                  offset: Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: labelColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final AppLocalizations l10n;

  const _QuickActions({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: LucideIcons.clock,
            iconBg: AppColors.primaryLight,
            iconFg: AppColors.primary,
            label: l10n.proDashActionHistory,
            onTap: () => context.push(AppRoutes.proOrderHistory),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            icon: LucideIcons.dollarSign,
            iconBg: AppColors.accentLight,
            iconFg: AppColors.accent,
            label: l10n.proDashActionEarnings,
            onTap: () => context.push(AppRoutes.proEarnings),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            icon: LucideIcons.user,
            iconBg: AppColors.info.withValues(alpha: 0.1),
            iconFg: AppColors.info,
            label: l10n.proDashActionProfile,
            onTap: () => context.push(AppRoutes.proProfile),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickAction(
            icon: LucideIcons.image,
            iconBg: const Color(0xFFF3E8FF),
            iconFg: const Color(0xFF7C3AED),
            label: l10n.proDashActionGallery,
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.all(14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: iconFg),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final ServiceRequestModel order;
  final Color initialBg;
  final Color initialFg;
  final bool isNew;
  final String newLabel;
  final bool mutating;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _RequestCard({
    required this.order,
    required this.initialBg,
    required this.initialFg,
    required this.isNew,
    required this.newLabel,
    required this.mutating,
    required this.onAccept,
    required this.onDecline,
  });

  int _minutesAgo(DateTime? created) {
    if (created == null) return 0;
    final diff = DateTime.now().toUtc().difference(created.toUtc());
    final mins = diff.inMinutes;
    return mins < 0 ? 0 : mins;
  }

  String _distanceLabel(ServiceRequestModel order) {
    final loc = order.customerLocation;
    if (loc?.address != null && loc!.address!.isNotEmpty) return loc.address!;
    return '—';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final minutes = _minutesAgo(order.timestamps.createdAt);
    final initial = order.customer?.initial ?? '?';
    final name = order.customer?.fullName ?? order.title;
    return Container(
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: isNew
            ? const BorderDirectional(
                start: BorderSide(color: AppColors.accent, width: 4),
              )
            : null,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: initialBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: initialFg,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (isNew)
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              newLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          )
                        else
                          Text(
                            l10n.proDashTimeMinAgo(minutes),
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: AppColors.textTertiary,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          LucideIcons.mapPin,
                          size: 13,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _distanceLabel(order),
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          LucideIcons.clock,
                          size: 13,
                          color: AppColors.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.proDashTimeMinAgo(minutes),
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 1,
                child: _RequestBtn(
                  label: l10n.proDashDecline,
                  filled: false,
                  color: AppColors.error,
                  enabled: !mutating,
                  onTap: onDecline,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _RequestBtn(
                  label: l10n.proDashAccept,
                  filled: true,
                  color: AppColors.primary,
                  enabled: !mutating,
                  onTap: onAccept,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestBtn extends StatelessWidget {
  final String label;
  final bool filled;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  const _RequestBtn({
    required this.label,
    required this.filled,
    required this.color,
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
          height: 42,
          decoration: BoxDecoration(
            color: filled ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: filled ? null : Border.all(color: color, width: 1.5),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: filled ? Colors.white : color,
            ),
          ),
        ),
      ),
    );
  }
}
