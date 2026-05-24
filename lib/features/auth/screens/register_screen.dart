import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../widgets/country_code_prefix.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String? _nameError;
  String? _phoneError;
  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  bool _validate() {
    final l10n = context.l10n;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    setState(() {
      _nameError = name.isEmpty ? l10n.authErrorRequired : null;
      _phoneError = phone.replaceAll(RegExp(r'\D'), '').length < 10
          ? l10n.authErrorPhoneLength
          : null;
      _emailError = email.isEmpty ||
              RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)
          ? null
          : l10n.authErrorInvalidEmail;
      _passwordError =
          password.length >= 8 ? null : l10n.authErrorPasswordShort;
      _confirmError =
          confirm == password ? null : l10n.authErrorPasswordMismatch;
    });

    return _nameError == null &&
        _phoneError == null &&
        _emailError == null &&
        _passwordError == null &&
        _confirmError == null;
  }

  Future<void> _onSubmit() async {
    if (!_validate()) return;
    final controller = ref.read(authControllerProvider.notifier);
    final phone = _phoneController.text.trim();
    await controller.register(
      fullName: _nameController.text.trim(),
      phone: phone,
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      password: _passwordController.text,
    );
    if (!mounted) return;
    final result = ref.read(authControllerProvider);
    if (result.hasError) {
      _applyError(result.error);
      return;
    }
    context
        .push('${AppRoutes.otp}?phone=${Uri.encodeQueryComponent(phone)}'
            '&purpose=registration');
  }

  void _applyError(Object? error) {
    // Map validation failures back to per-field errors so the user
    // sees them under the offending inputs; fall back to a snackbar
    // for anything else (network, timeout, 5xx, etc.).
    setState(() {
      _nameError = null;
      _phoneError = null;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });

    if (error is ValidationException) {
      setState(() {
        _nameError = error.firstErrorFor('full_name');
        _phoneError = error.firstErrorFor('phone');
        _emailError = error.firstErrorFor('email');
        _passwordError = error.firstErrorFor('password');
        _confirmError = error.firstErrorFor('password_confirmation');
      });
      final mapped = _nameError != null ||
          _phoneError != null ||
          _emailError != null ||
          _passwordError != null ||
          _confirmError != null;
      if (mapped) return;
    }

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
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.screenPadding,
                end: AppSpacing.screenPadding,
                top: AppSpacing.base,
              ),
              child: AnimatedEntrance(
                delay: const Duration(milliseconds: 0),
                child: Row(
                  children: [
                    _BackButton(onTap: () => context.pop()),
                    const SizedBox(width: AppSpacing.md),
                    const Expanded(
                      child: _StepIndicator(totalSteps: 2, currentStep: 1),
                    ),
                    const SizedBox(width: 44),
                  ],
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.xl,
                  bottom: AppSpacing.base,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 80),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.authCreateAccount,
                            style: theme.textTheme.displaySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.authRegisterSubtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: AppInput(
                        label: l10n.authFieldFullName,
                        hint: l10n.authHintFullName,
                        controller: _nameController,
                        prefixIcon: LucideIcons.user,
                        textInputAction: TextInputAction.next,
                        errorText: _nameError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 240),
                      child: AppInput(
                        label: l10n.authFieldPhone,
                        hint: l10n.authHintPhone,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        prefix: const CountryCodePrefix(),
                        errorText: _phoneError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 320),
                      child: AppInput(
                        label: l10n.authFieldEmail,
                        helperText: l10n.commonOptional,
                        hint: l10n.authHintEmail,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        prefixIcon: LucideIcons.mail,
                        errorText: _emailError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 400),
                      child: AppInput(
                        label: l10n.authFieldPassword,
                        hint: l10n.authHintPassword,
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.next,
                        prefixIcon: LucideIcons.lock,
                        suffix: _EyeToggle(
                          obscured: _obscurePassword,
                          onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                        errorText: _passwordError,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 480),
                      child: AppInput(
                        label: l10n.authFieldConfirmPassword,
                        hint: l10n.authHintConfirmPassword,
                        controller: _confirmController,
                        obscureText: _obscureConfirm,
                        textInputAction: TextInputAction.done,
                        prefixIcon: LucideIcons.lock,
                        suffix: _EyeToggle(
                          obscured: _obscureConfirm,
                          onTap: () => setState(
                              () => _obscureConfirm = !_obscureConfirm),
                        ),
                        errorText: _confirmError,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 560),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.base,
                  bottom: AppSpacing.xxxl,
                ),
                child: Column(
                  children: [
                    AppButton.primary(
                      label: l10n.commonContinue,
                      loading: loading,
                      onPressed: loading ? null : _onSubmit,
                      trailingIcon: loading ? null : LucideIcons.arrowRight,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.authTerms,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textTertiary,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.base),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.authHaveAccount,
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => context.go(AppRoutes.login),
                          behavior: HitTestBehavior.opaque,
                          child: Text(
                            l10n.authSignIn,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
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
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int totalSteps;
  final int currentStep;

  const _StepIndicator({required this.totalSteps, required this.currentStep});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final filled = i < currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              end: i == totalSteps - 1 ? 0 : 6,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOut,
              height: 4,
              decoration: BoxDecoration(
                color: filled ? AppColors.primary : AppColors.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        );
      }),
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
