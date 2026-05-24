import 'dart:async';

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
import '../../../l10n/l10n.dart';
import '../data/auth_repository.dart';
import '../providers/auth_provider.dart';

enum _OtpStatus { idle, error, success }

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final OtpPurpose purpose;

  const OtpScreen({
    super.key,
    this.phoneNumber = '+964 770 123 4567',
    this.purpose = OtpPurpose.registration,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 120;

  final TextEditingController _otpController = TextEditingController();
  final FocusNode _otpFocusNode = FocusNode();
  Timer? _timer;
  int _secondsRemaining = _resendSeconds;
  _OtpStatus _status = _OtpStatus.idle;

  @override
  void initState() {
    super.initState();
    _startTimer();
    _otpController.addListener(_onCodeChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // If the flow was started by the previous screen (register,
      // forgot-password, login phone mode), the controller already
      // knows the phone + purpose. Only seed from widget params when
      // the controller lost that context — e.g. after a hot restart
      // or a deep link straight into /otp.
      final controller = ref.read(authControllerProvider.notifier);
      if (controller.pendingPhone == null ||
          controller.pendingPurpose == null) {
        controller.adoptPending(
          phone: widget.phoneNumber,
          purpose: widget.purpose,
        );
      }
      _otpFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.removeListener(_onCodeChanged);
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsRemaining = _resendSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining <= 1) {
        timer.cancel();
        if (mounted) setState(() => _secondsRemaining = 0);
      } else {
        if (mounted) setState(() => _secondsRemaining--);
      }
    });
  }

  void _onCodeChanged() {
    if (_status == _OtpStatus.error) {
      setState(() => _status = _OtpStatus.idle);
    } else {
      setState(() {});
    }
    if (_otpController.text.length == _otpLength) {
      _verify();
    }
  }

  Future<void> _verify() async {
    final code = _otpController.text;
    if (code.length != _otpLength) return;

    final controller = ref.read(authControllerProvider.notifier);
    final ok = await controller.verifyOtp(code);
    if (!mounted) return;

    if (ok) {
      setState(() => _status = _OtpStatus.success);
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      // Password-reset flow stays in the wizard → new-password screen.
      // Every other flow (registration, phone_verify, login) lands on
      // home, since the session was already started by register() /
      // signInWithEmail() before the screen pushed here.
      final target = widget.purpose == OtpPurpose.passwordReset
          ? AppRoutes.resetPassword
          : AppRoutes.home;
      context.go(target);
    } else {
      setState(() => _status = _OtpStatus.error);
      _otpController.clear();

      final authResult = ref.read(authControllerProvider);
      if (authResult.hasError) {
        final error = authResult.error;
        final message = error is AppException
            ? error.message
            : (error?.toString() ?? 'Invalid code');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _resend() async {
    if (_secondsRemaining > 0) return;
    await ref.read(authControllerProvider.notifier).resendOtp();
    if (!mounted) return;

    final authResult = ref.read(authControllerProvider);
    if (authResult.hasError) {
      final error = authResult.error;
      final message = error is AppException
          ? error.message
          : (error?.toString() ?? 'Could not resend code');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _startTimer();
  }

  String _formatTimer() {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final authState = ref.watch(authControllerProvider);
    final loading = authState.isLoading;
    final filled = _otpController.text.length == _otpLength;

    String title;
    String subtitle;
    IconData icon;
    Color iconBg;
    Color iconColor;
    switch (_status) {
      case _OtpStatus.error:
        title = l10n.authIncorrectCode;
        subtitle = l10n.authIncorrectCodeSubtitle;
        icon = LucideIcons.x;
        iconBg = const Color(0xFFFEF2F2);
        iconColor = AppColors.error;
        break;
      case _OtpStatus.success:
        title = l10n.authPhoneVerified;
        subtitle = l10n.authPhoneVerifiedSubtitle;
        icon = LucideIcons.checkCircle;
        iconBg = AppColors.primaryLight;
        iconColor = AppColors.primary;
        break;
      case _OtpStatus.idle:
        title = l10n.authOtpTitle;
        subtitle = l10n.authOtpSubtitle;
        icon = LucideIcons.mail;
        iconBg = AppColors.primaryLight;
        iconColor = AppColors.primary;
    }

    final ctaLabel = _status == _OtpStatus.error
        ? l10n.authTryAgain
        : _status == _OtpStatus.success
            ? l10n.commonContinue
            : l10n.authVerify;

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
                    Expanded(
                      child: _StepIndicator(
                        totalSteps: 2,
                        progress: _status == _OtpStatus.success ? 1.0 : 0.75,
                      ),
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
                  top: AppSpacing.xxl,
                ),
                child: Column(
                  children: [
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 80),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 88,
                        height: 88,
                        decoration: BoxDecoration(
                          color: iconBg,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        alignment: Alignment.center,
                        child: Icon(icon, size: 40, color: iconColor),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 160),
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.displaySmall,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 200),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Text(
                          subtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 240),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.phoneNumber,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => context.pop(),
                            behavior: HitTestBehavior.opaque,
                            child: Text(
                              l10n.authOtpEdit,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 320),
                      child: _OtpInput(
                        controller: _otpController,
                        focusNode: _otpFocusNode,
                        length: _otpLength,
                        status: _status,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AnimatedEntrance(
                      delay: const Duration(milliseconds: 400),
                      child: _ResendRow(
                        secondsRemaining: _secondsRemaining,
                        timerText: _formatTimer(),
                        onResend: _resend,
                      ),
                    ),
                    if (_status == _OtpStatus.error) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        l10n.authInvalidCode,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.error,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            AnimatedEntrance(
              delay: const Duration(milliseconds: 480),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.xl,
                  end: AppSpacing.xl,
                  top: AppSpacing.base,
                  bottom: AppSpacing.xxxl,
                ),
                child: AppButton.primary(
                  label: ctaLabel,
                  loading: loading,
                  onPressed: !filled || loading ? null : _verify,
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

class _OtpInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final _OtpStatus status;

  const _OtpInput({
    required this.controller,
    required this.focusNode,
    required this.length,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final text = controller.text;
        return GestureDetector(
          onTap: focusNode.requestFocus,
          behavior: HitTestBehavior.opaque,
          child: Stack(
            alignment: AlignmentDirectional.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(length, (i) {
                  final hasDigit = i < text.length;
                  final digit = hasDigit ? text[i] : '';
                  final active = i == text.length && focusNode.hasFocus;
                  return Padding(
                    padding: EdgeInsetsDirectional.only(
                      end: i == length - 1 ? 0 : 10,
                    ),
                    child: _OtpBox(
                      digit: digit,
                      filled: hasDigit,
                      active: active,
                      error: status == _OtpStatus.error,
                    ),
                  );
                }),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    keyboardType: TextInputType.number,
                    maxLength: length,
                    showCursor: false,
                    enableSuggestions: false,
                    autocorrect: false,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(length),
                    ],
                    decoration: const InputDecoration(
                      counterText: '',
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OtpBox extends StatelessWidget {
  final String digit;
  final bool filled;
  final bool active;
  final bool error;

  const _OtpBox({
    required this.digit,
    required this.filled,
    required this.active,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    Color bgColor;
    if (error) {
      borderColor = AppColors.error;
      bgColor = const Color(0xFFFEF2F2);
    } else if (filled) {
      borderColor = AppColors.primary;
      bgColor = AppColors.primaryLight;
    } else if (active) {
      borderColor = AppColors.primary;
      bgColor = AppColors.surface;
    } else {
      borderColor = AppColors.divider;
      bgColor = AppColors.surface;
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: 50,
      height: 60,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: active
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation,
          child: child,
        ),
        child: Text(
          digit,
          key: ValueKey(digit),
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _ResendRow extends StatelessWidget {
  final int secondsRemaining;
  final String timerText;
  final VoidCallback onResend;

  const _ResendRow({
    required this.secondsRemaining,
    required this.timerText,
    required this.onResend,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    if (secondsRemaining > 0) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            LucideIcons.clock,
            size: 16,
            color: AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            l10n.authResendIn(timerText),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }
    return GestureDetector(
      onTap: onResend,
      behavior: HitTestBehavior.opaque,
      child: Text(
        l10n.authResendCode,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w500,
          decoration: TextDecoration.underline,
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int totalSteps;
  final double progress;

  const _StepIndicator({required this.totalSteps, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSteps, (i) {
        final segmentProgress = (progress * totalSteps - i).clamp(0.0, 1.0);
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              end: i == totalSteps - 1 ? 0 : 6,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: Stack(
                children: [
                  Container(
                    height: 4,
                    color: AppColors.divider,
                  ),
                  FractionallySizedBox(
                    widthFactor: segmentProgress,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      height: 4,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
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
