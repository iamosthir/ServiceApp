import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../l10n/l10n.dart';

class ChatAttachmentSheet extends StatelessWidget {
  const ChatAttachmentSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final mediaBottom = MediaQuery.of(context).viewPadding.bottom;

    final actions = <_AttachmentAction>[
      _AttachmentAction(
        icon: LucideIcons.camera,
        label: l10n.chatAttachCamera,
        bg: AppColors.primaryLight,
        fg: AppColors.primary,
        value: 'camera',
      ),
      _AttachmentAction(
        icon: LucideIcons.image,
        label: l10n.chatAttachGallery,
        bg: const Color(0xFFE6F1FB),
        fg: AppColors.info,
        value: 'gallery',
      ),
      _AttachmentAction(
        icon: LucideIcons.mapPin,
        label: l10n.chatAttachLocation,
        bg: AppColors.accentLight,
        fg: AppColors.accent,
        value: 'location',
      ),
      _AttachmentAction(
        icon: LucideIcons.fileText,
        label: l10n.chatAttachDocument,
        bg: const Color(0xFFF3E8FF),
        fg: const Color(0xFF8B5CF6),
        value: 'document',
      ),
    ];

    final quickReplies = <String>[
      l10n.chatQuickReplyOnMyWay,
      l10n.chatQuickReplyLate,
      l10n.chatQuickReplyShareLocation,
      l10n.chatQuickReplyCost,
      l10n.chatQuickReplyThanks,
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsetsDirectional.only(bottom: mediaBottom + AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 10, bottom: 6),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              duration: const Duration(milliseconds: 350),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  4,
                  AppSpacing.lg,
                  AppSpacing.base,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    l10n.chatAttachTitle,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 80),
              duration: const Duration(milliseconds: 350),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < actions.length; i++)
                      Expanded(
                        child: AnimatedEntrance(
                          delay: Duration(milliseconds: 120 + i * 60),
                          duration: const Duration(milliseconds: 380),
                          beginOffset: const Offset(0, 0.2),
                          child: _AttachmentGridItem(
                            action: actions[i],
                            onTap: () => _handleAction(context, actions[i]),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 320),
              duration: const Duration(milliseconds: 350),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.lg,
                ),
                child: Container(
                  height: 1,
                  margin: const EdgeInsetsDirectional.only(
                    bottom: AppSpacing.base,
                  ),
                  color: const Color(0xFFF3F4F6),
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 380),
              duration: const Duration(milliseconds: 350),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Text(
                    l10n.chatAttachQuickReplies,
                    textAlign: TextAlign.start,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < quickReplies.length; i++)
                    AnimatedEntrance(
                      delay: Duration(milliseconds: 440 + i * 50),
                      duration: const Duration(milliseconds: 350),
                      beginOffset: const Offset(0, 0.2),
                      child: _QuickReplyPill(
                        label: quickReplies[i],
                        onTap: () => Navigator.of(context)
                            .pop('quick:${quickReplies[i]}'),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAction(BuildContext context, _AttachmentAction action) {
    if (action.value == 'document') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.chatAttachDocumentComingSoon),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(null);
      return;
    }
    Navigator.of(context).pop('action:${action.value}');
  }
}

class _AttachmentAction {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;
  final String value;

  const _AttachmentAction({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
    required this.value,
  });
}

class _AttachmentGridItem extends StatelessWidget {
  final _AttachmentAction action;
  final VoidCallback onTap;

  const _AttachmentGridItem({required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: action.label,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 4,
            vertical: 12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: action.bg,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(action.icon, size: 24, color: action.fg),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                action.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickReplyPill extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickReplyPill({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 34,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(17),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
