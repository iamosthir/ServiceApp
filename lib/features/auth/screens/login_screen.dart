import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

enum _LoginMode { phone, email }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const String _kRememberMe = 'login_remember_me';
  static const String _kSavedMode = 'login_saved_mode';
  static const String _kSavedPhone = 'login_saved_phone';
  static const String _kSavedEmail = 'login_saved_email';

  _LoginMode _mode = _LoginMode.phone;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();

  String? _phoneError;
  String? _emailError;
  String? _passwordError;

  @override
  void initState() {
    super.initState();
    _loadRemembered();
  }

  Future<void> _loadRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    final remembered = prefs.getBool(_kRememberMe) ?? false;
    if (!remembered) return;
    final savedMode = prefs.getString(_kSavedMode);
    final savedPhone = prefs.getString(_kSavedPhone) ?? '';
    final savedEmail = prefs.getString(_kSavedEmail) ?? '';
    if (!mounted) return;
    setState(() {
      _rememberMe = true;
      _mode = savedMode == 'email' ? _LoginMode.email : _LoginMode.phone;
      _phoneController.text = savedPhone;
      _emailController.text = savedEmail;
    });
  }

  Future<void> _saveRemembered() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool(_kRememberMe, true);
      await prefs.setString(
          _kSavedMode, _mode == _LoginMode.email ? 'email' : 'phone');
      await prefs.setString(_kSavedPhone, _phoneController.text.trim());
      await prefs.setString(_kSavedEmail, _emailController.text.trim());
    } else {
      await prefs.remove(_kRememberMe);
      await prefs.remove(_kSavedMode);
      await prefs.remove(_kSavedPhone);
      await prefs.remove(_kSavedEmail);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    final l10n = context.l10n;
    final controller = ref.read(authControllerProvider.notifier);

    final password = _passwordController.text;
    final bool isPhone = _mode == _LoginMode.phone;

    if (isPhone) {
      final phone = _phoneController.text.trim();
      if (phone.replaceAll(RegExp(r'\D'), '').length < 10) {
        setState(() => _phoneError = l10n.authErrorPhoneLength);
        return;
      }
      setState(() {
        _phoneError = null;
        _passwordError =
            password.length >= 8 ? null : l10n.authErrorPasswordShort;
      });
      if (password.length < 8) return;

      final outcome = await controller.signInWithEmail(phone, password);
      if (!mounted) return;

      if (outcome == null) {
        final authResult = ref.read(authControllerProvider);
        _applyError(authResult.error, phoneField: true);
        return;
      }

      if (outcome == LoginOutcome.phoneVerificationRequired) {
        final pendingPhone = controller.pendingPhone ?? '';
        context.push(
          '${AppRoutes.otp}?phone=${Uri.encodeQueryComponent(pendingPhone)}'
          '&purpose=phone_verify',
        );
        return;
      }

      _saveRemembered();
      context.go(AppRoutes.home);
    } else {
      final email = _emailController.text.trim();
      final emailValid = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email);

      setState(() {
        _emailError = emailValid ? null : l10n.authErrorInvalidEmail;
        _passwordError =
            password.length >= 8 ? null : l10n.authErrorPasswordShort;
      });

      if (!emailValid || password.length < 8) return;
      final outcome = await controller.signInWithEmail(email, password);
      if (!mounted) return;

      if (outcome == null) {
        final authResult = ref.read(authControllerProvider);
        _applyError(authResult.error, phoneField: false);
        return;
      }

      if (outcome == LoginOutcome.phoneVerificationRequired) {
        final pendingPhone = controller.pendingPhone ?? '';
        context.push(
          '${AppRoutes.otp}?phone=${Uri.encodeQueryComponent(pendingPhone)}'
          '&purpose=phone_verify',
        );
        return;
      }

      _saveRemembered();
      context.go(AppRoutes.home);
    }
  }

  void _applyError(Object? error, {required bool phoneField}) {
    // Map a failed auth call to per-field errors where possible, and
    // fall back to a snackbar so the user always sees something.
    setState(() {
      _phoneError = null;
      _emailError = null;
      _passwordError = null;
    });

    if (error is ValidationException) {
      final phoneMsg = error.firstErrorFor('phone');
      final loginMsg = error.firstErrorFor('login') ?? error.firstErrorFor('email');
      final passMsg = error.firstErrorFor('password');
      setState(() {
        if (phoneField) {
          _phoneError = phoneMsg ?? loginMsg;
        } else {
          _emailError = loginMsg ?? phoneMsg;
          _passwordError = passMsg;
        }
      });
      if (phoneField && _phoneError != null) return;
      if (!phoneField && (_emailError != null || _passwordError != null)) return;
    }

    if (error is UnauthorizedException && !phoneField) {
      setState(() => _passwordError = error.message);
      return;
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
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.xl,
            end: AppSpacing.xl,
            top: AppSpacing.lg,
            bottom: AppSpacing.huge,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AnimatedEntrance(
                delay: const Duration(milliseconds: 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Logo(),
                    _SkipButton(
                      label: l10n.commonSkip,
                      onTap: () => context.go(AppRoutes.home),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 80),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.authWelcomeBack,
                      style: theme.textTheme.displayMedium
                          ?.copyWith(fontSize: 28, height: 1.3),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.authSignInSubtitle,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 160),
                child: _ModeTabs(
                  mode: _mode,
                  onChanged: (next) {
                    FocusScope.of(context).unfocus();
                    setState(() {
                      _mode = next;
                      _phoneError = null;
                      _emailError = null;
                      _passwordError = null;
                    });
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              if (_mode == _LoginMode.phone) ...[
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 240),
                  child: AppInput(
                    label: l10n.authFieldPhone,
                    hint: l10n.authHintPhone,
                    controller: _phoneController,
                    focusNode: _phoneFocusNode,
                    keyboardType: TextInputType.phone,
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
                    label: l10n.authFieldPassword,
                    hint: l10n.authHintPassword,
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    obscureText: _obscurePassword,
                    prefixIcon: LucideIcons.lock,
                    suffix: _EyeButton(
                      obscured: _obscurePassword,
                      onTap: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    errorText: _passwordError,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 360),
                  child: Row(
                    children: [
                      _RememberMeCheckbox(
                        value: _rememberMe,
                        label: l10n.authRememberMe,
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? false),
                      ),
                      const Spacer(),
                      AppButton.text(
                        label: l10n.authForgotPassword,
                        onPressed: () =>
                            context.push(AppRoutes.forgotPassword),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 240),
                  child: AppInput(
                    label: l10n.authFieldEmail,
                    hint: l10n.authHintEmail,
                    controller: _emailController,
                    focusNode: _emailFocusNode,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: LucideIcons.mail,
                    errorText: _emailError,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 320),
                  child: AppInput(
                    label: l10n.authFieldPassword,
                    hint: l10n.authHintPassword,
                    controller: _passwordController,
                    focusNode: _passwordFocusNode,
                    obscureText: _obscurePassword,
                    prefixIcon: LucideIcons.lock,
                    suffix: _EyeButton(
                      obscured: _obscurePassword,
                      onTap: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                    errorText: _passwordError,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                AnimatedEntrance(
                  delay: const Duration(milliseconds: 360),
                  child: Row(
                    children: [
                      _RememberMeCheckbox(
                        value: _rememberMe,
                        label: l10n.authRememberMe,
                        onChanged: (v) =>
                            setState(() => _rememberMe = v ?? false),
                      ),
                      const Spacer(),
                      AppButton.text(
                        label: l10n.authForgotPassword,
                        onPressed: () =>
                            context.push(AppRoutes.forgotPassword),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 400),
                child: AppButton.primary(
                  label: l10n.authSignIn,
                  loading: loading,
                  onPressed: loading ? null : _onSubmit,
                  trailingIcon: loading ? null : LucideIcons.arrowRight,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              AnimatedEntrance(
                delay: const Duration(milliseconds: 480),
                child: _BottomLink(
                  prefix: l10n.authNoAccount,
                  actionLabel: l10n.authSignUp,
                  onAction: () => context.push(AppRoutes.register),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryDark,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: const Icon(
            LucideIcons.wrench,
            size: 22,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          l10n.appName,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: AppColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

class _ModeTabs extends StatelessWidget {
  final _LoginMode mode;
  final ValueChanged<_LoginMode> onChanged;

  const _ModeTabs({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeTab(
              label: context.l10n.authTabPhone,
              icon: LucideIcons.smartphone,
              active: mode == _LoginMode.phone,
              onTap: () => onChanged(_LoginMode.phone),
            ),
          ),
          Expanded(
            child: _ModeTab(
              label: context.l10n.authTabEmail,
              icon: LucideIcons.mail,
              active: mode == _LoginMode.email,
              onTap: () => onChanged(_LoginMode.email),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        height: 44,
        decoration: BoxDecoration(
          color: active ? AppColors.primaryDark : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.primaryDark.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: active ? Colors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EyeButton extends StatelessWidget {
  final bool obscured;
  final VoidCallback onTap;

  const _EyeButton({required this.obscured, required this.onTap});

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

class _SkipButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _SkipButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 36,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.divider, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 16,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomLink extends StatelessWidget {
  final String prefix;
  final String actionLabel;
  final VoidCallback onAction;

  const _BottomLink({
    required this.prefix,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          prefix,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Text(
            actionLabel,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _RememberMeCheckbox extends StatelessWidget {
  final bool value;
  final String label;
  final ValueChanged<bool?> onChanged;

  const _RememberMeCheckbox({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: Checkbox(
              value: value,
              onChanged: onChanged,
              activeColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              side: const BorderSide(color: AppColors.divider, width: 1.5),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
          ),
        ],
      ),
    );
  }
}
