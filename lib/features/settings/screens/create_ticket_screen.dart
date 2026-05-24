import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';
import '../../support/providers/support_provider.dart';
import '../widgets/sub_screen_header.dart';

enum _Priority { low, medium, high, urgent }

class CreateTicketScreen extends ConsumerStatefulWidget {
  const CreateTicketScreen({super.key});

  @override
  ConsumerState<CreateTicketScreen> createState() => _CreateTicketScreenState();
}

class _CreateTicketScreenState extends ConsumerState<CreateTicketScreen> {
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  _Priority _priority = _Priority.medium;
  String? _selectedOrder;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.createTicketTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                children: [
                  AnimatedEntrance(
                    delay: Duration.zero,
                    child: _LabeledField(
                      label: l10n.createTicketSubject,
                      child: _SimpleInput(
                        controller: _subjectCtrl,
                        hint: l10n.createTicketSubjectHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _LabeledField(
                      label: l10n.createTicketRelatedOrder,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _pickOrder(context),
                        child: Container(
                          height: 56,
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: theme.brightness == Brightness.dark
                                ? AppColors.dSurface
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.divider,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedOrder ??
                                      l10n.createTicketRelatedOrderHint,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 14,
                                    color: _selectedOrder == null
                                        ? AppColors.textTertiary
                                        : theme.brightness == Brightness.dark
                                            ? AppColors.dTextPrimary
                                            : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              Icon(
                                isRtl
                                    ? LucideIcons.chevronLeft
                                    : LucideIcons.chevronRight,
                                size: 24,
                                color: AppColors.textTertiary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _LabeledField(
                      label: l10n.createTicketPriority,
                      child: Row(
                        children: [
                          _PriorityChip(
                            label: l10n.ticketPriorityLow,
                            color: AppColors.success,
                            active: _priority == _Priority.low,
                            onTap: () =>
                                setState(() => _priority = _Priority.low),
                          ),
                          const SizedBox(width: 8),
                          _PriorityChip(
                            label: l10n.ticketPriorityMedium,
                            color: AppColors.warning,
                            active: _priority == _Priority.medium,
                            onTap: () =>
                                setState(() => _priority = _Priority.medium),
                          ),
                          const SizedBox(width: 8),
                          _PriorityChip(
                            label: l10n.ticketPriorityHigh,
                            color: AppColors.error,
                            active: _priority == _Priority.high,
                            onTap: () =>
                                setState(() => _priority = _Priority.high),
                          ),
                          const SizedBox(width: 8),
                          _PriorityChip(
                            label: l10n.ticketPriorityUrgent,
                            color: const Color(0xFFDC2626),
                            active: _priority == _Priority.urgent,
                            onTap: () =>
                                setState(() => _priority = _Priority.urgent),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: _LabeledField(
                      label: l10n.createTicketDescription,
                      child: Container(
                        padding: const EdgeInsetsDirectional.all(16),
                        decoration: BoxDecoration(
                          color: theme.brightness == Brightness.dark
                              ? AppColors.dSurface
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.divider,
                            width: 1.5,
                          ),
                        ),
                        child: TextField(
                          controller: _descCtrl,
                          maxLines: 5,
                          minLines: 5,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 14,
                            height: 1.6,
                          ),
                          cursorColor: AppColors.primary,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            focusedErrorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                            hintText: l10n.createTicketDescriptionHint,
                            hintStyle: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textTertiary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _AttachmentZone(label: l10n.createTicketAttach),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: AppButton.primary(
                      label: l10n.createTicketSubmit,
                      loading: _isSubmitting,
                      onPressed: _isSubmitting ? null : _submitTicket,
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

  Future<void> _pickOrder(BuildContext context) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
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
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsetsDirectional.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              for (final id in const ['ORD-2847', 'ORD-2831', 'ORD-2802'])
                ListTile(
                  leading: const Icon(
                    LucideIcons.clipboardList,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  title: Text(id),
                  onTap: () => Navigator.of(sheetContext).pop(id),
                ),
            ],
          ),
        );
      },
    );
    if (picked != null) setState(() => _selectedOrder = picked);
  }

  String get _priorityApiValue {
    switch (_priority) {
      case _Priority.low:
        return 'low';
      case _Priority.medium:
        return 'medium';
      case _Priority.high:
        return 'high';
      case _Priority.urgent:
        return 'urgent';
    }
  }

  Future<void> _submitTicket() async {
    final subject = _subjectCtrl.text.trim();
    final description = _descCtrl.text.trim();
    if (subject.isEmpty || description.isEmpty) return;

    setState(() => _isSubmitting = true);

    final ticket = await createTicket(
      ref,
      subject: subject,
      description: description,
      priority: _priorityApiValue,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (ticket != null) {
      context.pop();
    }
  }
}

class _LabeledField extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledField({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _SimpleInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _SimpleInput({required this.controller, required this.hint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      alignment: AlignmentDirectional.centerStart,
      child: TextField(
        controller: controller,
        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          hintText: hint,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.textTertiary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool active;
  final VoidCallback onTap;

  const _PriorityChip({
    required this.label,
    required this.color,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.1) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? color.withValues(alpha: 0.3)
                  : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? color : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachmentZone extends StatelessWidget {
  final String label;

  const _AttachmentZone({required this.label});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: SizedBox(
        height: 80,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: AppColors.divider,
            radius: 16,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.paperclip,
                size: 20,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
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

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;

  _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(
          metric.extractPath(distance, next),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) => false;
}
