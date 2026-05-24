import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../reports/data/report_repository.dart';
import '../../reports/data/report_target.dart';
import '../../service_requests/data/service_request_repository.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../data/chat_data.dart';
import '../data/models/conversation_model.dart';
import '../providers/chat_provider.dart';
import '../providers/messages_provider.dart';

class ChatInfoScreen extends ConsumerStatefulWidget {
  final String conversationId;

  const ChatInfoScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatInfoScreen> createState() => _ChatInfoScreenState();
}

class _ChatInfoScreenState extends ConsumerState<ChatInfoScreen> {
  bool _busy = false;

  ConversationModel? _resolveConversation() {
    final fromRoom = ref
        .watch(messagesProvider(widget.conversationId))
        .maybeWhen(data: (s) => s.conversation, orElse: () => null);
    if (fromRoom != null) return fromRoom;
    final list = ref
        .watch(conversationListProvider)
        .maybeWhen(data: (s) => s.items, orElse: () => const []);
    for (final c in list) {
      if (c.uuid == widget.conversationId) return c;
    }
    return null;
  }

  String _sanitizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9+]'), '');

  Future<void> _launchPhone(String phone) async {
    final errorMsg = context.l10n.commonError;
    final uri = Uri.parse('tel:${_sanitizePhone(phone)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
    } catch (_) {}
    _snack(errorMsg);
  }

  Future<void> _launchWhatsApp(String phone) async {
    final errorMsg = context.l10n.commonError;
    final sanitized = _sanitizePhone(phone);
    final uri = Uri.parse('whatsapp://send?phone=$sanitized');
    final fallback = Uri.parse('https://wa.me/$sanitized');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
        return;
      }
      if (await canLaunchUrl(fallback)) {
        await launchUrl(fallback, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}
    _snack(errorMsg);
  }

  void _openReport(ConversationModel c) {
    final l10n = context.l10n;
    final peer = c.otherParticipant;
    context.push(
      AppRoutes.submitReport,
      extra: ReportTarget(
        type: ReportableType.user,
        id: peer.id,
        name: peer.fullName.isEmpty ? l10n.chatListTitle : peer.fullName,
      ),
    );
  }

  Future<void> _handleBlock(ConversationModel c) async {
    if (_busy) return;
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
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(conversationListProvider.notifier)
        .blockConversationPeer(c.uuid);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref
          .read(messagesProvider(c.uuid).notifier)
          .applyBlockState(blockedByMe: true);
    }
    _snack(ok ? l10n.chatBlockSuccess(name) : l10n.chatBlockFailed);
  }

  Future<void> _handleUnblock(ConversationModel c) async {
    if (_busy) return;
    final l10n = context.l10n;
    final name = c.otherParticipant.fullName.isEmpty
        ? l10n.chatListTitle
        : c.otherParticipant.fullName;
    setState(() => _busy = true);
    final ok = await ref
        .read(conversationListProvider.notifier)
        .unblockConversationPeer(c.uuid);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      ref
          .read(messagesProvider(c.uuid).notifier)
          .applyBlockState(blockedByMe: false);
    }
    _snack(
      ok ? l10n.chatInfoUnblockSuccess(name) : l10n.chatInfoUnblockFailed,
    );
  }

  Future<void> _handleCancelOrder(ConversationModel c) async {
    if (_busy) return;
    final l10n = context.l10n;
    final orderUuid = c.serviceRequestUuid;
    if (orderUuid == null || orderUuid.isEmpty) return;
    final reason = await _openCancelReasonSheet();
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final repo = ref.read(serviceRequestRepositoryProvider);
    final result = await repo.cancelOrder(uuid: orderUuid, reason: reason);
    if (!mounted) return;
    setState(() => _busy = false);
    result.when(
      success: (_) {
        invalidateOrderCaches(ref, affectedUuid: orderUuid);
        _snack(l10n.chatInfoCancelOrderSuccess);
      },
      failure: (e) => _snack(
        e.toString().isEmpty ? l10n.chatInfoCancelOrderFailed : e.toString(),
      ),
    );
  }

  Future<String?> _openCancelReasonSheet() {
    final l10n = context.l10n;
    final controller = TextEditingController();
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final theme = Theme.of(sheetCtx);
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(AppSpacing.radiusLg),
                topRight: Radius.circular(AppSpacing.radiusLg),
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
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Text(
                  l10n.chatInfoCancelOrderTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: controller,
                  maxLines: 3,
                  autofocus: true,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    hintText: l10n.chatInfoCancelOrderHint,
                    filled: true,
                    fillColor: AppColors.background,
                    contentPadding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusMd,
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.error,
                        ),
                        onPressed: () {
                          final text = controller.text.trim();
                          if (text.isEmpty) {
                            ScaffoldMessenger.of(sheetCtx).showSnackBar(
                              SnackBar(
                                content: Text(l10n.chatInfoCancelReasonRequired),
                              ),
                            );
                            return;
                          }
                          Navigator.of(sheetCtx).pop(text);
                        },
                        child: Text(l10n.chatInfoCancelOrderSubmit),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ).whenComplete(controller.dispose);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conversation = _resolveConversation();
    final isProfessional =
        ref.watch(authStateProvider).currentUser?.isProfessional ?? false;

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBodyBehindAppBar: true,
      body: conversation == null
          ? const _LoadingState()
          : _InfoContent(
              conversation: conversation,
              isProfessional: isProfessional,
              busy: _busy,
              onCall: _launchPhone,
              onWhatsApp: _launchWhatsApp,
              onReport: () => _openReport(conversation),
              onBlock: () => _handleBlock(conversation),
              onUnblock: () => _handleUnblock(conversation),
              onCancelOrder: () => _handleCancelOrder(conversation),
            ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Layout
// ════════════════════════════════════════════════════════════════════════

class _InfoContent extends StatelessWidget {
  final ConversationModel conversation;
  final bool isProfessional;
  final bool busy;
  final ValueChanged<String> onCall;
  final ValueChanged<String> onWhatsApp;
  final VoidCallback onReport;
  final VoidCallback onBlock;
  final VoidCallback onUnblock;
  final VoidCallback onCancelOrder;

  const _InfoContent({
    required this.conversation,
    required this.isProfessional,
    required this.busy,
    required this.onCall,
    required this.onWhatsApp,
    required this.onReport,
    required this.onBlock,
    required this.onUnblock,
    required this.onCancelOrder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final peer = conversation.otherParticipant;
    final phone = peer.phone;
    final canCall = phone != null && phone.isNotEmpty;
    final hasOrder = conversation.hasActiveOrder;
    final isBlocked = conversation.blockedByMe;
    final name = peer.fullName.isEmpty ? l10n.chatListTitle : peer.fullName;
    final showCancelOrder = isProfessional && hasOrder;

    // Overlap the quick-actions card on top of the hero gradient using a
    // single-parent Stack. A CustomScrollView / Transform.translate across
    // sibling slivers would get clipped by each sliver's paint rect and
    // the icons end up painting *under* the gradient.
    const double overlap = 32;

    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _HeroHeader(peer: peer, name: name),
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: -overlap,
                child: AnimatedEntrance(
                  delay: const Duration(milliseconds: 120),
                  beginOffset: const Offset(0, 0.1),
                  child: _QuickActions(
                    canCall: canCall,
                    hasOrder: hasOrder,
                    orderUuid: conversation.serviceRequestUuid,
                    onCall:
                        canCall && !busy ? () => onCall(phone) : null,
                    onWhatsApp:
                        canCall && !busy ? () => onWhatsApp(phone) : null,
                  ),
                ),
              ),
            ],
          ),
          // Reserve the vertical space that the quick-actions card eats
          // from the hero via its negative `bottom`, plus a small gap
          // before the next section.
          const SizedBox(height: overlap + AppSpacing.lg),
          if (hasOrder)
            AnimatedEntrance(
              delay: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                child: _LinkedOrderCard(
                  orderId: '${conversation.serviceRequestId}',
                  orderUuid: conversation.serviceRequestUuid,
                ),
              ),
            ),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 260),
            child: _SectionTitle(label: l10n.chatInfoSafetyTitle),
          ),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 300),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screenPadding,
                0,
                AppSpacing.screenPadding,
                AppSpacing.lg,
              ),
              child: _ActionsCard(
                children: [
                  _ActionRow(
                    icon: LucideIcons.flag,
                    iconBg: AppColors.warning,
                    title: l10n.chatInfoReport,
                    subtitle: l10n.chatInfoReportSubtitle,
                    onTap: busy ? null : onReport,
                  ),
                  const _Separator(),
                  if (isBlocked)
                    _ActionRow(
                      icon: LucideIcons.userCheck,
                      iconBg: AppColors.success,
                      title: l10n.chatInfoUnblock,
                      subtitle: l10n.chatInfoUnblockSubtitle(name),
                      onTap: busy ? null : onUnblock,
                    )
                  else
                    _ActionRow(
                      icon: LucideIcons.ban,
                      iconBg: AppColors.error,
                      title: l10n.chatInfoBlock,
                      subtitle: l10n.chatInfoBlockSubtitle(name),
                      onTap: busy ? null : onBlock,
                      destructive: true,
                    ),
                ],
              ),
            ),
          ),
          if (showCancelOrder) ...[
            AnimatedEntrance(
              delay: const Duration(milliseconds: 340),
              child: _SectionTitle(label: l10n.chatInfoOrderActionsTitle),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 380),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                child: _DestructiveActionCard(
                  icon: LucideIcons.xCircle,
                  title: l10n.chatInfoCancelOrder,
                  subtitle: l10n.chatInfoCancelOrderSubtitle,
                  onTap: busy ? null : onCancelOrder,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Hero — gradient banner + avatar + identity
// ════════════════════════════════════════════════════════════════════════

class _HeroHeader extends StatelessWidget {
  final ConversationParticipant peer;
  final String name;

  const _HeroHeader({required this.peer, required this.name});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        topPadding + AppSpacing.sm,
        AppSpacing.screenPadding,
        AppSpacing.huge,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
          ],
        ),
        borderRadius: BorderRadiusDirectional.only(
          bottomStart: Radius.circular(AppSpacing.radiusLg),
          bottomEnd: Radius.circular(AppSpacing.radiusLg),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _GlassIconButton(
                icon: isRtl
                    ? LucideIcons.chevronRight
                    : LucideIcons.chevronLeft,
                onTap: () {
                  if (context.canPop()) context.pop();
                },
              ),
              const Spacer(),
              Text(
                l10n.chatInfoTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              const Spacer(),
              const _GlassIconButtonPlaceholder(),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 0),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(36),
                  ),
                ),
                Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: avatarColorForId(peer.id),
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4),
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initialsFor(peer.fullName),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (peer.isOnline)
                  PositionedDirectional(
                    bottom: 4,
                    end: 4,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 40),
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(height: 6),
          AnimatedEntrance(
            delay: const Duration(milliseconds: 80),
            child: _StatusPill(isOnline: peer.isOnline),
          ),
        ],
      ),
    );
  }
}

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 20, color: Colors.white),
        ),
      ),
    );
  }
}

