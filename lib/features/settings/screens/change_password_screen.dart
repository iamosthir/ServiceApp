import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../l10n/l10n.dart';
import '../providers/settings_provider.dart';
import '../widgets/sub_screen_header.dart';

enum _PasswordStrength { none, weak, medium, strong }

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  bool _showCurrent = false;
  bool _showNew = false;
  bool _showConfirm = false;
  _PasswordStrength _strength = _PasswordStrength.none;
  bool _newFocused = false;

  @override
  void initState() {
    super.initState();
    _newCtrl.addListener(_onNewChanged);
    _newFocus.addListener(() {
      if (mounted) setState(() => _newFocused = _newFocus.hasFocus);
    });
  }

  @override
  void dispose() {
    _newCtrl.removeListener(_onNewChanged);
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _onNewChanged() {
    setState(() => _strength = _computeStrength(_newCtrl.text));
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    final current = _currentCtrl.text.trim();
    final newPw = _newCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();

    if (current.isEmpty || newPw.isEmpty || confirm.isEmpty) {
      _showSnackBar(l10n.changePasswordAllFieldsRequired);
      return;
    }
    if (newPw.length < 8) {
      _showSnackBar(l10n.changePasswordMinLength);
      return;
    }
    if (newPw != confirm) {
      _showSnackBar(l10n.changePasswordMismatch);
      return;
    }

    final success = await ref
        .read(settingsControllerProvider.notifier)
        .changePassword(currentPassword: current, newPassword: newPw);

    if (!mounted) return;

    if (success) {
      _showSnackBar(l10n.changePasswordSuccess);
      context.pop();
    } else {
      final error = ref.read(settingsControllerProvider).error;
      final msg = error is AppException
          ? error.message
          : l10n.changePasswordFailed;
      _showSnackBar(msg);
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  _PasswordStrength _computeStrength(String value) {
    if (value.isEmpty) return _PasswordStrength.none;
    int score = 0;
    if (value.length >= 8) score++;
    if (RegExp(r'\d').hasMatch(value)) score++;
    if (RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-+=]').hasMatch(value)) score++;
    if (value.length >= 12) score++;
    if (score <= 1) return _PasswordStrength.weak;
    if (score == 2) return _PasswordStrength.medium;
    return _PasswordStrength.strong;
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
            SubScreenHeader(title: l10n.changePasswordTitle),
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
                    child: _SecurityTip(text: l10n.changePasswordSecurityTip),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _PasswordField(
                      label: l10n.changePasswordCurrent,
                      hint: l10n.changePasswordCurrentHint,
                      controller: _currentCtrl,
                      obscured: !_showCurrent,
                      focused: false,
                      onToggleVisibility: () =>
                          setState(() => _showCurrent = !_showCurrent),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _PasswordField(
                      label: l10n.changePasswordNew,
                      hint: l10n.changePasswordNewHint,
                      controller: _newCtrl,
                      focusNode: _newFocus,
                      obscured: !_showNew,
                      focused: _newFocused,
                      onToggleVisibility: () =>
                          setState(() => _showNew = !_showNew),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: _PasswordField(
                      label: l10n.changePasswordConfirm,
                      hint: l10n.changePasswordConfirmHint,
                      controller: _confirmCtrl,
                      focusNode: _confirmFocus,
                      obscured: !_showConfirm,
                      focused: false,
                      onToggleVisibility: () =>
                          setState(() => _showConfirm = !_showConfirm),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _StrengthIndicator(strength: _strength),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: Consumer(
                      builder: (context, ref, _) {
                        final isLoading =
                            ref.watch(settingsControllerProvider).isLoading;
                        return AppButton.primary(
                          label: l10n.changePasswordCta,
                          onPressed: isLoading ? null : _submit,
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

class _SecurityTip extends StatelessWidget {
  final String text;

  const _SecurityTip({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.base),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsetsDirectional.only(top: 1),
            child: Icon(
              LucideIcons.shield,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.primaryDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final bool obscured;
  final bool focused;
  final VoidCallback onToggleVisibility;

  const _PasswordField({
    required this.label,
    required this.hint,
    required this.controller,
    this.focusNode,
    required this.obscured,
    required this.focused,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final iconColor = focused ? AppColors.primary : AppColors.textTertiary;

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
        Container(
          height: 56,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.dSurface : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: focused ? AppColors.primary : AppColors.divider,
              width: focused ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(LucideIcons.lock, size: 20, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  obscureText: obscured,
                  style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: hint,
                    hintStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onToggleVisibility,
                child: Icon(
                  obscured ? LucideIcons.eyeOff : LucideIcons.eye,
                  size: 20,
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

class _StrengthIndicator extends StatelessWidget {
  final _PasswordStrength strength;

  const _StrengthIndicator({required this.strength});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final levels = _levels();
    final (label, labelColor) = _labelFor(l10n);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List<Widget>.generate(4, (i) {
            return Expanded(
              child: Container(
                margin: EdgeInsetsDirectional.only(end: i == 3 ? 0 : 6),
                height: 4,
                decoration: BoxDecoration(
                  color: levels[i],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: labelColor,
          ),
        ),
      ],
    );
  }

  List<Color> _levels() {
    switch (strength) {
      case _PasswordStrength.none:
        return [
          AppColors.divider,
          AppColors.divider,
          AppColors.divider,
          AppColors.divider,
        ];
      case _PasswordStrength.weak:
        return [
          AppColors.error,
          AppColors.divider,
          AppColors.divider,
          AppColors.divider,
        ];
      case _PasswordStrength.medium:
        return [
          AppColors.success,
          AppColors.success,
          AppColors.warning,
          AppColors.divider,
        ];
      case _PasswordStrength.strong:
        return [
          AppColors.success,
          AppColors.success,
          AppColors.success,
          AppColors.success,
        ];
    }
  }

  (String, Color) _labelFor(AppLocalizations l10n) {
    switch (strength) {
      case _PasswordStrength.none:
        return ('', AppColors.textTertiary);
      case _PasswordStrength.weak:
        return (l10n.passwordStrengthWeak, AppColors.error);
      case _PasswordStrength.medium:
        return (l10n.passwordStrengthMedium, AppColors.warning);
      case _PasswordStrength.strong:
        return (l10n.passwordStrengthStrong, AppColors.success);
    }
  }
}
