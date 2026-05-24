import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_input.dart';
import '../../../l10n/l10n.dart';
import '../providers/auth_provider.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onInputChanged);
    _confirmController.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onInputChanged);
    _confirmController.removeListener(_onInputChanged);
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onInputChanged() => setState(() {});

  bool get _ruleMinChars => _passwordController.text.length >= 8;
  bool get _ruleNumber =>
      RegExp(r'[0-9]').hasMatch(_passwordController.text);
  bool get _ruleSpecial =>
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-\\/\[\]~`+=;]')
          .hasMatch(_passwordController.text);
  bool get _ruleMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmController.text;

  bool get _allPassed =>
      _ruleMinChars && _ruleNumber && _ruleSpecial && _ruleMatch;

  Future<void> _onSubmit() async {
    if (!_allPassed) return;
    await ref
        .read(authControllerProvider.notifier)
        .resetPassword(_passwordController.text);
    if (!mounted) return;

    final result = ref.read(authControllerProvider);
    if (result.hasError) {
      final error = result.error;
      final message = error is AppException
          ? error.message
          : (error?.toString() ?? 'Something went wrong');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final loading = authState.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              child: _TopBar(
                title: l10n.authPasswordTopBar,
                onBack: () => context.pop(),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 80),
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          LucideIcons.shieldCheck,
                          size: 36,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: Text(
                        l10n.authResetTitle,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 200),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(
                          l10n.authResetSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 280),
                      child: AppInput(
                        label: l10n.authFieldNewPassword,
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        prefixIcon: LucideIcons.lock,
                        suffix: _EyeToggle(
                          obscured: _obscurePassword,
                          onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 360),
                      child: AppInput(
                        label: l10n.authFieldConfirmNewPassword,
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        prefixIcon: LucideIcons.lock,
                        suffix: _EyeToggle(
                          obscured: _obscureConfirm,
                          onTap: () => setState(
                              () => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 440),
                      child: Column(
                        children: [
                          _RuleRow(
                            label: l10n.authRuleMinChars,
                            passed: _ruleMinChars,
                          ),
                          _RuleRow(
                            label: l10n.authRuleNumber,
                            passed: _ruleNumber,
                          ),
                          _RuleRow(
                            label: l10n.authRuleSpecial,
                            passed: _ruleSpecial,
                          ),
                          _RuleRow(
                            label: l10n.authRuleMatch,
                            passed: _ruleMatch,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 520),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.base,
                  bottom: AppSpacing.xxxl,
                ),
                child: AppButton.primary(
                  label: l10n.authResetAction,
                  loading: loading,
                  onPressed: _allPassed && !loading ? _onSubmit : null,
                  trailingIcon: loading ? null : LucideIcons.arrowRight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  final String label;
  final bool passed;

  const _RuleRow({required this.label, required this.passed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: passed
                  ? AppColors.primaryLight
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(9),
            ),
            alignment: Alignment.center,
            child: Icon(
              passed ? LucideIcons.check : LucideIcons.circle,
              size: 12,
              color: passed ? AppColors.primary : AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: passed ? AppColors.primary : AppColors.textTertiary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _EyeToggle extends StatelessWidget {
  final bool obscured;
  final VoidCallback onTap;

  const _EyeToggle({required this.obscured, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(4),
        child: Icon(
          obscured ? LucideIcons.eye : LucideIcons.eyeOff,
          size: 20,
          color: AppColors.textTertiary,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _TopBar({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.screenPadding,
        end: AppSpacing.screenPadding,
        top: AppSpacing.base,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider, width: 1.5),
              ),
              alignment: Alignment.center,
              child: Icon(
                isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                size: 20,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 44),
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
