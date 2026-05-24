import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../home/data/models/nearby_professional_model.dart';
import '../../professionals/providers/professional_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../providers/service_request_provider.dart';

const int _kMaxPhotos = 6;
const int _kMaxDescription = 500;

class RequestServiceScreen extends ConsumerStatefulWidget {
  final String professionalId;

  const RequestServiceScreen({super.key, required this.professionalId});

  @override
  ConsumerState<RequestServiceScreen> createState() =>
      _RequestServiceScreenState();
}

class _RequestServiceScreenState extends ConsumerState<RequestServiceScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _imagePicker = ImagePicker();
  final List<XFile> _photos = [];
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _descCtrl.addListener(() => setState(() {}));
    _titleCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      !_submitting &&
      _titleCtrl.text.trim().isNotEmpty &&
      _descCtrl.text.trim().isNotEmpty;

  Future<void> _pickPhoto() async {
    if (_photos.length >= _kMaxPhotos) return;
    final remaining = _kMaxPhotos - _photos.length;
    final picked = await _imagePicker.pickMultiImage(
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
      limit: remaining,
    );
    if (picked.isNotEmpty && mounted) {
      setState(() {
        // Only add up to the remaining capacity.
        final toAdd = picked.take(remaining);
        _photos.addAll(toAdd);
      });
    }
  }

  void _removePhoto(int index) {
    if (index >= 0 && index < _photos.length) {
      setState(() => _photos.removeAt(index));
    }
  }

  Future<void> _handleSubmit(NearbyProfessionalModel professional) async {
    if (!_canSubmit) return;
    setState(() => _submitting = true);

    final l10n = context.l10n;
    final priceText = _priceCtrl.text.trim();
    final notesText = _notesCtrl.text.trim();

    try {
      await submitServiceRequest(
        ref,
        professionalId: professional.user.id.toString(),
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        categoryId: professional.category?.id,
        subcategoryId: professional.subcategory?.id,
        customerLatitude: 33.3152,
        customerLongitude: 44.3661,
        customerAddress: 'Baghdad, Karrada',
        estimatedPrice:
            priceText.isNotEmpty ? double.tryParse(priceText) : null,
        notes: notesText.isNotEmpty ? notesText : null,
        imagePaths: _photos.map((f) => f.path).toList(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.requestServiceSuccess),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );

      context.go(AppRoutes.myOrders);
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);

      final errorMsg = e is AppException
          ? e.message
          : l10n.requestServiceErrorGeneric;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final asyncPro =
        ref.watch(professionalDetailApiProvider(widget.professionalId));

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.requestServiceTitle),
            Expanded(
              child: asyncPro.when(
                loading: () => const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                error: (_, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.commonError),
                      const SizedBox(height: AppSpacing.sm),
                      GestureDetector(
                        onTap: () => ref.invalidate(
                          professionalDetailApiProvider(
                              widget.professionalId),
                        ),
                        child: Text(
                          l10n.commonRetry,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                data: (professional) => ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screenPadding,
                    AppSpacing.sm,
                    AppSpacing.screenPadding,
                    AppSpacing.lg,
                  ),
                  children: [
                    // ─── Professional mini card ──────────────
                    AnimatedEntrance(
                      delay: Duration.zero,
                      child: _ProMiniCard(professional: professional),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // ─── Category (read-only) ───────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 80),
                      child: _LabeledBlock(
                        label: l10n.requestServiceCategory,
                        child: _CategoryReadOnly(
                          text: professional.specialtyLabel(languageCode),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Title ──────────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: _LabeledBlock(
                        label: l10n.requestServiceTitleLabel,
                        child: _SimpleField(
                          controller: _titleCtrl,
                          icon: LucideIcons.edit3,
                          hint: l10n.requestServiceTitleHint,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Description ────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 240),
                      child: _LabeledBlock(
                        label: l10n.requestServiceDescription,
                        child: _DescriptionField(
                          controller: _descCtrl,
                          hint: l10n.requestServiceDescriptionHint,
                          max: _kMaxDescription,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Estimated Price ────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 320),
                      child: _LabeledBlock(
                        label: l10n.requestServiceEstimatedPrice,
                        child: _SimpleField(
                          controller: _priceCtrl,
                          icon: LucideIcons.banknote,
                          hint: l10n.requestServiceEstimatedPriceHint,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Notes ──────────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 400),
                      child: _LabeledBlock(
                        label: l10n.requestServiceNotes,
                        child: _SimpleField(
                          controller: _notesCtrl,
                          icon: LucideIcons.stickyNote,
                          hint: l10n.requestServiceNotesHint,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Photos ─────────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 480),
                      child: _LabeledBlock(
                        label: l10n.requestServicePhotos,
                        child: _PhotoPicker(
                          photos: _photos,
                          max: _kMaxPhotos,
                          onAdd: _pickPhoto,
                          onRemove: _removePhoto,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Location ───────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 560),
                      child: _LabeledBlock(
                        label: l10n.requestServiceLocation,
                        child: const _LocationPicker(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),

                    // ─── Notice ─────────────────────────────
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 640),
                      child: _NoticeBox(text: l10n.requestServiceNotice),
                    ),
                  ],
                ),
              ),
            ),
            _SubmitBar(
              enabled: _canSubmit,
              submitting: _submitting,
              onSubmit: () {
                final pro = asyncPro.valueOrNull;
                if (pro != null) _handleSubmit(pro);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── PRO MINI CARD ───────────────────────────────────────────────────────

class _ProMiniCard extends StatelessWidget {
  final NearbyProfessionalModel professional;

  const _ProMiniCard({required this.professional});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final avatarUrl = professional.user.avatarUrl;
    final initials = professional.user.fullName.isNotEmpty
        ? professional.user.fullName[0].toUpperCase()
        : '?';

    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: AlignmentDirectional.topStart,
                end: AlignmentDirectional.bottomEnd,
                colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
              ),
            ),
            clipBehavior: Clip.antiAlias,
            alignment: Alignment.center,
            child: avatarUrl.isEmpty
                ? Text(
                    initials,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      color: Color(0xFF0284C7),
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : AppNetworkImage(
                    imageUrl: avatarUrl,
                    fit: BoxFit.cover,
                    width: 52,
                    height: 52,
                    errorWidget: Center(
                      child: Text(
                        initials,
                        style: const TextStyle(
                          fontFamily: 'Poppins',
                          color: Color(0xFF0284C7),
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  professional.user.fullName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      LucideIcons.star,
                      size: 13,
                      color: AppColors.star,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      professional.avgRating.toStringAsFixed(1),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.dTextPrimary
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        professional.specialtyLabel(languageCode),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: AppColors.textTertiary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (professional.distanceKm != null) ...[
            const Icon(
              LucideIcons.mapPin,
              size: 14,
              color: AppColors.textTertiary,
            ),
            const SizedBox(width: 4),
            Text(
              l10n.homeDistanceKm(
                  professional.distanceKm!.toStringAsFixed(1)),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── LABEL BLOCK ─────────────────────────────────────────────────────────

class _LabeledBlock extends StatelessWidget {
  final String label;
  final Widget child;

  const _LabeledBlock({required this.label, required this.child});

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

// ─── CATEGORY READ-ONLY ──────────────────────────────────────────────────

class _CategoryReadOnly extends StatelessWidget {
  final String text;

  const _CategoryReadOnly({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primaryLight, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.layoutGrid,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primaryDark,
              ),
            ),
          ),
          const Icon(LucideIcons.check, size: 16, color: AppColors.primary),
        ],
      ),
    );
  }
}

// ─── FIELDS ──────────────────────────────────────────────────────────────

class _SimpleField extends StatelessWidget {
  final TextEditingController controller;
  final IconData icon;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  const _SimpleField({
    required this.controller,
    required this.icon,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
  });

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
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textTertiary),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
              cursorColor: AppColors.primary,
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                hintText: hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DescriptionField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int max;

  const _DescriptionField({
    required this.controller,
    required this.hint,
    required this.max,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            maxLength: max,
            inputFormatters: [LengthLimitingTextInputFormatter(max)],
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
            l10n.requestServiceCharCounter(controller.text.length, max),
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

// ─── PHOTO PICKER ────────────────────────────────────────────────────────

class _PhotoPicker extends StatelessWidget {
  final List<XFile> photos;
  final int max;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  const _PhotoPicker({
    required this.photos,
    required this.max,
    required this.onAdd,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      height: 84,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.only(bottom: 4),
        children: [
          for (int i = 0; i < photos.length; i++) ...[
            _RealPhotoThumb(
              file: File(photos[i].path),
              onRemove: () => onRemove(i),
            ),
            const SizedBox(width: 10),
          ],
          if (photos.length < max) ...[
            _AddPhotoSlot(
              label: l10n.requestServicePhotoAdd,
              onTap: onAdd,
            ),
            const SizedBox(width: 10),
          ],
          _PhotoCountSlot(
            label: l10n.requestServicePhotoCount(photos.length, max),
          ),
        ],
      ),
    );
  }
}

class _RealPhotoThumb extends StatelessWidget {
  final File file;
  final VoidCallback onRemove;

  const _RealPhotoThumb({required this.file, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              file,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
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
                child:
                    const Icon(LucideIcons.x, size: 12, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddPhotoSlot extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _AddPhotoSlot({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: 80,
        height: 80,
        child: CustomPaint(
          painter: _DashedRectPainter(
            color: AppColors.divider,
            radius: 16,
            strokeWidth: 2,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                LucideIcons.camera,
                size: 22,
                color: AppColors.textTertiary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoCountSlot extends StatelessWidget {
  final String label;

  const _PhotoCountSlot({required this.label});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.4,
      child: SizedBox(
        width: 80,
        height: 80,
        child: CustomPaint(
          painter: _DashedRectPainter(
            color: AppColors.divider,
            radius: 16,
            strokeWidth: 1.5,
          ),
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textTertiary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  _DashedRectPainter({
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
    const dashWidth = 6.0;
    const dashSpace = 4.0;
    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

// ─── LOCATION PICKER ─────────────────────────────────────────────────────

class _LocationPicker extends StatelessWidget {
  const _LocationPicker();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 140,
            child: Stack(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      stops: [0.0, 0.4, 1.0],
                      colors: [
                        Color(0xFFE0F2FE),
                        Color(0xFFBAE6FD),
                        Color(0xFF7DD3FC),
                      ],
                    ),
                  ),
                  child: SizedBox.expand(),
                ),
                Positioned.fill(
                  child: CustomPaint(painter: _LocMapGridPainter()),
                ),
                const Center(child: _AccuracyRing()),
                const Center(child: _CustomerPin()),
                PositionedDirectional(
                  bottom: 10,
                  end: 10,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.dSurface : AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      LucideIcons.navigation,
                      size: 18,
                      color: isDark
                          ? AppColors.dTextPrimary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: isDark ? AppColors.dSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.info.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.mapPin,
                  size: 18,
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.requestServiceDefaultAddressTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      l10n.requestServiceDefaultAddressSubtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  l10n.requestServiceLocationChange,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LocMapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0284C7).withValues(alpha: 0.12)
      ..strokeWidth = 0.5;
    for (var y = 35.0; y < size.height; y += 35) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (var x = 100.0; x < size.width; x += 100) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    final road = Paint()..color = Colors.white.withValues(alpha: 0.35);
    canvas.save();
    canvas.translate(size.width / 2, 57);
    canvas.rotate(-0.087);
    canvas.drawRect(
      Rect.fromCenter(
          center: Offset.zero, width: size.width + 80, height: 14),
      road,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AccuracyRing extends StatelessWidget {
  const _AccuracyRing();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 80,
      height: 80,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.info.withValues(alpha: 0.06),
        border: Border.all(
          color: AppColors.info.withValues(alpha: 0.2),
          width: 2,
        ),
      ),
    );
  }
}

class _CustomerPin extends StatelessWidget {
  const _CustomerPin();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -0.785,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.info,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.info.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Transform.rotate(
              angle: 0.785,
              child: const Icon(
                LucideIcons.mapPin,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─── NOTICE ──────────────────────────────────────────────────────────────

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
            child: Icon(
              LucideIcons.info,
              size: 18,
              color: AppColors.accent,
            ),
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

// ─── SUBMIT BAR ──────────────────────────────────────────────────────────

class _SubmitBar extends StatelessWidget {
  final bool enabled;
  final bool submitting;
  final VoidCallback onSubmit;

  const _SubmitBar({
    required this.enabled,
    this.submitting = false,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = context.l10n;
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
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: enabled ? 1.0 : 0.5,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? onSubmit : null,
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: submitting
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.requestServiceSubmitting,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.send,
                          size: 20,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          l10n.requestServiceSubmit,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
