import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'models/conversation_model.dart';
import 'models/message_model.dart';

/// UI-only filter state for the conversation list screen. Held in a
/// `setState` field on the screen widget rather than a Riverpod provider
/// since it's purely local view state.
enum ConversationFilter { all, activeOrders, unread }

/// Stable palette assignment for an avatar fallback. Same id always
/// maps to the same color, so the avatar doesn't reshuffle between
/// rebuilds.
const List<Color> _kAvatarPalette = <Color>[
  AppColors.primary,
  AppColors.info,
  AppColors.accent,
  Color(0xFF8B5CF6),
  AppColors.error,
  AppColors.success,
];

Color avatarColorForId(int id) {
  if (id <= 0) return AppColors.primary;
  return _kAvatarPalette[id % _kAvatarPalette.length];
}

/// Up-to-two-letter initials derived from a display name. Empty input
/// falls back to "?". Used by the avatar fallback for both the list
/// tile and the chat-room app bar.
String initialsFor(String? name) {
  final trimmed = (name ?? '').trim();
  if (trimmed.isEmpty) return '?';
  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length == 1) {
    return parts.first.characters.take(1).toString().toUpperCase();
  }
  final first = parts.first.characters.take(1).toString();
  final last = parts.last.characters.take(1).toString();
  return (first + last).toUpperCase();
}

/// Whether the conversation's most recent message was sent by the
/// authenticated user. Used to render the "You: …" preview prefix.
bool isOutgoingPreview(ConversationModel conversation, int? currentUserId) {
  final last = conversation.lastMessage;
  if (last == null || currentUserId == null) return false;
  return last.senderId == currentUserId;
}

/// Whether the open chat-room message was sent by the authenticated
/// user. Drives bubble alignment + color.
bool isOutgoingMessage(MessageModel message, int? currentUserId) {
  if (currentUserId == null) return false;
  return message.senderId == currentUserId;
}
