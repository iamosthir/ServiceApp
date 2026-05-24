import 'dart:math' as math;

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
import '../data/chat_data.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import '../providers/chat_provider.dart';

class ConversationListScreen extends ConsumerStatefulWidget {
  const ConversationListScreen({super.key});

  @override
  ConsumerState<ConversationListScreen> createState() =>
      _ConversationListScreenState();
}

class _ConversationListScreenState
    extends ConsumerState<ConversationListScreen> {
  ConversationFilter _filter = ConversationFilter.all;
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
    if (position.pixels >= position.maxScrollExtent * 0.8) {
      ref.read(conversationListProvider.notifier).loadMore();
    }
  }

  List<ConversationModel> _applyFilter(List<ConversationModel> items) {
    switch (_filter) {
      case ConversationFilter.all:
        return items;
      case ConversationFilter.activeOrders:
        return items.where((c) => c.hasActiveOrder).toList(growable: false);
      case ConversationFilter.unread:
        return items.where((c) => c.unreadCount > 0).toList(growable: false);
    }
  }

  void _openConversation(BuildContext context, ConversationModel c) {
    context.push(AppRoutes.chatRoomFor(c.uuid));
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    ConversationModel c,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.chatDeleteConfirmTitle),
        content: Text(l10n.chatDeleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.chatDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref
          .read(conversationListProvider.notifier)
          .deleteConversation(c.uuid);
    }
  }

  Future<void> _confirmAndBlock(
    BuildContext context,
    ConversationModel c,
  ) async {
    final l10n = context.l10n;
    final name = c.otherParticipant.fullName.isEmpty
        ? l10n.chatListTitle
        : c.otherParticipant.fullName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.chatBlockConfirmTitle(name)),
        content: Text(l10n.chatBlockConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.chatBlockAction),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await ref
        .read(conversationListProvider.notifier)
        .blockConversationPeer(c.uuid);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          ok ? l10n.chatBlockSuccess(name) : l10n.chatBlockFailed,
        ),
        backgroundColor: ok ? AppColors.primaryDark : AppColors.error,
      ),
    );
  }

  Future<void> _showActionsSheet(
    BuildContext context,
    ConversationModel c,
  ) async {
    final action = await showModalBottomSheet<_ConversationAction>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadiusDirectional.only(
          topStart: Radius.circular(20),
          topEnd: Radius.circular(20),
        ),
      ),
      builder: (ctx) => _ConversationActionsSheet(conversation: c),
    );
    if (action == null) return;
    if (!mounted) return;
    switch (action) {
      case _ConversationAction.delete:
        await _confirmAndDelete(context, c);
        break;
      case _ConversationAction.block:
        await _confirmAndBlock(context, c);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final asyncState = ref.watch(conversationListProvider);
    final myId = ref.watch(
      authStateProvider.select((s) => s.currentUser?.idAsInt),
    );

    final totalCount = asyncState.maybeWhen(
      data: (s) => s.total,
      orElse: () => 0,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Header drops in from above with a snappy curve.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              duration: const Duration(milliseconds: 550),
              beginOffset: const Offset(0, -0.45),
              curve: Curves.easeOutCubic,
              child: _TopBar(count: totalCount),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Search field pops in with an overshoot.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 140),
              duration: const Duration(milliseconds: 600),
              beginOffset: Offset.zero,
              beginScale: 0.85,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: const _SearchField(),
            ),
            const SizedBox(height: AppSpacing.md),
            // Filter chips sweep in from the start edge.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 280),
              duration: const Duration(milliseconds: 600),
              beginOffset: const Offset(-0.25, 0),
              curve: Curves.easeOutCubic,
              child: _FilterChips(
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: asyncState.when(
                loading: () => const _LoadingState(),
                error: (e, _) => _ErrorState(
                  message: e.toString(),
                  onRetry: () =>
                      ref.read(conversationListProvider.notifier).refresh(),
                ),
                data: (state) {
                  final filtered = _applyFilter(state.items);
                  if (filtered.isEmpty) {
                    return AnimatedEntrance(
                      delay: const Duration(milliseconds: 420),
                      duration: const Duration(milliseconds: 650),
                      beginOffset: const Offset(0, 0.12),
                      beginScale: 0.85,
                      curve: Curves.easeOutCubic,
                      scaleCurve: Curves.easeOutBack,
                      child: _EmptyState(
                        title: l10n.chatEmptyTitle,
                        body: l10n.chatEmptyBody,
                      ),
                    );
                  }
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () => ref
                        .read(conversationListProvider.notifier)
                        .refresh(),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsetsDirectional.only(
                        bottom: AppSpacing.xxl,
                      ),
                      itemCount: filtered.length + (state.isLoadingMore ? 1 : 0),
                      separatorBuilder: (_, _) => const _ConversationDivider(),
                      itemBuilder: (context, index) {
                        if (index >= filtered.length) {
                          return const Padding(
                            padding: EdgeInsetsDirectional.symmetric(
                              vertical: AppSpacing.lg,
                            ),
                            child: Center(
                              child: SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          );
                        }
                        final delay = Duration(
                          milliseconds: 420 + (index.clamp(0, 8) * 80),
                        );
                        final c = filtered[index];
                        // Tiles alternate sliding from start vs end edge with
                        // a scale pop, like a deck fanning out.
                        return AnimatedEntrance(
                          delay: delay,
                          duration: const Duration(milliseconds: 650),
                          beginOffset: Offset(index.isEven ? -0.4 : 0.4, 0),
                          beginScale: 0.85,
                          curve: Curves.easeOutCubic,
                          scaleCurve: Curves.easeOutBack,
                          child: Dismissible(
                            key: ValueKey('conv-${c.uuid}'),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: AppColors.error,
                              alignment: AlignmentDirectional.centerEnd,
                              padding: const EdgeInsetsDirectional.symmetric(
                                horizontal: AppSpacing.lg,
                              ),
                              child: const Icon(
                                LucideIcons.trash2,
                                color: Colors.white,
                              ),
                            ),
                            confirmDismiss: (_) async {
                              await _confirmAndDelete(context, c);
                              return false;
                            },
                            child: _ConversationTile(
                              data: c,
                              currentUserId: myId,
                              onTap: () => _openConversation(context, c),
                              onLongPress: () => _showActionsSheet(context, c),
                            ),
                          ),
                        );
                      },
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

class _TopBar extends StatelessWidget {
  final int count;
  const _TopBar({required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.sm,
        AppSpacing.screenPadding,
        AppSpacing.base,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.chatListTitle,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.chatListCount(count),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          _IconButtonSquare(
            icon: LucideIcons.plus,
            semanticLabel: l10n.chatNewConversation,
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

class _IconButtonSquare extends StatelessWidget {
  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onTap;

  const _IconButtonSquare({
    required this.icon,
    required this.semanticLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 20, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        child: Row(
          children: [
            const Icon(
              LucideIcons.search,
              size: 18,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.l10n.chatListSearchHint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  final ConversationFilter selected;
  final ValueChanged<ConversationFilter> onSelected;

  const _FilterChips({required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 32,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        children: [
          _FilterChip(
            label: l10n.chatFilterAll,
            active: selected == ConversationFilter.all,
            onTap: () => onSelected(ConversationFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: l10n.chatFilterActiveOrders,
            icon: LucideIcons.clock,
            active: selected == ConversationFilter.activeOrders,
            onTap: () => onSelected(ConversationFilter.activeOrders),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: l10n.chatFilterUnread,
            active: selected == ConversationFilter.unread,
            onTap: () => onSelected(ConversationFilter.unread),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool active;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = active ? AppColors.primaryDark : AppColors.surface;
    final borderColor = active ? AppColors.primaryDark : AppColors.divider;
    final fg = active ? Colors.white : AppColors.textSecondary;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 32,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: fg),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationDivider extends StatelessWidget {
  const _ConversationDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: const Divider(
        height: 1,
        thickness: 1,
        color: Color(0xFFF3F4F6),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ConversationModel data;
  final int? currentUserId;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _ConversationTile({
    required this.data,
    required this.currentUserId,
    required this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasUnread = data.unreadCount > 0;
    final timeColor = hasUnread ? AppColors.primary : AppColors.textTertiary;
    final peer = data.otherParticipant;

    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: 14,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ConversationAvatar(
              initials: initialsFor(peer.fullName),
              color: avatarColorForId(peer.id),
              online: peer.isOnline,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          peer.fullName.isEmpty
                              ? l10n.chatListTitle
                              : peer.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (data.lastMessageAt != null)
                        Text(
                          _formatRelative(context, data.lastMessageAt!),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 11,
                            color: timeColor,
                            fontWeight: hasUnread
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _PreviewContent(
                          conversation: data,
                          currentUserId: currentUserId,
                        ),
                      ),
                      if (hasUnread) ...[
                        const SizedBox(width: AppSpacing.sm),
                        _UnreadBadge(count: data.unreadCount),
                      ],
                    ],
                  ),
                  if (data.isBlocked) ...[
                    const SizedBox(height: 6),
                    _BlockedTag(label: l10n.chatBlockedBadge),
                  ] else if (data.hasActiveOrder) ...[
                    const SizedBox(height: 6),
                    _ActiveOrderTag(label: l10n.chatActiveOrderTag),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatRelative(BuildContext context, DateTime time) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) {
      return l10n.chatRelativeMin(0);
    }
    if (diff.inMinutes < 60) {
      return l10n.chatRelativeMin(diff.inMinutes);
    }
    if (diff.inHours < 24) {
      return l10n.chatRelativeHour(diff.inHours);
    }
    if (diff.inDays == 1) {
      return l10n.chatRelativeYesterday;
    }
    if (diff.inDays < 7) {
      const weekdays = [
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];
      return weekdays[(time.weekday - 1) % 7];
    }
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[time.month - 1]} ${time.day}';
  }
}

class _ConversationAvatar extends StatelessWidget {
  final String initials;
  final Color color;
  final bool online;

  const _ConversationAvatar({
    required this.initials,
    required this.color,
    required this.online,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (online)
            PositionedDirectional(
              bottom: -1,
              end: -1,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.background,
                    width: 2.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PreviewContent extends StatelessWidget {
  final ConversationModel conversation;
  final int? currentUserId;

  const _PreviewContent({
    required this.conversation,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final hasUnread = conversation.unreadCount > 0;
    final last = conversation.lastMessage;

    if (last == null) {
      return Text(
        l10n.commonEmpty,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          color: AppColors.textTertiary,
        ),
      );
    }

    if (last.type == MessageType.image) {
      return Row(
        children: [
          const Icon(
            LucideIcons.image,
            size: 14,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.chatPreviewPhoto,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }

    if (last.type == MessageType.location) {
      return Row(
        children: [
          const Icon(
            LucideIcons.mapPin,
            size: 14,
            color: AppColors.textTertiary,
          ),
          const SizedBox(width: 4),
          Text(
            l10n.chatRoomSharedLocation,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }

    final outgoing = isOutgoingPreview(conversation, currentUserId);
    final rawBody = (last.body ?? '').trim();
    // Keep the list row single-line: truncate the body itself to 10
    // chars + ellipsis before the "You:" prefix is applied.
    final body = rawBody.length > 10 ? '${rawBody.substring(0, 10)}...' : rawBody;
    final previewText =
        outgoing ? l10n.chatPreviewYouPrefix(body) : body;
    return Text(
      previewText,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        fontSize: 13,
        color: hasUnread ? AppColors.textPrimary : AppColors.textSecondary,
        fontWeight: hasUnread ? FontWeight.w500 : FontWeight.w400,
      ),
    );
  }
}

class _UnreadBadge extends StatelessWidget {
  final int count;
  const _UnreadBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Text(
        '${math.min(count, 99)}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

class _BlockedTag extends StatelessWidget {
  final String label;
  const _BlockedTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 7,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.ban,
            size: 10,
            color: AppColors.error,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.error,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveOrderTag extends StatelessWidget {
  final String label;
  const _ActiveOrderTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 7,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.clock,
            size: 10,
            color: AppColors.primaryDark,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: AppColors.primaryDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingState extends StatelessWidget {
  const _LoadingState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SizedBox(
        width: 28,
        height: 28,
        child: CircularProgressIndicator(
          strokeWidth: 2.6,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorState({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.huge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.alertCircle,
              size: 36,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.commonError,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(
            onPressed: onRetry,
            child: Text(l10n.commonRetry),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String title;
  final String body;

  const _EmptyState({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.huge,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.messageCircle,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

enum _ConversationAction { delete, block }

class _ConversationActionsSheet extends StatelessWidget {
  final ConversationModel conversation;

  const _ConversationActionsSheet({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final peer = conversation.otherParticipant;
    final displayName = peer.fullName.isEmpty
        ? l10n.chatListTitle
        : peer.fullName;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Row(
                children: [
                  _ConversationAvatar(
                    initials: initialsFor(displayName),
                    color: avatarColorForId(peer.id),
                    online: peer.isOnline,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.chatActionsSheetTitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
            _ActionRow(
              icon: LucideIcons.trash2,
              label: l10n.chatDeleteAction,
              color: AppColors.error,
              onTap: () => Navigator.of(context).pop(_ConversationAction.delete),
            ),
            const Divider(height: 1, thickness: 1, color: Color(0xFFF3F4F6)),
            _ActionRow(
              icon: LucideIcons.ban,
              label: l10n.chatBlockAction,
              color: AppColors.error,
              onTap: () => Navigator.of(context).pop(_ConversationAction.block),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(
              label,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
