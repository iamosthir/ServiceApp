import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../categories/providers/category_provider.dart';
import '../../home/data/models/category_model.dart';
import '../providers/marketplace_provider.dart';
import 'widgets/form_scaffold_widgets.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final String storeSlug;

  const AddProductScreen({super.key, required this.storeSlug});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  static const int _maxPhotos = 6;

  final List<String> _photoPaths = <String>[];
  final ImagePicker _picker = ImagePicker();

  CategoryModel? _category;
  bool _submitting = false;
  String? _errorMessage;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_photoPaths.length >= _maxPhotos) return;
    final remaining = _maxPhotos - _photoPaths.length;
    final List<XFile> files = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 88,
    );
    if (files.isEmpty) return;
    setState(() {
      _photoPaths.addAll(files.take(remaining).map((f) => f.path));
    });
  }

  void _removePhotoAt(int index) {
    setState(() => _photoPaths.removeAt(index));
  }

  Future<void> _selectCategory() async {
    final list = await ref.read(categoriesListProvider.future);
    if (!mounted) return;
    final languageCode = Localizations.localeOf(context).languageCode;
    final result = await showBottomSheetPicker(
      context: context,
      title: context.l10n.marketplaceSelectCategory,
      options: list.map((c) => c.name(languageCode)).toList(),
      selected: _category?.name(languageCode),
    );
    if (result != null) {
      setState(() {
        _category = list.firstWhere(
          (c) => c.name(languageCode) == result,
          orElse: () => list.first,
        );
      });
    }
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final desc = _descController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = l10n.marketplaceValidationNameRequired);
      return;
    }
    if (desc.isEmpty) {
      setState(() => _errorMessage = l10n.marketplaceValidationDescRequired);
      return;
    }
    if (_photoPaths.isEmpty) {
      setState(() => _errorMessage = l10n.marketplaceValidationPhotosRequired);
      return;
    }

    final price = double.tryParse(_priceController.text.trim());

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      // Resolve the store by slug to get its id, since the create-product
      // endpoint is keyed on storeId, not slug.
      final store =
          await ref.read(storeDetailProvider(widget.storeSlug).future);

      await ref.read(createProductProvider.notifier).submit(
            CreateProductInput(
              storeId: store.id,
              nameAr: name,
              nameEn: name,
              descriptionAr: desc,
              descriptionEn: desc,
              price: price,
              categoryId: _category?.id,
              imagePaths: _photoPaths,
            ),
          );
      if (!mounted) return;
      // Pop back to the store detail screen — the store products provider
      // was invalidated by the notifier so the new product will appear
      // automatically once approval clears.
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _errorMessage = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              child: FormAppBar(
                title: l10n.marketplaceAddProductTitle,
                onBack: () => context.pop(),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  4,
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                ),
                children: [
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _PhotosSection(
                      label: l10n.marketplaceProductPhotosLabel,
                      hint: l10n.marketplaceProductPhotosHint,
                      photoPaths: _photoPaths,
                      maxPhotos: _maxPhotos,
                      onAdd: _addPhoto,
                      onRemove: _removePhotoAt,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldProductName,
                      required: true,
                      child: _TextFieldWrap(
                        controller: _nameController,
                        hint: l10n.marketplaceFieldProductNameHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldDescription,
                      required: true,
                      child: _TextFieldWrap(
                        controller: _descController,
                        hint: l10n.marketplaceFieldDescriptionHint,
                        minLines: 3,
                        maxLines: 5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldPrice,
                      helperText: l10n.marketplacePriceHintOptional,
                      child: _TextFieldWrap(
                        controller: _priceController,
                        hint: '25.00',
                        icon: LucideIcons.dollarSign,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        formatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'[0-9.]'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldCategory,
                      child: DropdownSelectTile(
                        value: _category?.name(
                          Localizations.localeOf(context).languageCode,
                        ),
                        placeholder: l10n.marketplaceSelectCategory,
                        onTap: _selectCategory,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 480),
                    child: ReviewNotice(
                      text: l10n.marketplaceProductReviewNotice,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _FormError(message: _errorMessage!),
                  ],
                ],
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 560),
              child: FormSubmitBar(
                label: _submitting
                    ? '...'
                    : l10n.marketplaceAddProductSubmit,
                icon: _submitting ? LucideIcons.loader : LucideIcons.check,
                color: AppColors.primary,
                onTap: _submitting ? () {} : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormError extends StatelessWidget {
  final String message;

  const _FormError({required this.message});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.error.withValues(alpha: 0.12)
            : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? AppColors.error.withValues(alpha: 0.4)
              : const Color(0xFFFCA5A5),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.alertCircle,
              size: 16, color: AppColors.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotosSection extends StatelessWidget {
  final String label;
  final String hint;
  final List<String> photoPaths;
  final int maxPhotos;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _PhotosSection({
    required this.label,
    required this.hint,
    required this.photoPaths,
    required this.maxPhotos,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 3),
            Text(
              '*',
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 72,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount:
                photoPaths.length + (photoPaths.length < maxPhotos ? 1 : 0),
            separatorBuilder: (context, _) => const SizedBox(width: 10),
            itemBuilder: (_, i) {
              if (i == photoPaths.length) {
                return _EmptySlot(onTap: onAdd, faded: false);
              }
              return _FilledSlot(
                path: photoPaths[i],
                isPrimary: i == 0,
                onRemove: () => onRemove(i),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Text(
          hint,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _FilledSlot extends StatelessWidget {
  final String path;
  final bool isPrimary;
  final VoidCallback onRemove;

  const _FilledSlot({
    required this.path,
    required this.isPrimary,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.file(
            File(path),
            width: 72,
            height: 72,
            fit: BoxFit.cover,
          ),
        ),
        if (isPrimary)
          PositionedDirectional(
            bottom: -4,
            start: -4,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.star,
                size: 11,
                color: Colors.white,
              ),
            ),
          ),
        PositionedDirectional(
          top: -4,
          end: -4,
          child: GestureDetector(
            onTap: onRemove,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.close,
                size: 12,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptySlot extends StatelessWidget {
  final VoidCallback onTap;
  final bool faded;

  const _EmptySlot({required this.onTap, required this.faded});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Opacity(
        opacity: faded ? 0.5 : 1,
        child: CustomPaint(
          size: const Size(72, 72),
          painter: _DashedSquarePainter(
            color: AppColors.divider,
            strokeWidth: 2,
            radius: 16,
            dashLength: 5,
            dashSpace: 4,
          ),
          child: SizedBox(
            width: 72,
            height: 72,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.plus,
                size: 20,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedSquarePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final double dashLength;
  final double dashSpace;

  _DashedSquarePainter({
    required this.color,
    required this.strokeWidth,
    required this.radius,
    required this.dashLength,
    required this.dashSpace,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
          strokeWidth / 2,
          strokeWidth / 2,
          size.width - strokeWidth,
          size.height - strokeWidth),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashLength;
        canvas.drawPath(
          metric.extractPath(distance, next.clamp(0, metric.length)),
          paint,
        );
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedSquarePainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.radius != radius ||
      old.dashLength != dashLength ||
      old.dashSpace != dashSpace;
}

class _FieldGroup extends StatelessWidget {
  final String label;
  final bool required;
  final String? helperText;
  final Widget child;

  const _FieldGroup({
    required this.label,
    required this.child,
    this.required = false,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            if (required) ...[
              const SizedBox(width: 3),
              Text(
                '*',
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        child,
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText!,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}

class _TextFieldWrap extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? formatters;

  const _TextFieldWrap({
    required this.controller,
    required this.hint,
    this.icon,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.formatters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.dDivider : AppColors.divider,
          width: 1.5,
        ),
      ),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 14),
      child: Row(
        crossAxisAlignment: maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 18,
              color:
                  isDark ? AppColors.dTextTertiary : AppColors.textTertiary,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines,
              keyboardType: keyboardType,
              inputFormatters: formatters,
              cursorColor: AppColors.primary,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                color:
                    isDark ? AppColors.dTextPrimary : AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: isDark
                      ? AppColors.dTextTertiary
                      : AppColors.textTertiary,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
