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

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final TextEditingController _phoneController = TextEditingController();
  String? _phoneError;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final l10n = context.l10n;
    final phone = _phoneController.text.trim();
    if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
      setState(() => _phoneError = l10n.authErrorPhoneLength);
      return;
    }
    setState(() => _phoneError = null);
    await ref.read(authControllerProvider.notifier).requestPasswordReset(phone);
    if (!mounted) return;

    final result = ref.read(authControllerProvider);
    if (result.hasError) {
      _applyError(result.error);
      return;
    }

    context.push(
      '${AppRoutes.otp}?phone=${Uri.encodeQueryComponent(phone)}'
      '&purpose=password_reset',
    );
  }

  void _applyError(Object? error) {
    // The backend surfaces "no account with this phone" and "bad
    // format" as 422 validation errors keyed on `phone`, so show them
    // inline under the input. Everything else falls back to a snackbar.
    setState(() => _phoneError = null);

    if (error is ValidationException) {
      final phoneMsg = error.firstErrorFor('phone');
      if (phoneMsg != null) {
        setState(() => _phoneError = phoneMsg);
        return;
      }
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
            AnimatedEntrance(
              delay: const Duration(milliseconds: 0),
              child: _TopBar(
                title: l10n.authForgotTitle,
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
                          color: AppColors.accentLight,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          LucideIcons.lock,
                          size: 36,
                          color: AppColors.accent,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: Text(
                        l10n.authForgotTitle,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 200),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 300),
                        child: Text(
                          l10n.authForgotSubtitle,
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
                        label: l10n.authFieldPhone,
                        hint: l10n.authHintPhone,
                        helperText: l10n.authForgotHint,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(11),
                        ],
                        prefix: const CountryCodePrefix(),
                        errorText: _phoneError,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 360),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.base,
                  bottom: AppSpacing.xxxl,
                ),
                child: AppButton.primary(
                  label: l10n.authSendVerificationCode,
                  loading: loading,
                  onPressed: loading ? null : _onSubmit,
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
