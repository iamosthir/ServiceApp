import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class CountryCodePrefix extends StatelessWidget {
  final String code;

  const CountryCodePrefix({super.key, this.code = '+964'});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const _IraqFlag(),
        const SizedBox(width: 4),
        Text(
          code,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Container(
          width: 1,
          height: 24,
          color: AppColors.divider,
        ),
      ],
    );
  }
}

class _IraqFlag extends StatelessWidget {
  const _IraqFlag();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: const SizedBox(
        width: 20,
        height: 14,
        child: Column(
          children: [
            Expanded(child: ColoredBox(color: Color(0xFFCE1126))),
            Expanded(child: ColoredBox(color: Colors.white)),
            Expanded(child: ColoredBox(color: Colors.black)),
          ],
        ),
      ),
    );
  }
}
