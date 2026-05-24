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
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../home/data/models/category_model.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/models/skill_showcase_model.dart';
import '../providers/showcase_provider.dart';
import '../widgets/category_picker_sheet.dart';

class CreateSkillShowcaseScreen extends ConsumerStatefulWidget {
  /// When set, the screen opens in edit mode — fields are pre-filled
  /// from [editShowcase] and submission goes to `PUT /skill-showcases/{id}`
  /// instead of POST. Photos are read-only in edit mode because the
  /// API's update endpoint doesn't accept image uploads.
  final SkillShowcaseModel? editShowcase;

  const CreateSkillShowcaseScreen({super.key, this.editShowcase});

  @override
  ConsumerState<CreateSkillShowcaseScreen> createState() =>
      _CreateSkillShowcaseScreenState();
}

class _CreateSkillShowcaseScreenState
    extends ConsumerState<CreateSkillShowcaseScreen> {
  static const int _maxPhotos = 8;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _includedCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final List<String> _photoPaths = <String>[];

  CategoryModel? _selectedCategory;
  bool _submitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.editShowcase != null;

  @override
  void initState() {
    super.initState();
    _descCtrl.addListener(() => setState(() {}));
    final editing = widget.editShowcase;
    if (editing != null) {
      // Prefer the English field for the form — the backend stores
      // parallel _ar/_en columns and the user can retype in either.
      _titleCtrl.text = editing.titleEn.isNotEmpty
          ? editing.titleEn
          : editing.titleAr;
      _descCtrl.text = editing.descriptionEn?.isNotEmpty == true
          ? editing.descriptionEn!
          : (editing.descriptionAr ?? '');
      _includedCtrl.text = editing.technicalDetails ?? '';
      _selectedCategory = editing.category;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _includedCtrl.dispose();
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
      _photoPaths.addAll(
        files.take(remaining).map((f) => f.path),
      );
    });
  }

  void _removePhoto(int index) {
    setState(() => _photoPaths.removeAt(index));
  }

  Future<void> _pickCategory() async {
    final picked = await showCategoryPickerSheet(
      context,
      selectedId: _selectedCategory?.id,
    );
    if (picked != null) {
      setState(() => _selectedCategory = picked);
    }
  }

  Future<void> _submit() async {
    final title = _titleCtrl.text.trim();
    final desc = _descCtrl.text.trim();
    if (title.isEmpty || desc.isEmpty) return;

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      if (_isEditing) {
        await ref.read(updateShowcaseProvider.notifier).submit(
              UpdateShowcaseInput(
                id: widget.editShowcase!.id,
                titleAr: title,
                titleEn: title,
                descriptionAr: desc,
                descriptionEn: desc,
                technicalDetails: _includedCtrl.text.trim().isNotEmpty
                    ? _includedCtrl.text.trim()
                    : null,
                categoryId: _selectedCategory?.id,
              ),
            );
      } else {
        await ref.read(createShowcaseProvider.notifier).submit(
              CreateShowcaseInput(
                titleAr: title,
                titleEn: title,
                descriptionAr: desc,
                descriptionEn: desc,
                technicalDetails: _includedCtrl.text.trim().isNotEmpty
                    ? _includedCtrl.text.trim()
                    : null,
                categoryId: _selectedCategory?.id,
                imagePaths: _photoPaths,
              ),
            );
      }
      if (!mounted) return;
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
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final existingImageUrls =
        widget.editShowcase?.galleryUrls ?? const <String>[];

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(
              title: _isEditing
                  ? l10n.skillEditTitle
                  : l10n.skillCreateTitle,
            ),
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
                    child: _LabeledBlock(
                      label: l10n.skillCreatePhotos,
                      required: !_isEditing,
                      child: _isEditing
                          ? _ExistingPhotos(urls: existingImageUrls)
                          : _PhotoUploader(
                              photoPaths: _photoPaths,
                              onAdd: _addPhoto,
                              onRemove: _removePhoto,
                              addLabel: l10n.skillCreateAddPhotos,
                              limitsLabel: l10n.skillCreatePhotoLimits,
                            ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _LabeledBlock(
                      label: l10n.skillCreateSkillTitle,
                      required: true,
                      child: _SimpleInput(
                        controller: _titleCtrl,
                        hint: l10n.skillCreateSkillTitleHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _LabeledBlock(
                      label: l10n.skillCreateCategory,
                      required: false,
                      child: _CategoryField(
                        label: _selectedCategory?.name(lang),
                        hint: l10n.skillCreateCategoryHint,
                        onTap: _pickCategory,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: _LabeledBlock(
                      label: l10n.skillCreateDescription,
                      required: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _TextAreaField(
                            controller: _descCtrl,
                            hint: l10n.skillCreateDescriptionHint,
                            maxLines: 4,
                            max: 1000,
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Text(
                              '${_descCtrl.text.length} / 1000',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _LabeledBlock(
                      label: l10n.skillCreateIncluded,
                      required: false,
                      child: _TextAreaField(
                        controller: _includedCtrl,
                        hint: l10n.skillCreateIncludedHint,
                        maxLines: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _NoticeBox(
                      text: _isEditing
                          ? l10n.skillEditNotice
                          : l10n.skillCreateNotice,
                    ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.base),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 480),
              child: _FixedBottom(
                label: _isEditing
                    ? l10n.skillEditSubmit
                    : l10n.skillCreateSubmit,
                isLoading: _submitting,
                onTap: _submitting ? null : _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledBlock extends StatelessWidget {
  final String label;
  final bool required;
  final Widget child;

  const _LabeledBlock({
    required this.label,
    required this.required,
    required this.child,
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
            if (required)
              const Text(
                '*',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _PhotoUploader extends StatelessWidget {
  final List<String> photoPaths;
  final VoidCallback onAdd;
  final void Function(int index) onRemove;
  final String addLabel;
  final String limitsLabel;

  const _PhotoUploader({
    required this.photoPaths,
    required this.onAdd,
    required this.onRemove,
    required this.addLabel,
    required this.limitsLabel,
  });

  static const List<List<Color>> _gradients = [
    [Color(0xFFF3E8FF), Color(0xFFC4B5FD)],
    [Color(0xFFDBEAFE), Color(0xFF93C5FD)],
    [Color(0xFFFEF3C7), Color(0xFFFDE68A)],
    [Color(0xFFFCE7F3), Color(0xFFFBCFE8)],
    [Color(0xFFD1FAE5), Color(0xFF6EE7B7)],
    [Color(0xFFE0E7FF), Color(0xFFC7D2FE)],
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 126,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(bottom: 4),
        children: [
          _AddZone(
            label: addLabel,
            limitsLabel: limitsLabel,
            onTap: onAdd,
          ),
          const SizedBox(width: 10),
          for (int i = 0; i < photoPaths.length; i++) ...[
            _UploadedPhoto(
              filePath: photoPaths[i],
              gradient: _gradients[i % _gradients.length],
              onRemove: () => onRemove(i),
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _ExistingPhotos extends StatelessWidget {
  final List<String> urls;

  const _ExistingPhotos({required this.urls});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    if (urls.isEmpty) {
      return Container(
        height: 80,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          l10n.skillEditPhotosNone,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textTertiary,
          ),
        ),
      );
    }
    return SizedBox(
      height: 126,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(bottom: 4),
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) => SizedBox(
          width: 120,
          height: 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AppNetworkImage(
              imageUrl: urls[i],
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    ).withFooter(
      theme: theme,
      text: l10n.skillEditPhotosReadOnly,
    );
  }
}

// Small extension for composing a trailing caption under the read-only
// photo strip without blowing up the widget tree.
extension _WithFooter on Widget {
  Widget withFooter({required ThemeData theme, required String text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        this,
        const SizedBox(height: 6),
        Text(
          text,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 11,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _AddZone extends StatelessWidget {
  final String label;
  final String limitsLabel;
  final VoidCallback onTap;

  const _AddZone({
    required this.label,
    required this.limitsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 120,
        height: 120,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: AppColors.primary,
            radius: 20,
            strokeWidth: 2,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.camera,
                  size: 28,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  limitsLabel,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _UploadedPhoto extends StatelessWidget {
  final String filePath;
  final List<Color> gradient;
  final VoidCallback onRemove;

  const _UploadedPhoto({
    required this.filePath,
    required this.gradient,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: gradient,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.file(
              File(filePath),
              width: 120,
              height: 120,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Center(
                child: Icon(
                  LucideIcons.image,
                  size: 32,
                  color: gradient.last.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            top: -4,
            end: -4,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.error.withValues(alpha: 0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Icon(LucideIcons.x, size: 12, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(1, 1, size.width - 2, size.height - 2),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 6.0;
    const gap = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + dash), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) =>
      old.color != color || old.radius != radius || old.strokeWidth != strokeWidth;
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
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          hintText: hint,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _CategoryField extends StatelessWidget {
  final String? label;
  final String hint;
  final VoidCallback onTap;

  const _CategoryField({
    required this.label,
    required this.hint,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hasValue = label != null && label!.isNotEmpty;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 56,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(
              LucideIcons.layoutGrid,
              size: 18,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                hasValue ? label! : hint,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: hasValue
                      ? theme.textTheme.bodyLarge?.color
                      : AppColors.textTertiary,
                  fontWeight:
                      hasValue ? FontWeight.w500 : FontWeight.w400,
                ),
              ),
            ),
            const Icon(
              LucideIcons.chevronDown,
              size: 20,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _TextAreaField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final int? max;

  const _TextAreaField({
    required this.controller,
    required this.hint,
    required this.maxLines,
    this.max,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        minLines: maxLines,
        maxLength: max,
        inputFormatters: max != null
            ? [LengthLimitingTextInputFormatter(max)]
            : null,
        style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14, height: 1.6),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          isCollapsed: true,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          disabledBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          counterText: '',
          hintText: hint,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 14,
            color: AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _NoticeBox extends StatelessWidget {
  final String text;

  const _NoticeBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.accentLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.only(top: 1),
            child: Icon(LucideIcons.info, size: 18, color: AppColors.accent),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF9A5A20),
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FixedBottom extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onTap;

  const _FixedBottom({
    required this.label,
    this.isLoading = false,
    required this.onTap,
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
          loading: isLoading,
          onPressed: onTap,
        ),
      ),
    );
  }
}
