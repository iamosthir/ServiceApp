import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/order_status.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';

enum _HistoryTab { all, completed, cancelled }

class ProOrderHistoryScreen extends ConsumerStatefulWidget {
  const ProOrderHistoryScreen({super.key});

  @override
  ConsumerState<ProOrderHistoryScreen> createState() =>
      _ProOrderHistoryScreenState();
}

class _ProOrderHistoryScreenState
    extends ConsumerState<ProOrderHistoryScreen> {
  _HistoryTab _tab = _HistoryTab.all;

  static const _monthNames = [
    '',
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  bool _matches(ServiceRequestModel order) {
    final isCancelledLike = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.rejected;
    switch (_tab) {
      case _HistoryTab.all:
        return order.status == OrderStatus.completed || isCancelledLike;
      case _HistoryTab.completed:
        return order.status == OrderStatus.completed;
      case _HistoryTab.cancelled:
        return isCancelledLike;
    }
  }

  String _monthKey(DateTime? date) {
    if (date == null) return 'unknown';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  String _monthHeader(String key, AppLocalizations l10n) {
    if (key == 'unknown') return '';
    final parts = key.split('-');
    final year = int.tryParse(parts[0]) ?? 0;
    final month = int.tryParse(parts[1]) ?? 0;
    if (month == 4) return l10n.proHistoryMonthApril;
    if (month == 3) return l10n.proHistoryMonthMarch;
    if (month >= 1 && month <= 12) return '${_monthNames[month]} $year';
    return key;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final month = date.month >= 1 && date.month <= 12
        ? _monthNames[date.month].substring(0, 3)
        : '';
    return '$month ${date.day}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final ordersAsync = ref.watch(myProfessionalOrdersProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.proHistoryTitle),
            ordersAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (orders) {
                final historical = orders.where(_matches).toList();
                return AnimatedEntrance(
                  delay: Duration.zero,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      0,
                      AppSpacing.screenPadding,
                      AppSpacing.sm,
                    ),
                    child: _SegmentedTabs(
                      current: _tab,
                      onChange: (t) => setState(() => _tab = t),
                      allLabel: l10n.proHistoryTabAll(historical.length),
                      completedLabel: l10n.proHistoryTabCompleted,
                      cancelledLabel: l10n.proHistoryTabCancelled,
                    ),
                  ),
                );
              },
            ),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () async {
                  ref.invalidate(myProfessionalOrdersProvider);
                  await ref.read(myProfessionalOrdersProvider.future);
                },
                child: ordersAsync.when(
                  loading: () => const Center(
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  error: (e, _) => ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      80,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(
                        l10n.ordersErrorTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.error,
                        ),
                      ),
                    ],
                  ),
                  data: (orders) {
                    final visible = orders.where(_matches).toList();
                    if (visible.isEmpty) {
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
                            l10n.ordersEmpty,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textTertiary,
                            ),
                          ),
                        ],
                      );
                    }
                    final grouped =
                        <String, List<ServiceRequestModel>>{};
                    for (final o in visible) {
                      grouped
                          .putIfAbsent(
                            _monthKey(o.timestamps.completedAt ??
                                o.timestamps.updatedAt ??
                                o.timestamps.createdAt),
                            () => [],
                          )
                          .add(o);
                    }
                    int delay = 0;
                    return ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenPadding,
                        AppSpacing.md,
                        AppSpacing.screenPadding,
                        AppSpacing.lg,
                      ),
                      children: [
                        for (final entry in grouped.entries) ...[
                          AnimatedEntrance(
                            key: ValueKey('header-${entry.key}'),
                            delay: Duration(milliseconds: delay++ * 80),
                            child: Padding(
                              padding: EdgeInsetsDirectional.only(
                                top: delay == 1 ? 0 : 6,
                                bottom: 10,
                              ),
                              child: Text(
                                _monthHeader(entry.key, l10n),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                          ),
                          for (final order in entry.value) ...[
                            AnimatedEntrance(
                              key: ValueKey('row-${order.uuid}'),
                              delay: Duration(milliseconds: delay++ * 80),
                              child: Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 10,
                                ),
                                child: _OrderRow(
                                  order: order,
                                  formattedDate: _formatDate(
                                    order.timestamps.completedAt ??
                                        order.timestamps.updatedAt ??
                                        order.timestamps.createdAt,
                                  ),
                                  cancelledLabel:
                                      l10n.proHistoryCancelledLabel,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ],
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

class _SegmentedTabs extends StatelessWidget {
  final _HistoryTab current;
  final ValueChanged<_HistoryTab> onChange;
  final String allLabel;
  final String completedLabel;
  final String cancelledLabel;

  const _SegmentedTabs({
    required this.current,
    required this.onChange,
    required this.allLabel,
    required this.completedLabel,
    required this.cancelledLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _tab(_HistoryTab.all, allLabel),
          _tab(_HistoryTab.completed, completedLabel),
          _tab(_HistoryTab.cancelled, cancelledLabel),
        ],
      ),
    );
  }

  Widget _tab(_HistoryTab tab, String label) {
    final active = tab == current;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChange(tab),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderRow extends StatelessWidget {
  final ServiceRequestModel order;
  final String formattedDate;
  final String cancelledLabel;

  const _OrderRow({
    required this.order,
    required this.formattedDate,
    required this.cancelledLabel,
  });

  String _formatAmount(double? amount) {
    if (amount == null) return '0';
    final s = amount.toInt().toString();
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
    final cancelled = order.status == OrderStatus.cancelled ||
        order.status == OrderStatus.rejected;
    final customerName = order.customer?.fullName ?? '—';
    return Opacity(
      opacity: cancelled ? 0.65 : 1.0,
      child: Container(
        padding: const EdgeInsetsDirectional.all(AppSpacing.base),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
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
                color: cancelled
                    ? AppColors.error.withValues(alpha: 0.1)
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Icon(
                cancelled ? LucideIcons.xCircle : LucideIcons.checkCircle,
                size: 20,
                color: cancelled ? AppColors.error : AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$customerName · $formattedDate',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatAmount(order.effectivePrice),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: cancelled
                        ? AppColors.error
                        : AppColors.primaryDark,
                    decoration:
                        cancelled ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  cancelled ? cancelledLabel : 'IQD',
                  style: TextStyle(
                    fontSize: 10,
                    color: cancelled
                        ? AppColors.error
                        : AppColors.textTertiary,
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
