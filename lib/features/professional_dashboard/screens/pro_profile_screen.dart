import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/config/api_config.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../data/professional_profile_model.dart';
import '../providers/professional_profile_provider.dart';

class ProProfileScreen extends ConsumerStatefulWidget {
  const ProProfileScreen({super.key});

  @override
  ConsumerState<ProProfileScreen> createState() => _ProProfileScreenState();
}

class _ProProfileScreenState extends ConsumerState<ProProfileScreen> {
  final _picker = ImagePicker();
  bool _uploading = false;

  Future<void> _pickGalleryImages() async {
    final picked = await _picker.pickMultiImage(
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );
    if (picked.isEmpty) return;

    setState(() => _uploading = true);

    for (final file in picked) {
      final success = await ref
          .read(professionalProfileProvider.notifier)
          .uploadGalleryImage(filePath: file.path);
      if (!success || !mounted) break;
    }

    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _deleteGalleryImage(int imageId) async {
    await ref
        .read(professionalProfileProvider.notifier)
        .deleteGalleryImage(imageId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final langCode = Localizations.localeOf(context).languageCode;
    final profileAsync = ref.watch(professionalProfileProvider);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(
              title: l10n.proProfileTitle,
              action: profileAsync.valueOrNull != null
                  ? GestureDetector(
                      onTap: () =>
                          context.push(AppRoutes.professionalRegistration),
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              LucideIcons.pencil,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              l10n.commonEdit,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: profileAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(e.toString(),
                      style: const TextStyle(color: AppColors.error)),
                ),
                data: (profile) {
                  if (profile == null) {
                    return Center(child: Text(l10n.proProfileTitle));
                  }
                  return ListView(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screenPadding,
                      AppSpacing.xs,
                      AppSpacing.screenPadding,
                      AppSpacing.lg,
                    ),
                    children: [
                      AnimatedEntrance(
                        delay: Duration.zero,
                        child: _AvatarBlock(
                          l10n: l10n,
                          profile: profile,
                          langCode: langCode,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 80),
                        child: _FieldsCard(
                          l10n: l10n,
                          profile: profile,
                          langCode: langCode,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 160),
                        child: _GallerySection(
                          l10n: l10n,
                          gallery: profile.gallery,
                          uploading: _uploading,
                          onAdd: _pickGalleryImages,
                          onDelete: _deleteGalleryImage,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.base),
                      AnimatedEntrance(
                        delay: const Duration(milliseconds: 240),
                        child: _MobileToggle(
                          enabled: profile.isAvailable,
                          onToggle: () => ref
                              .read(professionalProfileProvider.notifier)
                              .toggleAvailability(),
                          label: l10n.proProfileMobileService,
                          desc: l10n.proProfileMobileDesc,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarBlock extends StatelessWidget {
  final AppLocalizations l10n;
  final ProfessionalProfile profile;
  final String langCode;

  const _AvatarBlock({
    required this.l10n,
    required this.profile,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final avatarUrl = ApiConfig.imageUrl(profile.user?.avatarUrl);
    final categoryName = profile.category?.name(langCode) ?? '';
    final subName = profile.subcategory?.name(langCode) ?? '';
    final subtitle =
        subName.isNotEmpty ? '$categoryName — $subName' : categoryName;

    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: avatarUrl.isEmpty
                    ? const LinearGradient(
                        begin: AlignmentDirectional.topStart,
                        end: AlignmentDirectional.bottomEnd,
                        colors: [Color(0xFFE0F2FE), Color(0xFFBAE6FD)],
                      )
                    : null,
                image: avatarUrl.isNotEmpty
                    ? DecorationImage(
                        image: AppCachedImageProvider(avatarUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 16,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: avatarUrl.isEmpty
                  ? const Icon(
                      LucideIcons.user,
                      size: 42,
                      color: Color(0xFF0284C7),
                    )
                  : null,
            ),
            PositionedDirectional(
              bottom: -2,
              end: -2,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color:
                        isDark ? AppColors.dBackground : AppColors.background,
                    width: 3,
                  ),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  LucideIcons.camera,
                  size: 14,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          profile.user?.fullName ?? '',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: profile.approvalStatus == 'approved'
                      ? AppColors.success
                      : AppColors.warning,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                profile.approvalStatus == 'approved'
                    ? l10n.proProfileApproved
                    : profile.approvalStatus,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldsCard extends StatelessWidget {
  final AppLocalizations l10n;
  final ProfessionalProfile profile;
  final String langCode;

  const _FieldsCard({
    required this.l10n,
    required this.profile,
    required this.langCode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fields = [
      (l10n.proProfileCategory, profile.category?.name(langCode) ?? ''),
      (l10n.proProfileSubcategory, profile.subcategory?.name(langCode) ?? ''),
      (l10n.proProfileDisplayName, profile.user?.fullName ?? ''),
      (
        l10n.proProfileSpecialization,
        profile.specialization(langCode) ?? ''
      ),
      (
        l10n.proProfileExperience,
        l10n.proProfileExpYearsValue(profile.experienceYears ?? 0)
      ),
      (
        l10n.proProfileWorkLocation,
        profile.workLocation?.address ?? ''
      ),
    ];
    return Container(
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int i = 0; i < fields.length; i++) ...[
            _FieldRow(label: fields[i].$1, value: fields[i].$2),
            Container(
              height: 1,
              color: isDark ? AppColors.dDivider : AppColors.divider,
            ),
          ],
          _FieldRow(
            label: l10n.proProfileBio,
            value: profile.bio(langCode) ?? '',
            multiline: true,
          ),
        ],
      ),
    );
  }
}

class _FieldRow extends StatelessWidget {
  final String label;
  final String value;
  final bool multiline;

  const _FieldRow({
    required this.label,
    required this.value,
    this.multiline = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
      child: Row(
        crossAxisAlignment:
            multiline ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GallerySection extends StatelessWidget {
  final AppLocalizations l10n;
  final List<GalleryImage> gallery;
  final bool uploading;
  final VoidCallback onAdd;
  final ValueChanged<int> onDelete;

  const _GallerySection({
    required this.l10n,
    required this.gallery,
    required this.uploading,
    required this.onAdd,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.proProfileGallerySection(gallery.length),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            GestureDetector(
              onTap: uploading ? null : onAdd,
              child: Text(
                l10n.proProfileAddPhotos,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: uploading
                      ? AppColors.textTertiary
                      : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 72,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (int i = 0; i < gallery.length; i++) ...[
                _GalleryTile(
                  image: gallery[i],
                  onDelete: () => onDelete(gallery[i].id),
                ),
                const SizedBox(width: 8),
              ],
              if (uploading)
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else
                GestureDetector(
                  onTap: onAdd,
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: CustomPaint(
                      painter: _DashedPainter(
                        color: AppColors.divider,
                        radius: 14,
                        strokeWidth: 2,
                      ),
                      child: const Center(
                        child: Icon(
                          LucideIcons.plus,
                          size: 20,
                          color: AppColors.textTertiary,
                        ),
                      ),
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

class _GalleryTile extends StatelessWidget {
  final GalleryImage image;
  final VoidCallback onDelete;

  const _GalleryTile({required this.image, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            image: image.imageUrl != null
                ? DecorationImage(
                    image: AppCachedImageProvider(
                      ApiConfig.imageUrl(image.imageUrl),
                    ),
                    fit: BoxFit.cover,
                  )
                : null,
            color: image.imageUrl == null ? const Color(0xFFE0F2FE) : null,
          ),
          alignment: Alignment.center,
          child: image.imageUrl == null
              ? const Icon(
                  LucideIcons.image,
                  size: 24,
                  color: AppColors.primary,
                )
              : null,
        ),
        PositionedDirectional(
          top: -6,
          end: -6,
          child: GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 22,
              height: 22,
              decoration: const BoxDecoration(
                color: AppColors.error,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.x,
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

class _DashedPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  _DashedPainter({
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
    const dash = 5.0;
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
  bool shouldRepaint(covariant _DashedPainter old) => false;
}

class _MobileToggle extends StatelessWidget {
  final bool enabled;
  final VoidCallback onToggle;
  final String label;
  final String desc;

  const _MobileToggle({
    required this.enabled,
    required this.onToggle,
    required this.label,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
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
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.smartphone,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  desc,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52,
              height: 30,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: enabled ? AppColors.primary : AppColors.divider,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment:
                    enabled ? MainAxisAlignment.end : MainAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x26000000),
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
