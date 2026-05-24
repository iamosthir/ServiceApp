import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';
import '../../service_requests/data/models/service_request_model.dart';
import '../../service_requests/providers/service_request_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/review_repository.dart';

class ReviewScreen extends ConsumerStatefulWidget {
  final String orderId;

  const ReviewScreen({super.key, required this.orderId});

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends ConsumerState<ReviewScreen> {
  int _rating = 5;
  final Set<String> _selectedTags = {};
  final _commentCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _commentCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    final repo = ref.read(reviewRepositoryProvider);
    final result = await repo.createReview(
      serviceRequestUuid: widget.orderId,
      rating: _rating,
      comment: _commentCtrl.text.trim().isNotEmpty
          ? _commentCtrl.text.trim()
          : null,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    result.when(
      success: (_) {
        // Refresh the order so the "Rate service" CTA disappears and the
        // new review is embedded in subsequent fetches.
        invalidateOrderCaches(ref, affectedUuid: widget.orderId);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.reviewSubmitSuccess)),
        );
        if (context.canPop()) context.pop(true);
      },
      failure: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      },
    );
  }

  void _toggleTag(String key) {
    setState(() {
      if (_selectedTags.contains(key)) {
        _selectedTags.remove(key);
      } else {
        _selectedTags.add(key);
      }
    });
  }

  String _ratingLabel(AppLocalizations l10n) {
    switch (_rating) {
      case 1:
        return l10n.reviewLabelPoor;
      case 2:
        return l10n.reviewLabelFair;
      case 3:
        return l10n.reviewLabelGood;
      case 4:
        return l10n.reviewLabelGreat;
      case 5:
        return l10n.reviewLabelExcellent;
      default:
        return l10n.reviewLabelGood;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final orderAsync = ref.watch(orderDetailProvider(widget.orderId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: orderAsync.when(
          loading: () => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubScreenHeader(title: l10n.reviewTitle),
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
            ],
          ),
          error: (e, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SubScreenHeader(title: l10n.reviewTitle),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
                    child: Text(
                      l10n.ordersErrorTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ),
            ],
          ),
          data: (order) => _buildContent(context, l10n, order),
        ),
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    AppLocalizations l10n,
    ServiceRequestModel order,
  ) {
    final langCode = Localizations.localeOf(context).languageCode;
    final shortId = order.uuid.length >= 8
        ? order.uuid.substring(0, 8).toUpperCase()
        : order.uuid;
    final priceLabel = l10n.orderPriceIqd(_formatAmount(order.effectivePrice));
    final proName = order.professional?.fullName ?? '';
    final categoryName = order.category?.name(langCode) ?? '';
    final tags = <(String, String)>[
      ('on_time', l10n.reviewTagOnTime),
      ('professional', l10n.reviewTagProfessional),
      ('fair_price', l10n.reviewTagFairPrice),
      ('good_quality', l10n.reviewTagGoodQuality),
      ('friendly', l10n.reviewTagFriendly),
      ('clean_work', l10n.reviewTagCleanWork),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SubScreenHeader(title: l10n.reviewTitle),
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
                child: _CompletedHero(
                  title: l10n.reviewCompleted,
                  subtitle: order.title,
                  meta: '$shortId · $priceLabel',
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: _ProBlock(
                  name: proName,
                  category: categoryName,
                ),
              ),
              const SizedBox(height: 28),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: _StarRatingInput(
                  rating: _rating,
                  onChanged: (v) => setState(() => _rating = v),
                  label: _ratingLabel(l10n),
                  prompt: l10n.reviewHowWas,
                ),
              ),
              const SizedBox(height: 28),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 240),
                child: _TagsBlock(
                  prompt: l10n.reviewWhatWentWell,
                  tags: tags,
                  selected: _selectedTags,
                  onToggle: _toggleTag,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 320),
                child: _CommentField(
                  controller: _commentCtrl,
                  label: l10n.reviewCommentLabel,
                  hint: l10n.reviewCommentHint,
                ),
              ),
              const SizedBox(height: AppSpacing.base),
            ],
          ),
        ),
        AnimatedEntrance(
          delay: const Duration(milliseconds: 400),
          child: _FixedCta(
            label: l10n.reviewSubmit,
            onTap: _submitReview,
            isLoading: _submitting,
          ),
        ),
      ],
    );
  }

  String _formatAmount(num? amount) {
    if (amount == null) return '0';
    final str = amount.toInt().toString();
    final buf = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buf.write(',');
      buf.write(str[i]);
    }
    return buf.toString();
  }
}

