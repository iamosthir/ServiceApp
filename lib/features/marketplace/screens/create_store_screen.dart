import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../home/data/models/governorate_model.dart';
import '../../home/providers/home_provider.dart';
import '../data/models/store_model.dart';
import '../providers/marketplace_provider.dart';
import 'widgets/form_scaffold_widgets.dart';

class CreateStoreScreen extends ConsumerStatefulWidget {
  final StoreModel? editStore;

  const CreateStoreScreen({super.key, this.editStore});

  @override
  ConsumerState<CreateStoreScreen> createState() => _CreateStoreScreenState();
}

class _CreateStoreScreenState extends ConsumerState<CreateStoreScreen> {
  StoreType _type = StoreType.handmade;
  GovernorateModel? _governorate;
  String? _logoPath;
  String? _coverPath;
  bool _submitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.editStore != null;

  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final store = widget.editStore;
    if (store != null) {
      _nameController.text = store.nameEn.isNotEmpty ? store.nameEn : store.nameAr;
      _descController.text = store.descriptionEn ?? store.descriptionAr ?? '';
      _phoneController.text = store.phone ?? '';
      _whatsappController.text = store.whatsapp ?? '';
      _type = store.storeType;
      // Governorate will be resolved in didChangeDependencies
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = widget.editStore;
    if (store != null && _governorate == null && store.governorate != null) {
      _governorate = store.governorate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    super.dispose();
  }

  Future<void> _selectGovernorate() async {
    final list = await ref.read(governoratesProvider.future);
    if (!mounted) return;
    final languageCode = Localizations.localeOf(context).languageCode;
    final result = await showBottomSheetPicker(
      context: context,
      title: context.l10n.marketplaceSelectGovernorate,
      options: list.map((g) => g.name(languageCode)).toList(),
      selected: _governorate?.name(languageCode),
    );
    if (result != null) {
      setState(() {
        _governorate = list.firstWhere(
          (g) => g.name(languageCode) == result,
          orElse: () => list.first,
        );
      });
    }
  }

  Future<void> _pickLogo() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 88,
    );
    if (file != null) {
      setState(() => _logoPath = file.path);
    }
  }

  Future<void> _pickCover() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 800,
      imageQuality: 88,
    );
    if (file != null) {
      setState(() => _coverPath = file.path);
    }
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final desc = _descController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorMessage = 'Store name is required');
      return;
    }
    if (desc.isEmpty) {
      setState(() => _errorMessage = 'Description is required');
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final StoreModel result;
      if (_isEditing) {
        result = await ref.read(updateStoreProvider.notifier).submit(
              UpdateStoreInput(
                id: widget.editStore!.id,
                nameAr: name,
                nameEn: name,
                descriptionAr: desc,
                descriptionEn: desc,
                storeType: _type,
                governorateId: _governorate?.id,
                phone: _phoneController.text.trim(),
                whatsapp: _whatsappController.text.trim(),
                logoPath: _logoPath,
                coverImagePath: _coverPath,
              ),
            );
      } else {
        result = await ref.read(createStoreProvider.notifier).submit(
              CreateStoreInput(
                nameAr: name,
                nameEn: name,
                descriptionAr: desc,
                descriptionEn: desc,
                storeType: _type,
                governorateId: _governorate?.id,
                phone: _phoneController.text.trim(),
                whatsapp: _whatsappController.text.trim(),
                logoPath: _logoPath,
                coverImagePath: _coverPath,
              ),
            );
      }
      if (!mounted) return;
      context.pushReplacement(
        AppRoutes.marketplaceStoreDetailFor(result.slug),
      );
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

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              child: FormAppBar(
                title: _isEditing
                    ? l10n.marketplaceEditStoreTitle
                    : l10n.marketplaceCreateStoreTitle,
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
                    child: _CoverUploadZone(
                      title: l10n.marketplaceUploadCoverTitle,
                      subtitle: l10n.marketplaceUploadCoverSub,
                      filePath: _coverPath,
                      onTap: _pickCover,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _LogoUploadRow(
                      title: l10n.marketplaceStoreLogo,
                      subtitle: l10n.marketplaceStoreLogoSub,
                      filePath: _logoPath,
                      onTap: _pickLogo,
                      onRemove: () => setState(() => _logoPath = null),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldStoreName,
                      required: true,
                      child: _TextFieldWrap(
                        controller: _nameController,
                        hint: l10n.marketplaceFieldStoreNameHint,
                        icon: LucideIcons.store,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldDescription,
                      required: true,
                      child: _TextFieldWrap(
                        controller: _descController,
                        hint: l10n.marketplaceFieldDescriptionHint,
                        minLines: 4,
                        maxLines: 6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldStoreType,
                      required: true,
                      child: _StoreTypeChips(
                        selected: _type,
                        onChanged: (t) => setState(() => _type = t),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 480),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldGovernorate,
                      child: DropdownSelectTile(
                        value: _governorate?.name(
                          Localizations.localeOf(context).languageCode,
                        ),
                        placeholder: l10n.marketplaceSelectGovernorate,
                        onTap: _selectGovernorate,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 560),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldPhone,
                      child: _TextFieldWrap(
                        controller: _phoneController,
                        hint: l10n.marketplacePhoneHintIq,
                        icon: LucideIcons.phone,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 640),
                    child: _FieldGroup(
                      label: l10n.marketplaceFieldWhatsApp,
                      child: _TextFieldWrap(
                        controller: _whatsappController,
                        hint: l10n.marketplacePhoneHintIq,
                        icon: LucideIcons.messageCircle,
                        iconColor: const Color(0xFF25D366),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 720),
                    child: ReviewNotice(text: l10n.marketplaceReviewNotice),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _FormError(message: _errorMessage!),
                  ],
                ],
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 800),
              child: FormSubmitBar(
                label: _submitting
                    ? '...'
                    : _isEditing
                        ? l10n.marketplaceUpdateStoreSubmit
                        : l10n.marketplaceCreateStoreSubmit,
                icon: _submitting
                    ? LucideIcons.loader
                    : _isEditing
                        ? LucideIcons.check
                        : LucideIcons.plus,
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
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFCA5A5)),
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
                fontFamily: 'Poppins',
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

class _CoverUploadZone extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? filePath;
  final VoidCallback onTap;

  const _CoverUploadZone({
    required this.title,
    required this.subtitle,
    required this.filePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filled = filePath != null;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: DottedBorderBox(
        height: 130,
        filled: filled,
        child: filled
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  File(filePath!),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 130,
                ),
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.image,
                    size: 28,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _LogoUploadRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final String? filePath;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _LogoUploadRow({
    required this.title,
    required this.subtitle,
    required this.filePath,
    required this.onTap,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filled = filePath != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: filled ? null : onTap,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: filled ? AppColors.primaryLight : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: filled
                      ? null
                      : Border.all(
                          color: AppColors.divider,
                          width: 2,
                          style: BorderStyle.solid,
                        ),
                ),
                clipBehavior: Clip.antiAlias,
                alignment: Alignment.center,
                child: filled
                    ? Image.file(
                        File(filePath!),
                        fit: BoxFit.cover,
                        width: 72,
                        height: 72,
                      )
                    : const Icon(
                        LucideIcons.plus,
                        size: 20,
                        color: AppColors.textTertiary,
                      ),
              ),
              if (filled)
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
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FieldGroup extends StatelessWidget {
  final String label;
  final bool required;
  final Widget child;

  const _FieldGroup({
    required this.label,
    required this.child,
    this.required = false,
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
      ],
    );
  }
}

class _TextFieldWrap extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final Color? iconColor;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;

  const _TextFieldWrap({
    required this.controller,
    required this.hint,
    this.icon,
    this.iconColor,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1.5),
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
              color: iconColor ?? AppColors.textTertiary,
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: TextField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines,
              keyboardType: keyboardType,
              cursorColor: AppColors.primary,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hint,
                hintStyle: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  color: AppColors.textTertiary,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreTypeChips extends StatelessWidget {
  final StoreType selected;
  final ValueChanged<StoreType> onChanged;

  const _StoreTypeChips({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _Chip(
          label: l10n.marketplaceTypeHandmade,
          icon: LucideIcons.sparkles,
          selected: selected == StoreType.handmade,
          onTap: () => onChanged(StoreType.handmade),
        ),
        _Chip(
          label: l10n.marketplaceTypeNonHandmade,
          selected: selected == StoreType.nonHandmade,
          onTap: () => onChanged(StoreType.nonHandmade),
        ),
        _Chip(
          label: l10n.marketplaceTypeMixed,
          selected: selected == StoreType.mixed,
          onTap: () => onChanged(StoreType.mixed),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        height: 36,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 14,
                color:
                    selected ? AppColors.primaryDark : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color:
                    selected ? AppColors.primaryDark : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
