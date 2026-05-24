import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';

class SubScreenHeader extends StatelessWidget {
  final String title;
  final Widget? action;

  const SubScreenHeader({super.key, required this.title, this.action});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: 6),
          SizedBox(
            width: 44,
            height: 44,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  }
                },
                child: Icon(
                  isRtl ? LucideIcons.chevronRight : LucideIcons.chevronLeft,
                  size: 24,
                  color: theme.brightness == Brightness.dark
                      ? AppColors.dTextPrimary
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (action != null) ...[
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: action,
            ),
          ],
        ],
      ),
    );
  }
}
