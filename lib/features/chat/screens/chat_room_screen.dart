import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/config/api_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../data/chat_data.dart';
import '../data/models/conversation_model.dart';
import '../data/models/message_model.dart';
import '../providers/messages_provider.dart';
import 'widgets/chat_attachment_sheet.dart';

class ChatRoomScreen extends ConsumerStatefulWidget {
  final String conversationId;

  const ChatRoomScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatRoomScreen> createState() => _ChatRoomScreenState();
}

class _ChatRoomScreenState extends ConsumerState<ChatRoomScreen>
    with WidgetsBindingObserver {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _inputFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _hasText = false;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _textController.addListener(_onTextChanged);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _textController.removeListener(_onTextChanged);
    _scrollController.removeListener(_onScroll);
    _textController.dispose();
    _inputFocusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-mark as read when the user returns to the app while sitting
      // on this conversation.
      ref
          .read(messagesProvider(widget.conversationId).notifier)
          .markAsRead();
    }
  }

  void _onTextChanged() {
    final hasText = _textController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    // Loading older messages when the user scrolls near the top of the
    // chronologically-sorted list.
    if (position.pixels <= position.minScrollExtent + 80) {
      ref
          .read(messagesProvider(widget.conversationId).notifier)
          .loadOlder();
    }
  }

  void _scrollToBottom({bool animated = true}) {
    if (!_scrollController.hasClients) return;
    final target = _scrollController.position.maxScrollExtent;
    if (animated) {
      _scrollController.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(target);
    }
  }

  Future<void> _openAttachmentSheet() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => const ChatAttachmentSheet(),
    );
    if (!mounted || choice == null) return;
    if (choice.startsWith('quick:')) {
      final text = choice.substring('quick:'.length);
      _textController.text = text;
      _textController.selection =
          TextSelection.collapsed(offset: text.length);
      _inputFocusNode.requestFocus();
      return;
    }
    if (choice == 'action:camera') {
      await _pickAndSendImage(ImageSource.camera);
    } else if (choice == 'action:gallery') {
      await _pickAndSendImage(ImageSource.gallery);
    } else if (choice == 'action:location') {
      await _shareCurrentLocation();
    }
  }

  Future<void> _pickAndSendImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (picked == null) return;
      await ref
          .read(messagesProvider(widget.conversationId).notifier)
          .sendImage(picked.path);
    } catch (e) {
      _showSnack(e.toString());
    }
  }

  Future<void> _shareCurrentLocation() async {
    final errorMsg = context.l10n.commonError;
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showSnack(errorMsg);
        return;
      }
      final position = await Geolocator.getCurrentPosition();
      await ref
          .read(messagesProvider(widget.conversationId).notifier)
          .sendLocation(
            latitude: position.latitude,
            longitude: position.longitude,
          );
    } catch (e) {
      _showSnack(e.toString());
    }
  }

  void _sendMessage() {
    if (!_hasText) return;
    final text = _textController.text;
    _textController.clear();
    ref
        .read(messagesProvider(widget.conversationId).notifier)
        .sendText(text);
  }

  void _openChatInfo() {
    context.push(AppRoutes.chatInfoFor(widget.conversationId));
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _maybeAutoScroll(MessagesState state) {
    final count = state.messages.length;
    if (count > _lastMessageCount) {
      _lastMessageCount = count;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom(animated: true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // `ref.listen` (not `whenData` inside build) so the auto-scroll
    // side effect only fires on real provider state changes — every
    // keystroke in the input field triggers a `setState` rebuild.
    ref.listen<AsyncValue<MessagesState>>(
      messagesProvider(widget.conversationId),
      (_, next) => next.whenData(_maybeAutoScroll),
    );

    final asyncState = ref.watch(messagesProvider(widget.conversationId));
    final myId = ref.watch(
      authStateProvider.select((s) => s.currentUser?.idAsInt),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: asyncState.when(
          loading: () => const _RoomLoading(),
          error: (e, _) => _RoomError(
            message: e.toString(),
            onRetry: () => ref.invalidate(
              messagesProvider(widget.conversationId),
            ),
          ),
          data: (state) {
            final conversation = state.conversation;
            if (conversation == null) {
              return const _RoomLoading();
            }
            final hasOrder = conversation.hasActiveOrder;
            final peer = conversation.otherParticipant;

            return Column(
              children: [
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 0),
                  child: _ChatAppBar(
                    conversation: conversation,
                    onInfo: _openChatInfo,
                  ),
                ),
                if (hasOrder) ...[
                  const SizedBox(height: AppSpacing.xs),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _OrderBanner(
                      orderId: '${conversation.serviceRequestId}',
                      statusKey: 'onTheWay',
                      orderUuid: conversation.serviceRequestUuid,
                    ),
                  ),
                ],
                if (state.uploadProgress != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _UploadProgressBar(progress: state.uploadProgress!),
                ],
                const SizedBox(height: AppSpacing.xs),
                Expanded(
                  child: AnimatedEntrance(
                    delay: Duration(milliseconds: hasOrder ? 160 : 80),
                    child: _MessageList(
                      messages: state.messages,
                      currentUserId: myId,
                      peerInitials: initialsFor(peer.fullName),
                      isLoadingOlder: state.isLoadingOlder,
                      scrollController: _scrollController,
                      baseDelayMs: hasOrder ? 160 : 80,
                    ),
                  ),
                ),
                AnimatedEntrance(
                  delay: Duration(milliseconds: hasOrder ? 240 : 160),
                  beginOffset: const Offset(0, 0.2),
                  child: conversation.isBlocked
                      ? const _BlockedInputBanner()
                      : _ChatInputBar(
                          controller: _textController,
                          focusNode: _inputFocusNode,
                          hasText: _hasText,
                          isSending: state.isSending,
                          onAttach: _openAttachmentSheet,
                          onSend: _sendMessage,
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

class _ChatAppBar extends StatelessWidget {
  final ConversationModel conversation;
  final VoidCallback onInfo;

  const _ChatAppBar({
    required this.conversation,
    required this.onInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final peer = conversation.otherParticipant;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          _PillButton(
            size: 40,
            radius: 12,
            icon: isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
            iconColor: AppColors.textPrimary,
            onTap: () => context.pop(),
          ),
          const SizedBox(width: AppSpacing.sm),
          _RoomAvatar(
            initials: initialsFor(peer.fullName),
            color: avatarColorForId(peer.id),
            online: peer.isOnline,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  peer.fullName.isEmpty ? l10n.chatListTitle : peer.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                if (peer.isOnline)
                  Text(
                    l10n.chatRoomOnline,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          _PillButton(
            size: 38,
            radius: 12,
            icon: LucideIcons.info,
            iconColor: AppColors.textSecondary,
            semanticLabel: l10n.chatRoomInfo,
            onTap: onInfo,
          ),
        ],
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final double size;
  final double radius;
  final IconData icon;
  final Color iconColor;
  final String? semanticLabel;
  final VoidCallback? onTap;

  const _PillButton({
    required this.size,
    required this.radius,
    required this.icon,
    required this.iconColor,
    this.semanticLabel,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          alignment: Alignment.center,
          child: Icon(
            icon,
            size: size * 0.44,
            color: disabled
                ? iconColor.withValues(alpha: 0.4)
                : iconColor,
          ),
        ),
      ),
    );
  }
}

class _RoomAvatar extends StatelessWidget {
  final String initials;
  final Color color;
  final bool online;

  const _RoomAvatar({
    required this.initials,
    required this.color,
    required this.online,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              initials,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (online)
            PositionedDirectional(
              bottom: -1,
              end: -1,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.success,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.background,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OrderBanner extends StatelessWidget {
  final String orderId;
  final String statusKey;
  final String? orderUuid;

  const _OrderBanner({
    required this.orderId,
    required this.statusKey,
    this.orderUuid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final status = statusKey == 'onTheWay'
        ? l10n.chatRoomOrderStatusOnTheWay
        : statusKey;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.base,
      ),
      child: GestureDetector(
        onTap: orderUuid == null || orderUuid!.isEmpty
            ? null
            : () => context.push(AppRoutes.orderDetailFor(orderUuid!)),
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.clipboardList,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chatRoomOrderTitle(orderId, status),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.chatRoomOrderSubtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 14,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UploadProgressBar extends StatelessWidget {
  final double progress;
  const _UploadProgressBar({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.base,
        vertical: 4,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          minHeight: 3,
          backgroundColor: AppColors.divider,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final List<MessageModel> messages;
  final int? currentUserId;
  final String peerInitials;
  final bool isLoadingOlder;
  final ScrollController scrollController;
  final int baseDelayMs;

  const _MessageList({
    required this.messages,
    required this.currentUserId,
    required this.peerInitials,
    required this.isLoadingOlder,
    required this.scrollController,
    required this.baseDelayMs,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
          child: Text(
            l10n.chatEmptyBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textTertiary,
            ),
          ),
        ),
      );
    }

    final hasHeader = isLoadingOlder ? 1 : 0;
    final itemCount = messages.length + 1 + hasHeader; // +1 for date divider

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.base,
        vertical: AppSpacing.sm,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (isLoadingOlder && index == 0) {
          return const Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.sm),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primary,
                ),
              ),
            ),
          );
        }
        final localIndex = index - hasHeader;
        if (localIndex == 0) {
          return const _DateDivider(labelKey: 'today');
        }
        final message = messages[localIndex - 1];
        final delay = Duration(
          milliseconds: baseDelayMs + (localIndex.clamp(0, 10) * 50),
        );
        return AnimatedEntrance(
          delay: delay,
          duration: const Duration(milliseconds: 400),
          child: _MessageRow(
            message: message,
            sent: isOutgoingMessage(message, currentUserId),
          ),
        );
      },
    );
  }
}

class _DateDivider extends StatelessWidget {
  final String labelKey;
  const _DateDivider({required this.labelKey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final label = labelKey == 'today'
        ? l10n.chatRoomDateToday
        : l10n.chatRoomDateYesterday;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          const Expanded(
            child: Divider(height: 1, thickness: 1, color: AppColors.divider),
          ),
          Padding(
            padding:
                const EdgeInsetsDirectional.symmetric(horizontal: 10),
            child: Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          const Expanded(
            child: Divider(height: 1, thickness: 1, color: AppColors.divider),
          ),
        ],
      ),
    );
  }
}

class _MessageRow extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _MessageRow({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 4),
      child: Row(
        mainAxisAlignment:
            sent ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.72,
              ),
              child: _MessageBubble(message: message, sent: sent),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _MessageBubble({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    switch (message.type) {
      case MessageType.text:
      case MessageType.system:
        return _TextBubble(message: message, sent: sent);
      case MessageType.image:
        return _ImageBubble(message: message, sent: sent);
      case MessageType.location:
        return _LocationBubble(message: message, sent: sent);
    }
  }
}

class _TextBubble extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _TextBubble({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = sent ? AppColors.primaryDark : AppColors.surface;
    final textColor = sent ? Colors.white : AppColors.textPrimary;

    final radius = sent
        ? const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          )
        : const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
            bottomEnd: Radius.circular(18),
          );

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius.resolve(Directionality.of(context)),
        border: sent
            ? null
            : Border.all(color: AppColors.divider, width: 1),
      ),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            message.body ?? '',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 14,
              height: 1.5,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          _BubbleFooter(message: message, sent: sent),
        ],
      ),
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _ImageBubble({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    final bgColor = sent ? AppColors.primaryDark : AppColors.surface;
    final placeholderColor = sent
        ? Colors.white.withValues(alpha: 0.15)
        : AppColors.divider;
    final placeholderIconColor = sent
        ? Colors.white.withValues(alpha: 0.4)
        : AppColors.textTertiary;

    final radius = sent
        ? const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          )
        : const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
            bottomEnd: Radius.circular(18),
          );

    return Container(
      width: 208,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius.resolve(Directionality.of(context)),
        border: sent
            ? null
            : Border.all(color: AppColors.divider, width: 1),
      ),
      padding: const EdgeInsetsDirectional.all(4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 140,
              width: double.infinity,
              child: _ImagePreview(
                imagePath: message.imagePath,
                isOptimistic: message.isOptimistic,
                placeholderColor: placeholderColor,
                placeholderIconColor: placeholderIconColor,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 10, 4),
            child: _BubbleFooter(message: message, sent: sent),
          ),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final String? imagePath;
  final bool isOptimistic;
  final Color placeholderColor;
  final Color placeholderIconColor;

  const _ImagePreview({
    required this.imagePath,
    required this.isOptimistic,
    required this.placeholderColor,
    required this.placeholderIconColor,
  });

  @override
  Widget build(BuildContext context) {
    if (imagePath == null || imagePath!.isEmpty) {
      return Container(
        color: placeholderColor,
        alignment: Alignment.center,
        child: Icon(
          LucideIcons.image,
          size: 32,
          color: placeholderIconColor,
        ),
      );
    }
    if (isOptimistic) {
      return Image.file(
        File(imagePath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          color: placeholderColor,
          alignment: Alignment.center,
          child:
              Icon(LucideIcons.image, size: 32, color: placeholderIconColor),
        ),
      );
    }
    return AppNetworkImage(
      imageUrl: ApiConfig.imageUrl(imagePath),
      fit: BoxFit.cover,
    );
  }
}

class _LocationBubble extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _LocationBubble({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final bgColor = sent ? AppColors.primaryDark : AppColors.surface;
    final labelColor = sent ? Colors.white : AppColors.textPrimary;
    final addrColor =
        sent ? Colors.white.withValues(alpha: 0.65) : AppColors.textSecondary;

    final radius = sent
        ? const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(4),
          )
        : const BorderRadiusDirectional.only(
            topStart: Radius.circular(18),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(4),
            bottomEnd: Radius.circular(18),
          );

    final coords = (message.latitude != null && message.longitude != null)
        ? '${message.latitude!.toStringAsFixed(4)}, ${message.longitude!.toStringAsFixed(4)}'
        : (message.body ?? '');

    return ClipRRect(
      borderRadius: radius.resolve(Directionality.of(context)),
      child: GestureDetector(
        onTap: () => _openInMaps(context, message),
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 220,
          decoration: BoxDecoration(
            color: bgColor,
            border: sent
                ? null
                : Border.all(color: AppColors.divider, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: double.infinity,
                height: 110,
                child: _LocationMapPreview(
                  latitude: message.latitude,
                  longitude: message.longitude,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          LucideIcons.mapPin,
                          size: 12,
                          color: sent
                              ? Colors.white.withValues(alpha: 0.7)
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.chatRoomSharedLocation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: labelColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coords,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 11,
                        color: addrColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _BubbleFooter(message: message, sent: sent),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openInMaps(BuildContext context, MessageModel m) async {
    if (m.latitude == null || m.longitude == null) return;
    final lat = m.latitude!;
    final lng = m.longitude!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final errorMsg = context.l10n.commonError;

    final candidates = <Uri>[
      // Native Android Maps / iOS Maps app
      Uri.parse('geo:$lat,$lng?q=$lat,$lng(Shared%20Location)'),
      // Universal Google Maps web fallback
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng'),
    ];

    for (final uri in candidates) {
      try {
        final ok = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
        if (ok) return;
      } catch (_) {
        // try next
      }
    }
    messenger?.showSnackBar(
      SnackBar(
        content: Text(errorMsg),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class _LocationMapPreview extends StatelessWidget {
  final double? latitude;
  final double? longitude;

  const _LocationMapPreview({
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    if (latitude == null || longitude == null) {
      return Container(
        color: AppColors.primaryLight,
        alignment: Alignment.center,
        child: const Icon(
          LucideIcons.mapPin,
          size: 28,
          color: AppColors.primary,
        ),
      );
    }

    final position = LatLng(latitude!, longitude!);
    final markerId = MarkerId('loc_${latitude!}_${longitude!}');

    return IgnorePointer(
      ignoring: true,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: position, zoom: 15),
        markers: {Marker(markerId: markerId, position: position)},
        liteModeEnabled: Theme.of(context).platform == TargetPlatform.android,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        myLocationButtonEnabled: false,
        compassEnabled: false,
        rotateGesturesEnabled: false,
        scrollGesturesEnabled: false,
        tiltGesturesEnabled: false,
        zoomGesturesEnabled: false,
      ),
    );
  }
}

class _BubbleFooter extends StatelessWidget {
  final MessageModel message;
  final bool sent;

  const _BubbleFooter({required this.message, required this.sent});

  @override
  Widget build(BuildContext context) {
    final footerColor = sent
        ? Colors.white.withValues(alpha: 0.6)
        : AppColors.textTertiary;

    final time = _formatTime(message.createdAt.toLocal());

    final showSpinner =
        message.deliveryStatus == MessageDeliveryStatus.sending;
    final showFailed =
        message.deliveryStatus == MessageDeliveryStatus.failed;

    IconData? statusIcon;
    if (sent && !showSpinner && !showFailed) {
      statusIcon = (message.isRead ||
              message.deliveryStatus == MessageDeliveryStatus.read)
          ? LucideIcons.checkCheck
          : LucideIcons.check;
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (sent) ...[
          if (showSpinner)
            SizedBox(
              width: 10,
              height: 10,
              child: CircularProgressIndicator(
                strokeWidth: 1.4,
                color: footerColor,
              ),
            )
          else if (showFailed)
            Icon(
              LucideIcons.alertCircle,
              size: 12,
              color: AppColors.error,
            )
          else if (statusIcon != null)
            Icon(statusIcon, size: 12, color: footerColor),
          const SizedBox(width: 3),
        ],
        Text(
          time,
          style: TextStyle(
            fontSize: 10,
            color: footerColor,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime t) {
    final hour12 = t.hour == 0
        ? 12
        : t.hour > 12
            ? t.hour - 12
            : t.hour;
    final minute = t.minute.toString().padLeft(2, '0');
    final suffix = t.hour < 12 ? 'AM' : 'PM';
    return '$hour12:$minute $suffix';
  }
}

class _ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final bool isSending;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  const _ChatInputBar({
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.isSending,
    required this.onAttach,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mediaBottom = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      color: AppColors.background,
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm + mediaBottom,
      ),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: 52,
          maxHeight: 132,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.divider, width: 1),
        ),
        padding: const EdgeInsetsDirectional.fromSTEB(6, 6, 6, 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            GestureDetector(
              onTap: onAttach,
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.camera,
                  size: 20,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  maxLines: null,
                  minLines: 1,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.35,
                  ),
                  strutStyle: const StrutStyle(
                    fontSize: 14,
                    height: 1.35,
                    forceStrutHeight: true,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    hintText: l10n.chatRoomInputHint,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 14,
                      color: AppColors.textTertiary,
                    ),
                    contentPadding:
                        const EdgeInsetsDirectional.symmetric(vertical: 12),
                  ),
                ),
              ),
            ),
            GestureDetector(
              onTap: hasText && !isSending ? onSend : null,
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: hasText
                      ? AppColors.primary
                      : AppColors.primary.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.send,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BlockedInputBanner extends StatelessWidget {
  const _BlockedInputBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mediaBottom = MediaQuery.of(context).viewPadding.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md + mediaBottom,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.ban,
              size: 16,
              color: AppColors.error,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              l10n.chatRoomBlockedBanner,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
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

class _RoomLoading extends StatelessWidget {
  const _RoomLoading();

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

class _RoomError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _RoomError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.huge,
      ),
      child: Center(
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
      ),
    );
  }
}

