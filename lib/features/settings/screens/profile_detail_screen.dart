import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/config/api_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../features/home/data/models/governorate_model.dart';
import '../../../features/home/providers/home_provider.dart';
import '../../../l10n/l10n.dart';
import '../providers/settings_provider.dart';
import '../widgets/sub_screen_header.dart';

class ProfileDetailScreen extends ConsumerStatefulWidget {
  const ProfileDetailScreen({super.key});

  @override
  ConsumerState<ProfileDetailScreen> createState() =>
      _ProfileDetailScreenState();
}

class _ProfileDetailScreenState extends ConsumerState<ProfileDetailScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _picker = ImagePicker();

  int? _selectedGovernorateId;
  String? _localAvatarPath;
  bool _initialized = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _initFields(AuthUser user) {
    if (_initialized) return;
    _initialized = true;
    _nameCtrl.text = user.fullName ?? '';
    _emailCtrl.text = user.email ?? '';
    _selectedGovernorateId = user.governorateId;
  }

  Future<void> _pickAvatar() async {
    final l10n = context.l10n;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.profileChangePhoto,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _PickerOption(
                      icon: LucideIcons.camera,
                      label: l10n.profileCamera,
                      onTap: () => Navigator.pop(ctx, ImageSource.camera),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.base),
                  Expanded(
                    child: _PickerOption(
                      icon: LucideIcons.image,
                      label: l10n.profileGallery,
                      onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 80,
    );
    if (picked == null) return;

    setState(() => _localAvatarPath = picked.path);

    final success = await ref
        .read(settingsControllerProvider.notifier)
        .uploadAvatar(picked.path);

    if (!mounted) return;
    if (success) {
      _showSnackBar(l10n.profileAvatarUpdated);
    } else {
      setState(() => _localAvatarPath = null);
      final error = ref.read(settingsControllerProvider).error;
      final msg =
          error is AppException ? error.message : l10n.profileUpdateFailed;
      _showSnackBar(msg);
    }
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();

    if (name.isEmpty) {
      _showSnackBar(l10n.profileNameRequired);
      return;
    }

    final success = await ref
        .read(settingsControllerProvider.notifier)
        .updateProfile(
          fullName: name,
          email: email.isEmpty ? null : email,
          governorateId: _selectedGovernorateId,
        );

    if (!mounted) return;
    if (success) {
      _showSnackBar(l10n.profileUpdateSuccess);
      context.pop();
    } else {
      final error = ref.read(settingsControllerProvider).error;
      final msg =
          error is AppException ? error.message : l10n.profileUpdateFailed;
      _showSnackBar(msg);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final user = ref.watch(authStateProvider).currentUser;
    final governoratesAsync = ref.watch(governoratesProvider);
    final langCode = Localizations.localeOf(context).languageCode;

    if (user != null) _initFields(user);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.profileTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.sm,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                children: [
                  // ── Avatar ───────────────────────────────────
                  AnimatedEntrance(
                    delay: Duration.zero,
                    child: Center(
                      child: _AvatarSection(
                        avatarUrl: ApiConfig.imageUrl(user?.avatarUrl),
                        localPath: _localAvatarPath,
                        name: user?.fullName ?? '',
                        onTap: _pickAvatar,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 60),
                    child: Center(
                      child: GestureDetector(
                        onTap: _pickAvatar,
                        child: Text(
                          l10n.profileChangePhoto,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // ── Phone (read-only) ────────────────────────
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 120),
                    child: _ReadOnlyField(
                      label: l10n.profilePhone,
                      value: user?.phone ?? '',
                      icon: LucideIcons.phone,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // ── Full Name ────────────────────────────────
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 200),
                    child: AppInput(
                      label: l10n.profileFullName,
                      hint: l10n.profileFullNameHint,
                      controller: _nameCtrl,
                      prefixIcon: LucideIcons.user,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // ── Email ────────────────────────────────────
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 280),
                    child: AppInput(
                      label: l10n.profileEmail,
                      hint: l10n.profileEmailHint,
                      controller: _emailCtrl,
                      prefixIcon: LucideIcons.mail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),

                  // ── Governorate ──────────────────────────────
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 360),
                    child: governoratesAsync.when(
                      data: (governorates) => _GovernorateDropdown(
                        label: l10n.profileGovernorate,
                        hint: l10n.profileGovernorateHint,
                        governorates: governorates,
                        selectedId: _selectedGovernorateId,
                        langCode: langCode,
                        onChanged: (id) =>
                            setState(() => _selectedGovernorateId = id),
                      ),
                      loading: () => AppInput(
                        label: l10n.profileGovernorate,
                        hint: l10n.commonLoading,
                        readOnly: true,
                        prefixIcon: LucideIcons.mapPin,
                      ),
                      error: (_, _) => AppInput(
                        label: l10n.profileGovernorate,
                        hint: l10n.commonRetry,
                        readOnly: true,
                        prefixIcon: LucideIcons.mapPin,
                        onTap: () => ref.invalidate(governoratesProvider),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl + AppSpacing.base),

                  // ── Save button ──────────────────────────────
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 440),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final isLoading =
                            ref.watch(settingsControllerProvider).isLoading;
                        return AppButton.primary(
                          label: l10n.profileSave,
                          onPressed: isLoading ? null : _save,
                          loading: isLoading,
                        );
                      },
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
}

// ── Avatar Section ─────────────────────────────────────────────────────────

class _AvatarSection extends StatelessWidget {
  final String avatarUrl;
  final String? localPath;
  final String name;
  final VoidCallback onTap;

  const _AvatarSection({
    required this.avatarUrl,
    required this.localPath,
    required this.name,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: (localPath == null && avatarUrl.isEmpty)
                  ? const LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [AppColors.primary, AppColors.primaryDark],
                    )
                  : null,
              image: localPath != null
                  ? DecorationImage(
                      image: FileImage(File(localPath!)),
                      fit: BoxFit.cover,
                    )
                  : avatarUrl.isNotEmpty
                      ? DecorationImage(
                          image: AppCachedImageProvider(avatarUrl),
                          fit: BoxFit.cover,
                        )
                      : null,
            ),
            alignment: Alignment.center,
            child: (localPath == null && avatarUrl.isEmpty)
                ? Text(
                    _initials(name),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : null,
          ),
          PositionedDirectional(
            bottom: 0,
            end: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDark ? AppColors.dSurface : AppColors.surface,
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
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }
}

// ── Read-only field (phone) ────────────────────────────────────────────────

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _ReadOnlyField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? AppColors.dTextSecondary : AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.base,
            vertical: AppSpacing.base,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.dSurface.withValues(alpha: 0.5)
                : AppColors.surface.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          child: Row(
            children: [
              Padding(
                padding:
                    const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: Icon(icon, size: 20, color: AppColors.textTertiary),
              ),
              Expanded(
                child: Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
              Icon(LucideIcons.lock, size: 16, color: AppColors.textTertiary),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Governorate dropdown ───────────────────────────────────────────────────

class _GovernorateDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final List<GovernorateModel> governorates;
  final int? selectedId;
  final String langCode;
  final ValueChanged<int?> onChanged;

  const _GovernorateDropdown({
    required this.label,
    required this.hint,
    required this.governorates,
    required this.selectedId,
    required this.langCode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.dSurface : AppColors.surface;
    final textTertiary =
        isDark ? AppColors.dTextTertiary : AppColors.textTertiary;
    final textSecondary =
        isDark ? AppColors.dTextSecondary : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.base,
          ),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            border: Border.all(color: AppColors.divider, width: 1.5),
          ),
          child: Row(
            children: [
              Padding(
                padding:
                    const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child:
                    Icon(LucideIcons.mapPin, size: 20, color: textTertiary),
              ),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedId,
                    hint: Text(
                      hint,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: textTertiary),
                    ),
                    isExpanded: true,
                    icon: Icon(
                      LucideIcons.chevronDown,
                      size: 20,
                      color: textTertiary,
                    ),
                    dropdownColor: fillColor,
                    style: theme.textTheme.bodyLarge,
                    items: governorates.map((g) {
                      return DropdownMenuItem<int>(
                        value: g.id,
                        child: Text(g.name(langCode)),
                      );
                    }).toList(),
                    onChanged: onChanged,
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

// ── Image source picker option ─────────────────────────────────────────────

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.lg,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, size: 28, color: AppColors.primary),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
