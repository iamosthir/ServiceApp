import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../categories/providers/category_provider.dart';
import '../../home/data/models/category_model.dart';

/// Bottom sheet that lets the user pick one category from the full
/// `/categories` list. Returns the chosen [CategoryModel] via
/// `Navigator.pop`, or null if the user dismisses the sheet.
class CategoryPickerSheet extends ConsumerWidget {
  final int? selectedId;

  const CategoryPickerSheet({super.key, this.selectedId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final isDark = theme.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;
    final categoriesAsync = ref.watch(categoriesListProvider);
    final mediaPaddingBottom = MediaQuery.of(context).padding.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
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
                    l10n.skillCreateCategory,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.dDivider
                          : AppColors.divider.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const Icon(
                      LucideIcons.x,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: categoriesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
              ),
              error: (err, _) => Padding(
                padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
                child: Center(
                  child: Text(
                    l10n.commonError,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ),
              data: (categories) {
                if (categories.isEmpty) {
                  return Padding(
                    padding:
                        const EdgeInsetsDirectional.all(AppSpacing.xl),
                    child: Center(
                      child: Text(
                        l10n.commonEmpty,
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    0,
                    AppSpacing.screenPadding,
                    mediaPaddingBottom + AppSpacing.base,
                  ),
                  itemCount: categories.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) {
                    final cat = categories[i];
                    final selected = cat.id == selectedId;
                    return _CategoryRow(
                      category: cat,
                      lang: lang,
                      selected: selected,
                      onTap: () => Navigator.of(context).pop(cat),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final CategoryModel category;
  final String lang;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryRow({
    required this.category,
    required this.lang,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.base,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryLight
              : (isDark ? AppColors.dSurface : AppColors.surface),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColors.dDivider : AppColors.divider),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: category.iconUrl.isNotEmpty
                  ? AppNetworkImage(
                      imageUrl: category.iconUrl,
                      fit: BoxFit.cover,
                    )
                  : const Icon(
                      LucideIcons.layoutGrid,
                      size: 20,
                      color: AppColors.primary,
                    ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                category.name(lang),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? AppColors.primaryDark
                      : theme.textTheme.titleMedium?.color,
                ),
              ),
            ),
            if (selected)
              const Icon(
                LucideIcons.checkCircle2,
                size: 20,
                color: AppColors.primary,
              ),
          ],
        ),
      ),
    );
  }
}

Future<CategoryModel?> showCategoryPickerSheet(
  BuildContext context, {
  int? selectedId,
}) {
  return showModalBottomSheet<CategoryModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CategoryPickerSheet(selectedId: selectedId),
  );
}
