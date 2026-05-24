import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../providers/showcase_provider.dart';

Future<void> showDeleteSkillBottomSheet(
  BuildContext context, {
  required int skillId,
  required String skillTitle,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    builder: (_) => _DeleteSkillSheet(
      skillId: skillId,
      skillTitle: skillTitle,
    ),
  );
}

class _DeleteSkillSheet extends ConsumerStatefulWidget {
  final int skillId;
  final String skillTitle;

  const _DeleteSkillSheet({
    required this.skillId,
    required this.skillTitle,
  });

  @override
  ConsumerState<_DeleteSkillSheet> createState() => _DeleteSkillSheetState();
}

class _DeleteSkillSheetState extends ConsumerState<_DeleteSkillSheet> {
  bool _deleting = false;
  String? _error;

  Future<void> _confirm() async {
    setState(() {
      _deleting = true;
      _error = null;
    });
    try {
      await ref.read(mySkillsProvider.notifier).delete(widget.skillId);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
              LucideIcons.trash2,
              size: 28,
              color: AppColors.error,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Text(
            l10n.deleteSkillTitle,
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
              l10n.deleteSkillBody(widget.skillTitle),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.error,
              ),
            ),
          ],
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: _SheetButton(
                  label: l10n.commonCancel,
                  onTap: _deleting ? null : () => Navigator.of(context).pop(),
                  filled: false,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _SheetButton(
                  label: l10n.commonDelete,
                  onTap: _deleting ? null : _confirm,
                  filled: true,
                  loading: _deleting,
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
  final VoidCallback? onTap;
  final bool filled;
  final bool loading;

  const _SheetButton({
    required this.label,
    required this.onTap,
    required this.filled,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final disabled = onTap == null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Opacity(
        opacity: disabled && !loading ? 0.5 : 1,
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
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : Text(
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
      ),
    );
  }
}
