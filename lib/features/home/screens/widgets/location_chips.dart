import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/animated_entrance.dart';
import '../../../../core/widgets/app_shimmer.dart';
import '../../../../l10n/l10n.dart';
import '../../data/models/governorate_model.dart';
import '../../providers/home_provider.dart';
import 'section_header.dart';

class LocationChips extends ConsumerWidget {
  final int baseDelayMs;

  const LocationChips({
    super.key,
    this.baseDelayMs = 0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final governoratesAsync = ref.watch(governoratesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: l10n.homeSectionLocation),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          height: 38,
          child: governoratesAsync.when(
            loading: () => const _ChipsSkeleton(),
            error: (_, _) => _ChipsErrorRetry(
              onRetry: () => ref.invalidate(governoratesProvider),
            ),
            data: (governorates) =>
                _ChipsList(
              governorates: governorates,
              baseDelayMs: baseDelayMs,
            ),
          ),
        ),
      ],
    );
  }
}

class _ChipsList extends ConsumerWidget {
  final List<GovernorateModel> governorates;
  final int baseDelayMs;

  const _ChipsList({
    required this.governorates,
    required this.baseDelayMs,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final selected = ref.watch(selectedGovernorateProvider);
    final selectedId = selected?.id;

    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      itemCount: governorates.length + 1,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (context, index) {
        final delay = Duration(
          milliseconds: baseDelayMs + (index.clamp(0, 5) * 60),
        );
        if (index == 0) {
          return AnimatedEntrance(
            delay: delay,
            duration: const Duration(milliseconds: 400),
            beginOffset: const Offset(0.15, 0),
            child: _Chip(
              label: l10n.homeMyLocation,
              icon: LucideIcons.crosshair,
              variant: _ChipVariant.gps,
              onTap: () => ref
                  .read(selectedGovernorateProvider.notifier)
                  .state = null,
            ),
          );
        }
        final gov = governorates[index - 1];
        final isSelected = gov.id == selectedId;
        return AnimatedEntrance(
          delay: delay,
          duration: const Duration(milliseconds: 500),
          beginOffset: const Offset(0.25, 0),
          beginScale: 0.85,
          curve: Curves.easeOutCubic,
          scaleCurve: Curves.easeOutBack,
          child: _Chip(
            label: gov.name(languageCode),
            variant: isSelected
                ? _ChipVariant.active
                : _ChipVariant.inactive,
            onTap: () => ref
                .read(selectedGovernorateProvider.notifier)
                .state = gov,
          ),
        );
      },
    );
  }
}

class _ChipsSkeleton extends StatelessWidget {
  const _ChipsSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, _) => const ShimmerBox(
          width: 90,
          height: 38,
          radius: 19,
        ),
      ),
    );
  }
}

class _ChipsErrorRetry extends StatelessWidget {
  final VoidCallback onRetry;
  const _ChipsErrorRetry({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Row(
        children: [
          Text(
            context.l10n.commonError,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          GestureDetector(
            onTap: onRetry,
            behavior: HitTestBehavior.opaque,
            child: Text(
              context.l10n.commonRetry,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _ChipVariant { inactive, active, gps }

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final _ChipVariant variant;
  final VoidCallback? onTap;

  const _Chip({
    required this.label,
    required this.variant,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color bg;
    Color fg;
    Color border;
    switch (variant) {
      case _ChipVariant.active:
        bg = AppColors.primaryDark;
        fg = Colors.white;
        border = AppColors.primaryDark;
        break;
      case _ChipVariant.gps:
        bg = AppColors.primaryLight;
        fg = AppColors.primary;
        border = AppColors.primary;
        break;
      case _ChipVariant.inactive:
        bg = AppColors.surface;
        fg = AppColors.textSecondary;
        border = AppColors.divider;
    }

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 38,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
