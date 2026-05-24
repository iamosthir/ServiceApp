import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/notification_model.dart';
import '../providers/notification_provider.dart';

enum _NotifGroup { today, yesterday, earlierWeek }

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final ScrollController _scrollController = ScrollController();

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
    if (position.pixels > position.maxScrollExtent * 0.8) {
      ref.read(notificationListProvider.notifier).loadMore();
    }
  }

  _NotifGroup _groupForDate(DateTime? date) {
    if (date == null) return _NotifGroup.earlierWeek;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final notifDate = DateTime(date.year, date.month, date.day);

    if (notifDate == today) return _NotifGroup.today;
    if (notifDate == yesterday) return _NotifGroup.yesterday;
    return _NotifGroup.earlierWeek;
  }

  String _groupTitle(_NotifGroup g, AppLocalizations l10n) {
    switch (g) {
      case _NotifGroup.today:
        return l10n.notificationsGroupToday;
      case _NotifGroup.yesterday:
        return l10n.notificationsGroupYesterday;
      case _NotifGroup.earlierWeek:
        return l10n.notificationsGroupEarlierWeek;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final asyncState = ref.watch(notificationListProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(
              title: l10n.notificationsTitle,
              action: _ReadAllButton(
                label: l10n.notificationsReadAll,
                onTap: () =>
                    ref.read(notificationListProvider.notifier).markAllRead(),
              ),
            ),
            Expanded(
              child: asyncState.when(
                loading: () => const _NotificationsShimmer(),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(LucideIcons.alertCircle,
                          size: 48, color: AppColors.textTertiary),
                      const SizedBox(height: AppSpacing.base),
                      Text(l10n.commonError,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.base),
                      TextButton(
                        onPressed: () => ref
                            .read(notificationListProvider.notifier)
                            .refresh(),
                        child: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
                data: (state) {
                  if (state.items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.bellOff,
                              size: 48, color: AppColors.divider),
                          const SizedBox(height: AppSpacing.base),
                          Text(l10n.notificationsEmpty,
                              style: theme.textTheme.titleMedium),
                        ],
                      ),
                    );
                  }

                  // Group notifications by date
                  final byGroup = <_NotifGroup, List<NotificationModel>>{
                    for (final g in _NotifGroup.values) g: [],
                  };
                  for (final item in state.items) {
                    byGroup[_groupForDate(item.createdAt)]!.add(item);
                  }

                  int delayIndex = 0;

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => ref
                        .read(notificationListProvider.notifier)
                        .refresh(),
                    child: ListView(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsetsDirectional.only(
                          bottom: AppSpacing.lg),
                      children: [
                        for (final group in _NotifGroup.values) ...[
                          if (byGroup[group]!.isNotEmpty) ...[
                            AnimatedEntrance(
                              delay:
                                  Duration(milliseconds: delayIndex++ * 80),
                              child: Padding(
                                padding:
                                    const EdgeInsetsDirectional.fromSTEB(
                                  AppSpacing.screenPadding,
                                  AppSpacing.sm + 2,
                                  AppSpacing.screenPadding,
                                  AppSpacing.sm,
                                ),
                                child: Text(
                                  _groupTitle(group, l10n),
                                  style:
                                      theme.textTheme.bodySmall?.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                              ),
                            ),
                            for (int i = 0;
                                i < byGroup[group]!.length;
                                i++) ...[
                              AnimatedEntrance(
                                delay: Duration(
                                    milliseconds: delayIndex++ * 80),
                                child: _NotifRow(
                                  item: byGroup[group]![i],
                                  onTap: () {
                                    if (!byGroup[group]![i].isRead) {
                                      ref
                                          .read(notificationListProvider
                                              .notifier)
                                          .markRead(
                                              byGroup[group]![i].id);
                                    }
                                  },
                                ),
                              ),
                              if (i != byGroup[group]!.length - 1)
                                const _RowDivider(),
                            ],
                          ],
                        ],
                        if (state.isLoadingMore)
                          const Padding(
                            padding: EdgeInsetsDirectional.all(
                                AppSpacing.lg),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadAllButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _ReadAllButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsetsDirectional.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  final NotificationModel item;
  final VoidCallback? onTap;

  const _NotifRow({required this.item, this.onTap});

  (IconData, Color, Color) _iconStyle() {
    switch (item.shortType) {
      case 'ServiceRequestAccepted':
      case 'ServiceRequestCompleted':
      case 'ProfessionalApproved':
        return (LucideIcons.checkCircle, AppColors.primaryLight, AppColors.primary);
      case 'ProfessionalOnTheWay':
        return (LucideIcons.navigation, AppColors.accentLight, AppColors.accent);
      case 'NewMessageNotification':
        return (
          LucideIcons.messageSquare,
          AppColors.info.withValues(alpha: 0.1),
          AppColors.info,
        );
      case 'ProfessionalArrived':
        return (
          LucideIcons.mapPin,
          AppColors.warning.withValues(alpha: 0.1),
          AppColors.warning,
        );
      case 'ReviewReceived':
        return (
          LucideIcons.star,
          AppColors.star.withValues(alpha: 0.12),
          AppColors.star,
        );
      case 'StoreApproved':
        return (LucideIcons.store, const Color(0xFFF3E8FF), const Color(0xFF7C3AED));
      default:
        return (LucideIcons.bell, AppColors.primaryLight, AppColors.primary);
    }
  }

  String _title(AppLocalizations l10n) {
    switch (item.shortType) {
      case 'ServiceRequestAccepted':
        return l10n.notifAcceptedTitle;
      case 'ProfessionalOnTheWay':
        return l10n.notifOnTheWayTitle;
      case 'NewMessageNotification':
        return l10n.notifNewMessageTitle;
      case 'ServiceRequestCompleted':
        return l10n.notifCompletedTitle;
      case 'ProfessionalArrived':
        return l10n.notifArrivedTitle;
      case 'ReviewReceived':
        return l10n.notifRatePromptTitle;
      case 'StoreApproved':
        return l10n.notifStoreApprovedTitle;
      case 'ProfessionalApproved':
        return l10n.notifProApprovedTitle;
      default:
        return item.shortType;
    }
  }

  String _body(AppLocalizations l10n) {
    // Use the preview from data if available (e.g. message notifications).
    final preview = item.data['preview'] as String?;
    if (preview != null && preview.isNotEmpty) return preview;

    switch (item.shortType) {
      case 'ServiceRequestAccepted':
        return l10n.notifAcceptedBody;
      case 'ProfessionalOnTheWay':
        return l10n.notifOnTheWayBody;
      case 'NewMessageNotification':
        return l10n.notifNewMessageBody;
      case 'ServiceRequestCompleted':
        return l10n.notifCompletedBody;
      case 'ProfessionalArrived':
        return l10n.notifArrivedBody;
      case 'ReviewReceived':
        return l10n.notifRatePromptBody;
      case 'StoreApproved':
        return l10n.notifStoreApprovedBody;
      case 'ProfessionalApproved':
        return l10n.notifProApprovedBody;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (iconData, iconBg, iconFg) = _iconStyle();
    final unread = !item.isRead;

    return InkWell(
      onTap: onTap,
      child: Container(
        color: unread
            ? AppColors.primary.withValues(alpha: 0.04)
            : Colors.transparent,
        padding: EdgeInsetsDirectional.fromSTEB(
          unread ? 36 : AppSpacing.screenPadding,
          AppSpacing.base,
          AppSpacing.screenPadding,
          AppSpacing.base,
        ),
        child: Stack(
          children: [
            if (unread)
              PositionedDirectional(
                start: -20,
                top: 0,
                bottom: 0,
                child: Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(iconData, size: 22, color: iconFg),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title(l10n),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _body(l10n),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.humanReadableTime ?? '',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: AppColors.textTertiary,
                        ),
                      ),
                    ],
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

class _NotificationsShimmer extends StatelessWidget {
  const _NotificationsShimmer();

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
            padding: EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerBox(width: 44, height: 44, radius: 14),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ShimmerBox(height: 14, width: 140, radius: 7),
                      SizedBox(height: 6),
                      ShimmerBox(height: 12, radius: 6),
                      SizedBox(height: 6),
                      ShimmerBox(height: 10, width: 80, radius: 5),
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

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        height: 1,
        color: isDark ? AppColors.dDivider : AppColors.divider,
      ),
    );
  }
}
