import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../providers/settings_provider.dart';

Future<void> showLogoutBottomSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (sheetContext) => const _LogoutSheet(),
  );
}

class _LogoutSheet extends ConsumerWidget {
  const _LogoutSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        36,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.lg),
            decoration: BoxDecoration(
              color: isDark ? AppColors.dDivider : AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.logOut,
              size: 28,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            l10n.logoutSheetTitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
            ),
            child: Text(
              l10n.logoutSheetBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _SheetButton(
                  label: l10n.commonCancel,
                  onTap: () => Navigator.of(context).pop(),
                  filled: false,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SheetButton(
                  label: l10n.logoutSheetConfirm,
                  onTap: () async {
                    Navigator.of(context).pop();
                    await ref
                        .read(settingsControllerProvider.notifier)
                        .logout();
                    if (context.mounted) {
                      context.go(AppRoutes.login);
                    }
                  },
                  filled: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool filled;

  const _SheetButton({
    required this.label,
    required this.onTap,
    required this.filled,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: filled ? AppColors.error : Colors.transparent,
          borderRadius: BorderRadius.circular(26),
          border: filled
              ? null
              : Border.all(
                  color: theme.brightness == Brightness.dark
                      ? AppColors.dDivider
                      : AppColors.divider,
                  width: 1.5,
                ),
          boxShadow: filled
              ? [
                  BoxShadow(
                    color: AppColors.error.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: filled
                ? Colors.white
                : (theme.brightness == Brightness.dark
                    ? AppColors.dTextPrimary
                    : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}