class _GlassIconButtonPlaceholder extends StatelessWidget {
  const _GlassIconButtonPlaceholder();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 40, height: 40);
}

class _StatusPill extends StatelessWidget {
  final bool isOnline;

  const _StatusPill({required this.isOnline});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isOnline ? AppColors.success : Colors.white70,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isOnline ? l10n.chatInfoOnline : l10n.chatInfoOffline,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Quick actions — floating card with circular buttons
// ════════════════════════════════════════════════════════════════════════

class _QuickActions extends StatelessWidget {
  final bool canCall;
  final bool hasOrder;
  final String? orderUuid;
  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  const _QuickActions({
    required this.canCall,
    required this.hasOrder,
    required this.orderUuid,
    required this.onCall,
    required this.onWhatsApp,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final canOpenOrder =
        hasOrder && orderUuid != null && orderUuid!.isNotEmpty;
    final tiles = <Widget>[
      _QuickActionTile(
        icon: LucideIcons.phone,
        label: l10n.chatInfoQuickCall,
        color: AppColors.primary,
        onTap: onCall,
      ),
      _QuickActionTile(
        icon: LucideIcons.messageCircle,
        label: l10n.chatInfoQuickWhatsApp,
        color: const Color(0xFF25D366),
        onTap: onWhatsApp,
      ),
      if (canOpenOrder)
        _QuickActionTile(
          icon: LucideIcons.clipboardList,
          label: l10n.chatInfoQuickViewOrder,
          color: AppColors.accent,
          onTap: () => context.push(AppRoutes.orderDetailFor(orderUuid!)),
        ),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          boxShadow: const [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 30,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              Expanded(child: tiles[i]),
              if (i < tiles.length - 1)
                Container(
                  width: 1,
                  height: 44,
                  color: AppColors.divider,
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            vertical: AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: disabled ? 0.08 : 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: disabled ? color.withValues(alpha: 0.4) : color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: disabled
                      ? AppColors.textTertiary
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Linked order — colorful accent card
// ════════════════════════════════════════════════════════════════════════

class _LinkedOrderCard extends StatelessWidget {
  final String orderId;
  final String? orderUuid;

  const _LinkedOrderCard({required this.orderId, this.orderUuid});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final canOpen = orderUuid != null && orderUuid!.isNotEmpty;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: canOpen
            ? () => context.push(AppRoutes.orderDetailFor(orderUuid!))
            : null,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.base,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                AppColors.primaryLight,
                Color(0xFFF3FBF6),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.32),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.clipboardList,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.chatInfoOrderLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.chatInfoOrderId(orderId),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              if (canOpen)
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isRtl
                        ? LucideIcons.chevronLeft
                        : LucideIcons.chevronRight,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// Section title + actions card
// ════════════════════════════════════════════════════════════════════════

class _SectionTitle extends StatelessWidget {
  final String label;

  const _SectionTitle({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        0,
        AppSpacing.screenPadding,
        AppSpacing.sm,
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textTertiary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _ActionsCard extends StatelessWidget {
  final List<Widget> children;

  const _ActionsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: const [
          BoxShadow(
            color: AppColors.cardShadow,
            blurRadius: 24,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _ActionRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool destructive;

  const _ActionRow({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final disabled = onTap == null;
    final titleColor = destructive
        ? AppColors.error
        : (disabled ? AppColors.textTertiary : AppColors.textPrimary);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.base,
            AppSpacing.md,
            AppSpacing.base,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: disabled ? iconBg.withValues(alpha: 0.4) : iconBg,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                isRtl
                    ? LucideIcons.chevronLeft
                    : LucideIcons.chevronRight,
                size: 16,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Separator extends StatelessWidget {
  const _Separator();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.base),
      child: Container(height: 1, color: AppColors.divider),
    );
  }
}

class _DestructiveActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _DestructiveActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final disabled = onTap == null;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.base,
            AppSpacing.md,
            AppSpacing.base,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                AppColors.error.withValues(alpha: 0.08),
                AppColors.error.withValues(alpha: 0.02),
              ],
            ),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: AppColors.error.withValues(alpha: 0.24),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(alpha: 0.3),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: 20,
                  color: disabled
                      ? Colors.white.withValues(alpha: 0.6)
                      : Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: disabled
                            ? AppColors.error.withValues(alpha: 0.5)
                            : AppColors.error,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl
                    ? LucideIcons.chevronLeft
                    : LucideIcons.chevronRight,
                size: 16,
                color: AppColors.error,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ════════════════════════════════════════════════════════════════════════
// States
// ════════════════════════════════════════════════════════════════════════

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
