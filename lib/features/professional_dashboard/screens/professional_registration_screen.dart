import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/errors/app_exception.dart';
import '../../auth/data/auth_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';
import '../../categories/data/models/category_model.dart';
import '../../categories/providers/category_provider.dart';
import '../../settings/widgets/sub_screen_header.dart';
import '../providers/professional_profile_provider.dart';

enum _ExpBand { e0to2, e3to5, e6to10, e10plus }

class ProfessionalRegistrationScreen extends ConsumerStatefulWidget {
  const ProfessionalRegistrationScreen({super.key});

  @override
  ConsumerState<ProfessionalRegistrationScreen> createState() =>
      _ProfessionalRegistrationScreenState();
}

class _ProfessionalRegistrationScreenState
    extends ConsumerState<ProfessionalRegistrationScreen> {
  final _specCtrl = TextEditingController();
  final _bioCtrl = TextEditingController();
  _ExpBand _exp = _ExpBand.e6to10;

  int? _categoryId;
  int? _subcategoryId;
  List<CategoryModel> _subcategories = const [];
  bool _loadingSubcategories = false;
  double _workLatitude = 33.3152;
  double _workLongitude = 44.3661;
  String _workAddress = 'Al-Mansour, Baghdad';
  int _governorateId = 1;

  @override
  void dispose() {
    _specCtrl.dispose();
    _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _onCategorySelected(CategoryModel category) async {
    setState(() {
      _categoryId = category.id;
      _subcategoryId = null;
      _subcategories = const [];
      _loadingSubcategories = true;
    });

    try {
      final detail =
          await ref.read(categoryDetailProvider(category.slug).future);
      if (mounted) {
        setState(() {
          _subcategories = detail.children;
          _loadingSubcategories = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingSubcategories = false);
    }
  }

  int _experienceYears() => switch (_exp) {
        _ExpBand.e0to2 => 1,
        _ExpBand.e3to5 => 4,
        _ExpBand.e6to10 => 8,
        _ExpBand.e10plus => 12,
      };

  Future<void> _submit() async {
    final l10n = context.l10n;
    final isArabic =
        Localizations.localeOf(context).languageCode == 'ar';

    if (_categoryId == null || _subcategoryId == null) {
      _showSnackBar(l10n.proRegCategoryRequired);
      return;
    }

    final bioText = _bioCtrl.text.trim();
    final specText = _specCtrl.text.trim();

    final result = await ref
        .read(professionalRegistrationProvider.notifier)
        .register(
          categoryId: _categoryId!,
          subcategoryId: _subcategoryId!,
          bioAr: isArabic ? bioText : null,
          bioEn: isArabic ? null : bioText,
          experienceYears: _experienceYears(),
          specializationAr: isArabic ? specText : null,
          specializationEn: isArabic ? null : specText,
          workLatitude: _workLatitude,
          workLongitude: _workLongitude,
          workAddress: _workAddress,
          governorateId: _governorateId,
        );

    if (!mounted) return;

    if (result != null) {
      // Re-fetch the user profile so role & approval_status update globally.
      final profileResult =
          await ref.read(authRepositoryProvider).getProfile();
      profileResult.when(
        success: (user) {
          ref.read(authStateProvider.notifier).setUser(user);
        },
        failure: (_) {},
      );

      if (!mounted) return;
      _showSnackBar(l10n.proRegSuccess);
      context.pop();
    } else {
      final error = ref.read(professionalRegistrationProvider).error;
      final msg = error is AppException
          ? error.message
          : l10n.proRegFailed;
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
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.proRegTitle),
            AnimatedEntrance(
              delay: Duration.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  0,
                  AppSpacing.screenPadding,
                  AppSpacing.md,
                ),
                child: _ProgressBar(
                  current: 2,
                  total: 3,
                  label: l10n.proRegStepCount(2, 3),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                children: [
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final categoriesAsync =
                            ref.watch(categoriesListProvider);
                        final langCode =
                            Localizations.localeOf(context).languageCode;
                        return _CategoryDropdown(
                          label: l10n.proRegCategory,
                          required: true,
                          icon: LucideIcons.layoutGrid,
                          hint: l10n.proRegCategory,
                          categories: categoriesAsync.valueOrNull ?? const [],
                          selectedId: _categoryId,
                          langCode: langCode,
                          loading: categoriesAsync.isLoading,
                          onChanged: (cat) {
                            if (cat != null) _onCategorySelected(cat);
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: Builder(
                      builder: (context) {
                        final langCode =
                            Localizations.localeOf(context).languageCode;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CategoryDropdown(
                              label: l10n.proRegSubcategory,
                              required: true,
                              icon: LucideIcons.briefcase,
                              hint: _loadingSubcategories
                                  ? l10n.commonLoading
                                  : l10n.proRegSubcategory,
                              categories: _subcategories,
                              selectedId: _subcategoryId,
                              langCode: langCode,
                              loading: _loadingSubcategories,
                              enabled: _categoryId != null &&
                                  !_loadingSubcategories,
                              onChanged: (cat) {
                                if (cat != null) {
                                  setState(() => _subcategoryId = cat.id);
                                }
                              },
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  LucideIcons.plus,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.proRegCustomCategory,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final user =
                            ref.watch(authStateProvider).currentUser;
                        return _ReadOnlyField(
                          label: l10n.proRegFullName,
                          icon: LucideIcons.user,
                          value: user?.fullName ?? '',
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final user =
                            ref.watch(authStateProvider).currentUser;
                        return _ReadOnlyField(
                          label: l10n.proRegPhone,
                          icon: LucideIcons.phone,
                          value: user?.phone ?? '',
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _LabeledSection(
                      label: l10n.proRegExperience,
                      required: true,
                      child: Row(
                        children: [
                          _ExpChip(
                            label: l10n.proRegExp0to2,
                            active: _exp == _ExpBand.e0to2,
                            onTap: () => setState(() => _exp = _ExpBand.e0to2),
                          ),
                          const SizedBox(width: 8),
                          _ExpChip(
                            label: l10n.proRegExp3to5,
                            active: _exp == _ExpBand.e3to5,
                            onTap: () => setState(() => _exp = _ExpBand.e3to5),
                          ),
                          const SizedBox(width: 8),
                          _ExpChip(
                            label: l10n.proRegExp6to10,
                            active: _exp == _ExpBand.e6to10,
                            onTap: () => setState(() => _exp = _ExpBand.e6to10),
                          ),
                          const SizedBox(width: 8),
                          _ExpChip(
                            label: l10n.proRegExp10plus,
                            active: _exp == _ExpBand.e10plus,
                            onTap: () => setState(() => _exp = _ExpBand.e10plus),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 480),
                    child: _TextField(
                      label: l10n.proRegSpecialization,
                      required: false,
                      icon: LucideIcons.star,
                      controller: _specCtrl,
                      hint: l10n.proRegSpecializationHint,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 560),
                    child: _LabeledSection(
                      label: l10n.proRegWorkLocation,
                      required: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _WorkLocationMap(hint: l10n.proRegDragToSet),
                          const SizedBox(height: 10),
                          _AddressRow(
                            address: 'Al-Mansour, Baghdad',
                            editLabel: l10n.proRegEditAddress,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 640),
                    child: _LabeledSection(
                      label: l10n.proRegBio,
                      required: false,
                      child: _BioField(
                        controller: _bioCtrl,
                        hint: l10n.proRegBioHint,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 720),
                    child: _NoticeBox(text: l10n.proRegNotice),
                  ),
                ],
              ),
            ),
            Consumer(
              builder: (context, ref, _) {
                final isLoading =
                    ref.watch(professionalRegistrationProvider).isLoading;
                return _FixedBottom(
                  label: l10n.proRegSubmit,
                  loading: isLoading,
                  onTap: isLoading ? () {} : _submit,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ─── WIDGETS ─────────────────────────────────────────────────────────────

class _ReadOnlyField extends StatelessWidget {
  final String label;
  final IconData icon;
  final String value;

  const _ReadOnlyField({
    required this.label,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return _LabeledSection(
      label: label,
      required: false,
      child: Container(
        height: 56,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.dSurface.withValues(alpha: 0.5)
              : AppColors.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: AppColors.textTertiary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                value,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  final int current;
  final int total;
  final String label;

  const _ProgressBar({
    required this.current,
    required this.total,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < total; i++) ...[
          Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsetsDirectional.only(end: i == total - 1 ? 0 : 8),
              decoration: BoxDecoration(
                color: i < current
                    ? AppColors.primary
                    : AppColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );
  }
}

class _LabeledSection extends StatelessWidget {
  final String label;
  final bool required;
  final Widget child;

  const _LabeledSection({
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

class _CategoryDropdown extends StatelessWidget {
  final String label;
  final bool required;
  final IconData icon;
  final String hint;
  final List<CategoryModel> categories;
  final int? selectedId;
  final String langCode;
  final bool loading;
  final bool enabled;
  final ValueChanged<CategoryModel?> onChanged;

  const _CategoryDropdown({
    required this.label,
    required this.required,
    required this.icon,
    required this.hint,
    required this.categories,
    required this.selectedId,
    required this.langCode,
    this.loading = false,
    this.enabled = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fillColor = isDark ? AppColors.dSurface : AppColors.surface;
    final textTertiary = AppColors.textTertiary;

    return _LabeledSection(
      label: label,
      required: required,
      child: Container(
        height: 56,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: textTertiary),
            const SizedBox(width: 10),
            Expanded(
              child: IgnorePointer(
                ignoring: !enabled || loading,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: selectedId,
                    hint: Text(
                      loading ? hint : hint,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: textTertiary,
                      ),
                    ),
                    isExpanded: true,
                    icon: loading
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: textTertiary,
                            ),
                          )
                        : Icon(
                            LucideIcons.chevronDown,
                            size: 20,
                            color: textTertiary,
                          ),
                    dropdownColor: fillColor,
                    style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
                    items: categories.map((cat) {
                      return DropdownMenuItem<int>(
                        value: cat.id,
                        child: Text(cat.name(langCode)),
                      );
                    }).toList(),
                    onChanged: enabled && !loading
                        ? (id) {
                            final cat = categories
                                .where((c) => c.id == id)
                                .firstOrNull;
                            onChanged(cat);
                          }
                        : null,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextField extends StatelessWidget {
  final String label;
  final bool required;
  final IconData icon;
  final TextEditingController controller;
  final String hint;

  const _TextField({
    required this.label,
    required this.required,
    required this.icon,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return _LabeledSection(
      label: label,
      required: required,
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
            Icon(icon, size: 18, color: AppColors.textTertiary),
            const SizedBox(width: 10),
            Expanded(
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
      ),
    );
  }
}

class _PhoneField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;

  const _PhoneField({
    required this.label,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return _LabeledSection(
      label: label,
      required: true,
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
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🇮🇶', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Text(
                  '+964',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 1,
                  height: 24,
                  color: AppColors.divider,
                ),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.phone,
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
      ),
    );
  }
}

class _ExpChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ExpChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active ? AppColors.primary : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _WorkLocationMap extends StatelessWidget {
  final String hint;

  const _WorkLocationMap({required this.hint});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 150,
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
            Center(
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ),
            Center(
              child: Transform.translate(
                offset: const Offset(0, -22),
                child: Transform.rotate(
                  angle: -0.785,
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                        bottomLeft: Radius.circular(4),
                        bottomRight: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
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
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              bottom: 10,
              start: 0,
              end: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    hint,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  final String address;
  final String editLabel;

  const _AddressRow({required this.address, required this.editLabel});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding:
          const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider, width: 1.5),
      ),
      child: Row(
        children: [
          const Icon(
            LucideIcons.mapPin,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              address,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            editLabel,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _BioField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const _BioField({required this.controller, required this.hint});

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
        maxLines: 4,
        minLines: 4,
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
  final bool loading;
  final VoidCallback onTap;

  const _FixedBottom({
    required this.label,
    this.loading = false,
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
          loading: loading,
          onPressed: loading ? null : onTap,
        ),
      ),
    );
  }
}
