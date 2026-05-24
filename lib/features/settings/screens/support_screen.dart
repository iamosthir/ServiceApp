import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../support/data/models/ticket_model.dart';
import '../../support/providers/support_provider.dart';
import '../widgets/sub_screen_header.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final asyncState = ref.watch(ticketListProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(
              title: l10n.supportTitle,
              action: _HeaderPlusButton(
                onTap: () => context.push(AppRoutes.createTicket),
              ),
            ),
            Expanded(
              child: asyncState.when(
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
                        onTap: () =>
                            ref.read(ticketListProvider.notifier).refresh(),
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
                data: (state) {
                  final tickets = state.items;
                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.read(ticketListProvider.notifier).refresh(),
                    child: ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        AppSpacing.screenPadding,
                        0,
                        AppSpacing.screenPadding,
                        AppSpacing.lg,
                      ),
                      children: [
                        AnimatedEntrance(
                          delay: Duration.zero,
                          child: _HelpHero(
                            title: l10n.supportHeroTitle,
                            body: l10n.supportHeroBody,
                            cta: l10n.supportNewTicket,
                            onTap: () => context.push(AppRoutes.createTicket),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AnimatedEntrance(
                          delay: const Duration(milliseconds: 80),
                          child: Text(
                            l10n.supportRecentTickets,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        ...List<Widget>.generate(tickets.length, (i) {
                          final ticket = tickets[i];
                          return AnimatedEntrance(
                            key: ValueKey('ticket-${ticket.uuid}'),
                            delay: Duration(milliseconds: 160 + (i * 80)),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.only(
                                bottom: AppSpacing.md,
                              ),
                              child: _TicketCard(
                                ticket: ticket,
                                onTap: () => context.push(
                                  AppRoutes.ticketDetailFor(ticket.uuid),
                                ),
                              ),
                            ),
                          );
                        }),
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

class _HeaderPlusButton extends StatelessWidget {
  final VoidCallback onTap;

  const _HeaderPlusButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: const Icon(
            LucideIcons.plus,
            size: 20,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

class _HelpHero extends StatelessWidget {
  final String title;
  final String body;
  final String cta;
  final VoidCallback onTap;

  const _HelpHero({
    required this.title,
    required this.body,
    required this.cta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.plus,
                    size: 18,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    cta,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

class _TicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onTap;

  const _TicketCard({required this.ticket, required this.onTap});

  (String, Color) _priorityLabel(AppLocalizations l10n) {
    switch (ticket.priority) {
      case 'high':
        return (l10n.ticketPriorityHigh, AppColors.error);
      case 'medium':
        return (l10n.ticketPriorityMedium, AppColors.warning);
      case 'low':
        return (l10n.ticketPriorityLow, AppColors.success);
      case 'urgent':
        return (l10n.ticketPriorityUrgent, AppColors.error);
      default:
        return (l10n.ticketPriorityMedium, AppColors.warning);
    }
  }

  (String, Color, Color) _statusInfo(AppLocalizations l10n) {
    switch (ticket.status) {
      case 'open':
        return (
          l10n.ticketStatusOpen,
          AppColors.warning.withValues(alpha: 0.1),
          AppColors.warning,
        );
      case 'in_progress' || 'waiting_reply':
        return (
          l10n.ticketStatusInProgress,
          AppColors.info.withValues(alpha: 0.1),
          AppColors.info,
        );
      case 'resolved' || 'closed':
        return (
          l10n.ticketStatusResolved,
          AppColors.success.withValues(alpha: 0.1),
          AppColors.success,
        );
      default:
        return (
          l10n.ticketStatusOpen,
          AppColors.warning.withValues(alpha: 0.1),
          AppColors.warning,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final (priorityLabel, priorityColor) = _priorityLabel(l10n);
    final (statusLabel, statusBg, statusFg) = _statusInfo(l10n);

    return Material(
      color: isDark ? AppColors.dSurface : AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsetsDirectional.all(18),
          decoration: BoxDecoration(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'TKT-${ticket.id.toString().padLeft(4, '0')}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textTertiary,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: priorityColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              priorityLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: priorityColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          ticket.subject,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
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
                ticket.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 13,
                  color: AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                ticket.createdAt?.toIso8601String().split('T').first ?? '',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
