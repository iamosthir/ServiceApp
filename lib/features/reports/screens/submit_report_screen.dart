import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';
import '../../chat/data/chat_data.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/report_repository.dart';
import '../data/report_target.dart';

/// Dedicated "Report user" flow reachable from the chat info screen. The
/// screen walks the user through a reason card selection and an optional
/// free-text field, then calls `POST /reports` once they tap Submit.
class SubmitReportScreen extends ConsumerStatefulWidget {
  final ReportTarget target;

  const SubmitReportScreen({super.key, required this.target});

  @override
  ConsumerState<SubmitReportScreen> createState() =>
      _SubmitReportScreenState();
}

class _SubmitReportScreenState extends ConsumerState<SubmitReportScreen> {
  ReportReason? _reason;
  bool _submitting = false;
  final TextEditingController _detailsController = TextEditingController();

  @override
  void dispose() {
    _detailsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final reason = _reason;
    if (reason == null) {
      _snack(l10n.reportReasonRequired);
      return;
    }
    final details = _detailsController.text.trim();
    if (reason == ReportReason.other && details.isEmpty) {
      _snack(l10n.reportOtherDescriptionRequired);
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(reportRepositoryProvider);
    final result = await repo.submitReport(
      reportableType: widget.target.type,
      reportableId: widget.target.id,
      reason: reason,
      description: details.isEmpty ? null : details,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    result.when(
      success: (_) {
        _snack(l10n.reportSubmitSuccess);
        if (context.canPop()) context.pop();
      },
      failure: (_) => _snack(l10n.reportSubmitFailed),
    );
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
    final l10n = context.l10n;
    final reasons = _ReasonOption.all(l10n);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            SubScreenHeader(title: l10n.reportScreenTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.only(
                  bottom: AppSpacing.xxxl,
                ),
                children: [
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 0),
                    child: _TargetHeader(target: widget.target),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.screenPadding,
                      ),
                      child: Text(
                        l10n.reportSelectReason,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textTertiary,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < reasons.length; i++)
                    AnimatedEntrance(
                      delay: Duration(milliseconds: 120 + (i * 60)),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.screenPadding,
                          0,
                          AppSpacing.screenPadding,
                          AppSpacing.sm,
                        ),
                        child: _ReasonCard(
                          option: reasons[i],
                          selected: _reason == reasons[i].reason,
                          onTap: _submitting
                              ? null
                              : () =>
                                  setState(() => _reason = reasons[i].reason),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 420),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.screenPadding,
                      ),
                      child: _DetailsField(
                        controller: _detailsController,
                        required: _reason == ReportReason.other,
                        enabled: !_submitting,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 480),
              beginOffset: const Offset(0, 0.25),
              child: _SubmitBar(
                onSubmit: _submit,
                loading: _submitting,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TargetHeader extends StatelessWidget {
  final ReportTarget target;

  const _TargetHeader({required this.target});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = target.name.isEmpty ? l10n.reportUserBadge : target.name;

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.base,
          AppSpacing.base,
          AppSpacing.base,
          AppSpacing.base,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              Color(0xFFFEF3F2),
              Color(0xFFFFF7ED),
            ],
          ),
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(
            color: AppColors.error.withValues(alpha: 0.18),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: avatarColorForId(target.id),
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Text(
                initialsFor(target.name),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _TypeBadge(label: l10n.reportUserBadge),
                  const SizedBox(height: 6),
                  Text(
                    l10n.reportIntro(name),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      height: 1.35,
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
}

class _TypeBadge extends StatelessWidget {
  final String label;

  const _TypeBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            LucideIcons.flag,
            size: 10,
            color: AppColors.error,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.error,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonOption {
  final ReportReason reason;
  final String label;
  final String description;
  final IconData icon;
  final Color accent;

  const _ReasonOption({
    required this.reason,
    required this.label,
    required this.description,
    required this.icon,
    required this.accent,
  });

  static List<_ReasonOption> all(AppLocalizations l10n) => [
        _ReasonOption(
          reason: ReportReason.spam,
          label: l10n.reportReasonSpam,
          description: l10n.reportReasonSpamDesc,
          icon: LucideIcons.mailWarning,
          accent: AppColors.info,
        ),
        _ReasonOption(
          reason: ReportReason.inappropriate,
          label: l10n.reportReasonInappropriate,
          description: l10n.reportReasonInappropriateDesc,
          icon: LucideIcons.eyeOff,
          accent: AppColors.warning,
        ),
        _ReasonOption(
          reason: ReportReason.fraud,
          label: l10n.reportReasonFraud,
          description: l10n.reportReasonFraudDesc,
          icon: LucideIcons.shieldAlert,
          accent: AppColors.error,
        ),
        _ReasonOption(
          reason: ReportReason.harassment,
          label: l10n.reportReasonHarassment,
          description: l10n.reportReasonHarassmentDesc,
          icon: LucideIcons.userX,
          accent: const Color(0xFF8B5CF6),
        ),
        _ReasonOption(
          reason: ReportReason.other,
          label: l10n.reportReasonOther,
          description: l10n.reportReasonOtherDesc,
          icon: LucideIcons.messageSquare,
          accent: AppColors.textSecondary,
        ),
      ];
}

class _ReasonCard extends StatelessWidget {
  final _ReasonOption option;
  final bool selected;
  final VoidCallback? onTap;

  const _ReasonCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final borderColor = selected
        ? AppColors.primary
        : AppColors.divider;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.base,
            AppSpacing.md,
            AppSpacing.base,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primaryLight
                : AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(
              color: borderColor,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: option.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  option.icon,
                  size: 20,
                  color: disabled
                      ? option.accent.withValues(alpha: 0.4)
                      : option.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      option.label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.description,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              _Radio(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  final bool selected;

  const _Radio({required this.selected});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.divider,
          width: 1.8,
        ),
      ),
      alignment: Alignment.center,
      child: selected
          ? const Icon(LucideIcons.check, size: 14, color: Colors.white)
          : const SizedBox.shrink(),
    );
  }
}

class _DetailsField extends StatelessWidget {
  final TextEditingController controller;
  final bool required;
  final bool enabled;

  const _DetailsField({
    required this.controller,
    required this.required,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              l10n.reportDetailsLabel,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textTertiary,
                letterSpacing: 0.4,
              ),
            ),
            if (required) ...[
              const SizedBox(width: 6),
              Text(
                '*',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.divider, width: 1),
          ),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 12),
          child: TextField(
            controller: controller,
            enabled: enabled,
            maxLines: 5,
            minLines: 4,
            textInputAction: TextInputAction.newline,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              hintText: l10n.reportDetailsHint,
              hintStyle: const TextStyle(
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
            ),
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }
}

class _SubmitBar extends StatelessWidget {
  final VoidCallback onSubmit;
  final bool loading;

  const _SubmitBar({required this.onSubmit, required this.loading});

  @override
  Widget build(BuildContext context) {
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
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.md + mediaBottom,
      ),
      child: AppButton.primary(
        label: l10n.reportSubmitButton,
        onPressed: loading ? null : onSubmit,
        loading: loading,
        leadingIcon: LucideIcons.send,
      ),
    );
  }
}
