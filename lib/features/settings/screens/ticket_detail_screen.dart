import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../support/data/models/ticket_model.dart';
import '../../support/providers/support_provider.dart';
import '../widgets/sub_screen_header.dart';

class TicketDetailScreen extends ConsumerStatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  ConsumerState<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends ConsumerState<TicketDetailScreen> {
  final _replyCtrl = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _replyCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendReply() async {
    final body = _replyCtrl.text.trim();
    if (body.isEmpty || _isSending) return;

    setState(() => _isSending = true);

    final success = await ref
        .read(ticketDetailProvider(widget.ticketId).notifier)
        .sendReply(body);

    if (!mounted) return;
    setState(() => _isSending = false);

    if (success) {
      _replyCtrl.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final asyncTicket = ref.watch(ticketDetailProvider(widget.ticketId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.ticketDetailTitle),
            Expanded(
              child: asyncTicket.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (error, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.commonError,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      GestureDetector(
                        onTap: () => ref
                            .read(
                              ticketDetailProvider(widget.ticketId).notifier,
                            )
                            .refresh(),
                        child: Text(
                          l10n.commonRetry,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                data: (ticket) => Column(
                  children: [
                    AnimatedEntrance(
                      delay: Duration.zero,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.screenPadding,
                          0,
                          AppSpacing.screenPadding,
                          AppSpacing.md,
                        ),
                        child: _TicketInfoCard(ticket: ticket),
                      ),
                    ),
                    Expanded(
                      child: _buildRepliesList(ticket),
                    ),
                    _ReplyBar(
                      controller: _replyCtrl,
                      hint: l10n.ticketReplyHint,
                      isSending: _isSending,
                      onSend: _sendReply,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepliesList(TicketModel ticket) {
    // Build a list with the description as the first "user" message, then replies
    final allMessages = <_DisplayMessage>[
      _DisplayMessage(
        body: ticket.description,
        isAdmin: false,
        createdAt: ticket.createdAt,
      ),
      ...ticket.replies.map((r) => _DisplayMessage(
            body: r.body,
            isAdmin: r.isAdmin,
            createdAt: r.createdAt,
          )),
    ];

    return ListView.builder(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      itemCount: allMessages.length,
      itemBuilder: (context, i) {
        return AnimatedEntrance(
          delay: Duration(milliseconds: 80 + (i * 80)),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
            child: _ChatBubble(message: allMessages[i]),
          ),
        );
      },
    );
  }
}

class _DisplayMessage {
  final String body;
  final bool isAdmin;
  final DateTime? createdAt;

  const _DisplayMessage({
    required this.body,
    required this.isAdmin,
    this.createdAt,
  });
}

class _TicketInfoCard extends StatelessWidget {
  final TicketModel ticket;

  const _TicketInfoCard({required this.ticket});

  (String, Color, Color) _statusInfo(AppLocalizations l10n) {
    switch (ticket.status) {
      case 'open':
        return (l10n.ticketStatusOpen, AppColors.warning.withValues(alpha: 0.1), AppColors.warning);
      case 'in_progress' || 'waiting_reply':
        return (l10n.ticketStatusInProgress, AppColors.info.withValues(alpha: 0.1), AppColors.info);
      case 'resolved' || 'closed':
        return (l10n.ticketStatusResolved, AppColors.success.withValues(alpha: 0.1), AppColors.success);
      default:
        return (l10n.ticketStatusOpen, AppColors.warning.withValues(alpha: 0.1), AppColors.warning);
    }
  }

  (String, Color) _priorityInfo(AppLocalizations l10n) {
    switch (ticket.priority) {
      case 'high':
        return (l10n.ticketPriorityHigh, AppColors.error);
      case 'urgent':
        return (l10n.ticketPriorityUrgent, AppColors.error);
      case 'medium':
        return (l10n.ticketPriorityMedium, AppColors.warning);
      case 'low':
        return (l10n.ticketPriorityLow, AppColors.success);
      default:
        return (l10n.ticketPriorityMedium, AppColors.warning);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final (statusLabel, statusBg, statusFg) = _statusInfo(l10n);
    final (priorityLabel, priorityColor) = _priorityInfo(l10n);
    final dateStr = ticket.createdAt?.toIso8601String().split('T').first ?? '';

    return Container(
      padding: const EdgeInsetsDirectional.all(18),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'TKT-${ticket.id.toString().padLeft(4, '0')}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: statusFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            ticket.subject,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                LucideIcons.alertCircle,
                size: 14,
                color: priorityColor,
              ),
              const SizedBox(width: 4),
              Text(
                priorityLabel,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: priorityColor,
                ),
              ),
              const SizedBox(width: 16),
              const Icon(
                LucideIcons.clock,
                size: 14,
                color: AppColors.textTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                dateStr,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
          if (ticket.serviceRequestId != null) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 12,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.clipboardList,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.ticketOrderRef(
                      'ORD-${ticket.serviceRequestId.toString().padLeft(4, '0')}',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final _DisplayMessage message;

  const _ChatBubble({required this.message});

  String _formatTime(DateTime? dt) {
    if (dt == null) return '';
    return DateFormat('dd MMM, hh:mm a').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = !message.isAdmin;
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    final bubbleColor = isUser
        ? AppColors.primary
        : isDark
            ? AppColors.dSurface
            : AppColors.surface;
    final textColor = isUser
        ? Colors.white
        : isDark
            ? AppColors.dTextPrimary
            : AppColors.textPrimary;
    final timeColor = isUser
        ? Colors.white.withValues(alpha: 0.6)
        : AppColors.textTertiary;

    return Row(
      mainAxisAlignment:
          isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.78,
          ),
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: bubbleColor,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(20),
                topEnd: const Radius.circular(20),
                bottomStart: Radius.circular(isUser ? 20 : 6),
                bottomEnd: Radius.circular(isUser ? 6 : 20),
              ),
              boxShadow: isUser
                  ? null
                  : const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!isUser)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 4),
                    child: Text(
                      l10n.ticketSupportTeam,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                Text(
                  message.body,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14,
                    color: textColor,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(
                      fontSize: 10,
                      color: timeColor,
                    ),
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

class _ReplyBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final bool isSending;
  final VoidCallback onSend;

  const _ReplyBar({
    required this.controller,
    required this.hint,
    this.isSending = false,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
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
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(18, 4, 6, 4),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.dBackground
                      : AppColors.background,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller,
                        style:
                            theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
                        cursorColor: AppColors.primary,
                        decoration: InputDecoration(
                          isCollapsed: true,
                          border: InputBorder.none,
                          hintText: hint,
                          hintStyle: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    isSending
                        ? const SizedBox(
                            width: 40,
                            height: 40,
                            child: Padding(
                              padding: EdgeInsetsDirectional.all(10),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          )
                        : _SendButton(onTap: onSend),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  final VoidCallback onTap;

  const _SendButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.send,
          size: 18,
          color: Colors.white,
        ),
      ),
    );
  }
}
