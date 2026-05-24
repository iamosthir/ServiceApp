import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, text }

enum AppButtonSize { large, medium }

class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool loading;
  final bool expand;
  final IconData? leadingIcon;
  final IconData? trailingIcon;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.expand = true,
    this.leadingIcon,
    this.trailingIcon,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.expand = true,
    this.leadingIcon,
    this.trailingIcon,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.expand = true,
    this.leadingIcon,
    this.trailingIcon,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.large,
    this.loading = false,
    this.expand = false,
    this.leadingIcon,
    this.trailingIcon,
  }) : variant = AppButtonVariant.text;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  double get _height =>
      widget.size == AppButtonSize.large ? 56 : 44;

  void _setPressed(bool value) {
    if (!_enabled) return;
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge;

    Widget content = _buildContent(context, labelStyle);

    final child = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeInOut,
      child: AnimatedOpacity(
        opacity: _enabled ? 1.0 : 0.5,
        duration: const Duration(milliseconds: 150),
        child: content,
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: _enabled ? widget.onPressed : null,
      child: widget.expand
          ? SizedBox(width: double.infinity, child: child)
          : child,
    );
  }

  Widget _buildContent(BuildContext context, TextStyle? labelStyle) {
    switch (widget.variant) {
      case AppButtonVariant.primary:
        return _buildFilled(context, labelStyle);
      case AppButtonVariant.secondary:
        return _buildOutlined(context, labelStyle);
      case AppButtonVariant.text:
        return _buildText(context, labelStyle);
    }
  }

  Widget _buildFilled(BuildContext context, TextStyle? labelStyle) {
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentShadow,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      alignment: Alignment.center,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xl,
      ),
      child: _innerRow(
        color: Colors.white,
        labelStyle: labelStyle?.copyWith(color: Colors.white),
      ),
    );
  }

  Widget _buildOutlined(BuildContext context, TextStyle? labelStyle) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      height: _height,
      decoration: BoxDecoration(
        color: _pressed ? AppColors.primaryLight : Colors.transparent,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: primary, width: 1.5),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xl,
      ),
      child: _innerRow(
        color: primary,
        labelStyle: labelStyle?.copyWith(color: primary),
      ),
    );
  }

  Widget _buildText(BuildContext context, TextStyle? labelStyle) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: _innerRow(
        color: primary,
        labelStyle: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: primary,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }

  Widget _innerRow({required Color color, required TextStyle? labelStyle}) {
    if (widget.loading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.leadingIcon != null) ...[
          Icon(widget.leadingIcon, size: 20, color: color),
          const SizedBox(width: AppSpacing.sm),
        ],
        Flexible(
          child: Text(
            widget.label,
            style: labelStyle,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        if (widget.trailingIcon != null) ...[
          const SizedBox(width: AppSpacing.sm),
          Icon(widget.trailingIcon, size: 20, color: color),
        ],
      ],
    );
  }
}
