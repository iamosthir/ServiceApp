import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/auth/auth_state.dart';
import '../../../core/config/api_config.dart';
import '../../../core/providers/app_settings_provider.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../core/widgets/app_network_image.dart';
import '../../../l10n/l10n.dart';
import '../providers/settings_provider.dart';
import '../widgets/logout_bottom_sheet.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final user = ref.watch(authStateProvider).currentUser;
    final settingsCtrl = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
          children: [
            // Title drops in from above.
            AnimatedEntrance(
              delay: Duration.zero,
              duration: const Duration(milliseconds: 550),
              beginOffset: const Offset(0, -0.45),
              curve: Curves.easeOutCubic,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: Text(
                  l10n.settingsTitle,
                  style: theme.textTheme.displayMedium,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            // Profile card pops in with overshoot.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 140),
              duration: const Duration(milliseconds: 600),
              beginOffset: Offset.zero,
              beginScale: 0.85,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _ProfileCard(
                  name: user?.fullName ?? '',
                  phone: user?.phone ?? '',
                  email: user?.email ?? '',
                  avatarUrl: ApiConfig.imageUrl(user?.avatarUrl),
                  onTap: () => context.push(AppRoutes.profileDetail),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Pro CTA / notice slides in from end edge.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 260),
              duration: const Duration(milliseconds: 600),
              beginOffset: const Offset(0.3, 0),
              beginScale: 0.9,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: user?.isProfessional == true
                    ? user!.isPending
                        ? _PendingApplicationNotice(
                            text: l10n.settingsApplicationPending,
                          )
                        : _ProProfileLink(
                            label: l10n.settingsProProfile,
                            onTap: () =>
                                context.push(AppRoutes.proProfile),
                          )
                    : _ApplyProfessionalButton(
                        label: l10n.settingsApplyProfessional,
                        onTap: () =>
                            context.push(AppRoutes.professionalRegistration),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            // Preferences card slides from start edge with pop.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 380),
              duration: const Duration(milliseconds: 650),
              beginOffset: const Offset(-0.4, 0),
              beginScale: 0.88,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _RoundedCard(
                  child: Column(
                    children: [
                      // Dark mode toggle temporarily disabled — re-enable after
                      // dark theme issues are fixed.
                      // _ThemeRow(
                      //   isDark: settings.isDark,
                      //   onToggle: () => settingsCtrl.toggleTheme(),
                      // ),
                      // const _RowDivider(),
                      _LanguageRow(
                        isArabic: settings.isArabic,
                        onSelectEn: () {
                          if (settings.isArabic) {
                            settingsCtrl.setLocale('en');
                          }
                        },
                        onSelectAr: () {
                          if (!settings.isArabic) {
                            settingsCtrl.setLocale('ar');
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            // Menu card slides from end edge with pop.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 500),
              duration: const Duration(milliseconds: 650),
              beginOffset: const Offset(0.4, 0),
              beginScale: 0.88,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _RoundedCard(
                  child: Column(
                    children: [
                      _MenuRow(
                        icon: LucideIcons.lock,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsChangePassword,
                        onTap: () => context.push(AppRoutes.changePassword),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.store,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsStoreList,
                        onTap: () => context.push(AppRoutes.myStores),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.sparkles,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsSkillShowcase,
                        onTap: () => context.push(AppRoutes.mySkillShowcases),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.heart,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsMyFavorites,
                        onTap: () => context.push(AppRoutes.favorites),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.clipboardList,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsMyOrders,
                        onTap: () => context.push(AppRoutes.myOrders),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.headphones,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsSupport,
                        onTap: () => context.push(AppRoutes.support),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.ban,
                        iconBg: const Color(0xFFFEE2E2),
                        iconColor: AppColors.error,
                        label: l10n.settingsBlockedUsers,
                        onTap: () => context.push(AppRoutes.blockedUsers),
                      ),
                      const _RowDivider(),
                      _MenuRow(
                        icon: LucideIcons.info,
                        iconBg: AppColors.primaryLight,
                        iconColor: AppColors.primary,
                        label: l10n.settingsAbout,
                        onTap: () => context.push(AppRoutes.about),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.base),
            // Logout button rises gently with a pop.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 620),
              duration: const Duration(milliseconds: 600),
              beginOffset: const Offset(0, 0.2),
              beginScale: 0.85,
              curve: Curves.easeOutCubic,
              scaleCurve: Curves.easeOutBack,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: _LogoutButton(
                  label: l10n.settingsLogout,
                  onTap: () => showLogoutBottomSheet(context),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            // Version label fades in last.
            AnimatedEntrance(
              delay: const Duration(milliseconds: 740),
              duration: const Duration(milliseconds: 500),
              beginOffset: const Offset(0, 0.15),
              curve: Curves.easeOutCubic,
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                child: Center(
                  child: Text(
                    l10n.settingsAppNameVersion('1.0.0'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final String name;
  final String phone;
  final String email;
  final String avatarUrl;
  final VoidCallback onTap;

  const _ProfileCard({
    required this.name,
    required this.phone,
    required this.email,
    this.avatarUrl = '',
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return _RoundedCard(
      radius: 24,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(AppSpacing.lg),
          child: Row(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: avatarUrl.isEmpty
                          ? const LinearGradient(
                              begin: AlignmentDirectional.topStart,
                              end: AlignmentDirectional.bottomEnd,
                              colors: [AppColors.primary, AppColors.primaryDark],
                            )
                          : null,
                      image: avatarUrl.isNotEmpty
                          ? DecorationImage(
                              image: AppCachedImageProvider(avatarUrl),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: avatarUrl.isEmpty
                        ? Text(
                            _initials(name),
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          )
                        : null,
                  ),
                  PositionedDirectional(
                    bottom: -2,
                    end: -2,
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? AppColors.dSurface
                              : AppColors.surface,
                          width: 2.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        LucideIcons.camera,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: AppSpacing.base),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      phone,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      email,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
                size: 24,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first.characters.first.toUpperCase();
    return (parts.first.characters.first + parts.last.characters.first)
        .toUpperCase();
  }
}

class _ThemeRow extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const _ThemeRow({required this.isDark, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Icon(
              isDark ? LucideIcons.moon : LucideIcons.sun,
              size: 20,
              color: const Color(0xFFF59E0B),
            ),
          ),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsDarkMode,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  isDark ? l10n.settingsDarkModeOn : l10n.settingsDarkModeOff,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          _CustomToggle(value: isDark, onChanged: (_) => onToggle()),
        ],
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  final bool isArabic;
  final VoidCallback onSelectEn;
  final VoidCallback onSelectAr;

  const _LanguageRow({
    required this.isArabic,
    required this.onSelectEn,
    required this.onSelectAr,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Icon(
              LucideIcons.globe,
              size: 20,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsLanguage,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  isArabic
                      ? l10n.settingsLanguageArabic
                      : l10n.settingsLanguageEnglish,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          _LangPill(
            label: l10n.settingsLangCodeEn,
            active: !isArabic,
            onTap: onSelectEn,
          ),
          const SizedBox(width: 6),
          _LangPill(
            label: l10n.settingsLangCodeAr,
            active: isArabic,
            onTap: onSelectAr,
          ),
        ],
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _LangPill({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? AppColors.primary : AppColors.divider,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _CustomToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _CustomToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? AppColors.primary : AppColors.divider,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment:
              value ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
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

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _MenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.base,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: AppSpacing.md + 2),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 24,
              color: AppColors.textTertiary,
            ),
          ],
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _LogoutButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: AppColors.error.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(24),
        ),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(LucideIcons.logOut, size: 20, color: AppColors.error),
            const SizedBox(width: AppSpacing.sm + 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingApplicationNotice extends StatelessWidget {
  final String text;

  const _PendingApplicationNotice({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.base,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.accent.withValues(alpha: 0.1)
            : AppColors.accentLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.25),
          width: 1.5,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 2),
            child: Icon(
              LucideIcons.clock,
              size: 18,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? AppColors.accent : const Color(0xFF9A5A20),
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyProfessionalButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ApplyProfessionalButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.briefcase,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            Icon(
              isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 20,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProProfileLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ProProfileLink({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.base,
        ),
        decoration: BoxDecoration(
          color: isDark ? AppColors.dSurface : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.accent.withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: const Icon(
                LucideIcons.briefcase,
                size: 18,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ),
            Icon(
              isRtl ? LucideIcons.chevronLeft : LucideIcons.chevronRight,
              size: 20,
              color: AppColors.accent.withValues(alpha: 0.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundedCard extends StatelessWidget {
  final Widget child;
  final double radius;

  const _RoundedCard({required this.child, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.dSurface : AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shadowColor: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F000000),
              blurRadius: 12,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      height: 1,
      color: isDark ? AppColors.dDivider : AppColors.divider,
    );
  }
}