// ─── HERO ────────────────────────────────────────────────────────────────

class _CompletedHero extends StatelessWidget {
  final String title;
  final String subtitle;
  final String meta;

  const _CompletedHero({
    required this.title,
    required this.subtitle,
    required this.meta,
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
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.checkCircle,
              size: 28,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            meta,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── PRO BLOCK ───────────────────────────────────────────────────────────

class _ProBlock extends StatelessWidget {
  final String name;
  final String category;

  const _ProBlock({required this.name, required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
            ),
            border: Border.all(
              color: isDark ? AppColors.dBackground : AppColors.background,
              width: 3,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: const Icon(
            LucideIcons.user,
            size: 36,
            color: Color(0xFF0284C7),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          name,
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          category,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

// ─── STAR RATING INPUT ───────────────────────────────────────────────────

class _StarRatingInput extends StatelessWidget {
  final int rating;
  final ValueChanged<int> onChanged;
  final String label;
  final String prompt;

  const _StarRatingInput({
    required this.rating,
    required this.onChanged,
    required this.label,
    required this.prompt,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          prompt,
          style: theme.textTheme.titleMedium?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.base),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List<Widget>.generate(5, (i) {
            final value = i + 1;
            final filled = value <= rating;
            return Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 6),
              child: _StarButton(
                filled: filled,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onChanged(value);
                },
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        if (label.isNotEmpty)
          Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: AppColors.star.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB48A0A),
              ),
            ),
          ),
      ],
    );
  }
}

class _StarButton extends StatefulWidget {
  final bool filled;
  final VoidCallback onTap;

  const _StarButton({required this.filled, required this.onTap});

  @override
  State<_StarButton> createState() => _StarButtonState();
}

class _StarButtonState extends State<_StarButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));
  }

  @override
  void didUpdateWidget(covariant _StarButton old) {
    super.didUpdateWidget(old);
    if (old.filled != widget.filled && widget.filled) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scale,
        child: Icon(
          LucideIcons.star,
          size: 40,
          color: widget.filled ? AppColors.star : AppColors.divider,
        ),
      ),
    );
  }
}

// ─── TAGS ────────────────────────────────────────────────────────────────

class _TagsBlock extends StatelessWidget {
  final String prompt;
  final List<(String, String)> tags;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  const _TagsBlock({
    required this.prompt,
    required this.tags,
    required this.selected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          prompt,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: tags.map((t) {
            final isSelected = selected.contains(t.$1);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onToggle(t.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.divider,
                    width: 1.5,
                  ),
                ),
                child: Text(
                  t.$2,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.textTertiary,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

// ─── COMMENT FIELD ───────────────────────────────────────────────────────

class _CommentField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;

  const _CommentField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
        Container(
          padding: const EdgeInsetsDirectional.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.dSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          child: TextField(
            controller: controller,
            maxLines: 4,
            minLines: 4,
            maxLength: 500,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              height: 1.6,
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              isCollapsed: true,
              border: InputBorder.none,
              counterText: '',
              hintText: hint,
              hintStyle: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            '${controller.text.length} / 500',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── FIXED CTA ───────────────────────────────────────────────────────────

class _FixedCta extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isLoading;

  const _FixedCta({
    required this.label,
    required this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.dDivider : AppColors.divider,
          ),
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screenPadding,
        AppSpacing.md,
        AppSpacing.screenPadding,
        AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: AppButton.primary(
          label: label,
          onPressed: isLoading ? null : onTap,
          leadingIcon: isLoading ? null : LucideIcons.send,
          loading: isLoading,
        ),
      ),
    );
  }
}
