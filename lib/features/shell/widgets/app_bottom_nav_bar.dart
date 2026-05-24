import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/l10n.dart';
import '../../chat/providers/chat_provider.dart';
import '../main_shell.dart';

class AppNavTab {
  final IconData icon;
  final String Function(AppLocalizations l10n) label;
  final int badgeCount;

  const AppNavTab({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });

  AppNavTab copyWith({int? badgeCount}) => AppNavTab(
        icon: icon,
        label: label,
        badgeCount: badgeCount ?? this.badgeCount,
      );
}

final List<AppNavTab> kAppNavTabs = <AppNavTab>[
  AppNavTab(icon: LucideIcons.home, label: _navHomeLabel),
  AppNavTab(icon: LucideIcons.layoutGrid, label: _navCategoriesLabel),
  AppNavTab(icon: LucideIcons.messageCircle, label: _navChatLabel),
  AppNavTab(icon: LucideIcons.shoppingBag, label: _navMarketplaceLabel),
  AppNavTab(icon: LucideIcons.settings, label: _navSettingsLabel),
];

String _navHomeLabel(AppLocalizations l) => l.navHome;
String _navCategoriesLabel(AppLocalizations l) => l.navCategories;
String _navChatLabel(AppLocalizations l) => l.navChat;
String _navMarketplaceLabel(AppLocalizations l) => l.navMarketplace;
String _navSettingsLabel(AppLocalizations l) => l.navSettings;

class AppBottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.dSurface : AppColors.surface;
    final border = isDark ? AppColors.dDivider : AppColors.divider;

    final chatUnread = ref.watch(unreadConversationsCountProvider);

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          border: Border(
            top: BorderSide(color: border, width: 1),
          ),
        ),
        child: SizedBox(
          height: 72,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: Row(
              children: [
                for (var i = 0; i < kAppNavTabs.length; i++)
                  Expanded(
                    child: _NavItem(
                      key: ValueKey('nav_$i'),
                      tab: i == MainShellBranches.chat
                          ? kAppNavTabs[i].copyWith(badgeCount: chatUnread)
                          : kAppNavTabs[i],
                      active: i == currentIndex,
                      onTap: () => onTap(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final AppNavTab tab;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    super.key,
    required this.tab,
    required this.active,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounce;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _bounce = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.9),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.9, end: 1.0)
            .chain(CurveTween(curve: Curves.elasticOut)),
        weight: 70,
      ),
    ]).animate(_bounceController);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounceController.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor =
        isDark ? AppColors.dPrimary : AppColors.primary;
    final inactiveColor =
        isDark ? AppColors.dTextTertiary : AppColors.textTertiary;
    final pillBg =
        isDark ? AppColors.dPrimaryLight : AppColors.primaryLight;
    final badgeBorder =
        isDark ? AppColors.dSurface : AppColors.surface;

    return GestureDetector(
      onTap: _handleTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              ScaleTransition(
                scale: _bounce,
                child: Material(
                  color: Colors.transparent,
                  child: InkResponse(
                    onTap: _handleTap,
                    containedInkWell: true,
                    highlightShape: BoxShape.rectangle,
                    customBorder: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    splashColor: activeColor.withValues(alpha: 0.15),
                    highlightColor: Colors.transparent,
                    child: Container(
                      width: 44,
                      height: 36,
                      decoration: BoxDecoration(
                        color: widget.active ? pillBg : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        widget.tab.icon,
                        size: 22,
                        color: widget.active ? activeColor : inactiveColor,
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.tab.badgeCount > 0)
                PositionedDirectional(
                  top: -2,
                  end: 2,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: badgeBorder, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.tab.badgeCount > 9
                          ? '9+'
                          : widget.tab.badgeCount.toString(),
                      style: const TextStyle(
                        fontFamily: 'Poppins',
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        height: 1.0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 11,
              fontWeight: widget.active ? FontWeight.w600 : FontWeight.w400,
              color: widget.active ? activeColor : inactiveColor,
            ),
            child: Text(widget.tab.label(l10n)),
          ),
        ],
      ),
    );
  }
}
