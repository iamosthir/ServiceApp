import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/l10n.dart';
import '../../categories/providers/category_provider.dart';
import '../../home/data/models/category_model.dart';
import '../providers/showcase_provider.dart';

/// Bottom sheet for filtering the "My Skills" list by category. The
/// chip row offers every category that appears on at least one of the
/// user's own skills, plus an "All" chip to clear the filter.
class MySkillsFilterSheet extends ConsumerStatefulWidget {
  const MySkillsFilterSheet({super.key});

  @override
  ConsumerState<MySkillsFilterSheet> createState() =>
      _MySkillsFilterSheetState();
}

class _MySkillsFilterSheetState extends ConsumerState<MySkillsFilterSheet> {
  int? _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(mySkillsCategoryFilterProvider);
  }

  void _reset() => setState(() => _draft = null);

  void _apply() {
    ref.read(mySkillsCategoryFilterProvider.notifier).state = _draft;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;
    final categoriesAsync = ref.watch(categoriesListProvider);
    final myCategoryIds = ref.watch(mySkillsCategoriesProvider).toSet();
    final mediaPaddingBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.75,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius:
            const BorderRadius.vertical(top: Radius.circular(24)),
      ),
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
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding,
              4,
              AppSpacing.screenPadding,
              AppSpacing.base,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.mySkillsFilterTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _reset,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: 4,
                      horizontal: 4,
                    ),
                    child: Text(
                      l10n.filterResetAll,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.mySkillsFilterCategorySection,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  categoriesAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsetsDirectional.all(AppSpacing.base),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    error: (e, _) => Text(
                      l10n.commonError,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    data: (categories) {
                      final options = <CategoryModel>[
                        for (final c in categories)
                          if (myCategoryIds.contains(c.id)) c,
                      ];
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FilterChip(
                            label: l10n.skillFilterAll,
                            selected: _draft == null,
                            onTap: () => setState(() => _draft = null),
                          ),
                          for (final c in options)
                            _FilterChip(
                              label: c.name(lang),
                              selected: _draft == c.id,
                              onTap: () => setState(() => _draft = c.id),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.dDivider : AppColors.divider,
                ),
              ),
            ),
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screenPadding,
              AppSpacing.base,
              AppSpacing.screenPadding,
              mediaPaddingBottom + AppSpacing.base,
            ),
            child: Row(
              children: [
                _CloseButton(
                  onTap: () => Navigator.of(context).pop(),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ApplyButton(
                    label: l10n.filterApply,
                    onTap: _apply,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 40,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary
              : (isDark ? AppColors.dSurface : AppColors.surface),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColors.dDivider : AppColors.divider),
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _CloseButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CloseButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.dDivider : AppColors.divider,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Icon(
          LucideIcons.x,
          size: 20,
          color: theme.textTheme.bodyMedium?.color,
        ),
      ),
    );
  }
}

class _ApplyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ApplyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

Future<void> showMySkillsFilterSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const MySkillsFilterSheet(),
  );
}
