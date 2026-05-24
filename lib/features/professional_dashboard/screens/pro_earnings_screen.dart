import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/animated_entrance.dart';
import '../../../l10n/l10n.dart';
import '../../settings/widgets/sub_screen_header.dart';

enum _Period { week, month, year }

class ProEarningsScreen extends StatefulWidget {
  const ProEarningsScreen({super.key});

  @override
  State<ProEarningsScreen> createState() => _ProEarningsScreenState();
}

class _ProEarningsScreenState extends State<ProEarningsScreen> {
  _Period _period = _Period.month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SubScreenHeader(title: l10n.earningsTitle),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  AppSpacing.lg,
                ),
                children: [
                  AnimatedEntrance(
                    delay: Duration.zero,
                    child: _EarningsHero(l10n: l10n),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 80),
                    child: _PeriodSelector(
                      current: _period,
                      onChange: (p) => setState(() => _period = p),
                      l10n: l10n,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 160),
                    child: _Chart(title: l10n.earningsWeeklyBreakdown),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 240),
                    child: Text(
                      l10n.earningsRecentTransactions,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 320),
                    child: _TxRow(
                      title: 'Engine Repair — Omar',
                      meta: l10n.earningsCommissionLabel('Apr 13', '7,500'),
                      amount: '+67,500',
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedEntrance(
                    delay: const Duration(milliseconds: 400),
                    child: _TxRow(
                      title: 'AC Repair — Karim',
                      meta: l10n.earningsCommissionLabel('Apr 10', '9,500'),
                      amount: '+85,500',
                    ),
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

class _EarningsHero extends StatelessWidget {
  final AppLocalizations l10n;

  const _EarningsHero({required this.l10n});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.earningsTotalLabel,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            '845,000',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              color: Colors.white,
            ),
          ),
          Text(
            l10n.earningsIqd,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.15),
          ),
          const SizedBox(height: AppSpacing.base),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _HeroStat(value: '12', label: l10n.earningsStatOrders),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.15),
              ),
              _HeroStat(value: '84,500', label: l10n.earningsStatCommission),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withValues(alpha: 0.15),
              ),
              _HeroStat(value: '10%', label: l10n.earningsStatRate),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String value;
  final String label;

  const _HeroStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  final _Period current;
  final ValueChanged<_Period> onChange;
  final AppLocalizations l10n;

  const _PeriodSelector({
    required this.current,
    required this.onChange,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _tab(_Period.week, l10n.earningsPeriodWeek),
          _tab(_Period.month, l10n.earningsPeriodMonth),
          _tab(_Period.year, l10n.earningsPeriodYear),
        ],
      ),
    );
  }

  Widget _tab(_Period p, String label) {
    final active = p == current;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChange(p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsetsDirectional.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? Colors.white : AppColors.textTertiary,
            ),
          ),
        ),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  final String title;

  const _Chart({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.base),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(
                  width: 28,
                  height: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '200K',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 9,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '100K',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 9,
                          color: AppColors.textTertiary,
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                const Expanded(
                  child: _ChartBars(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartBars extends StatelessWidget {
  const _ChartBars();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _bar(0.6, 'W1', false, 0.6),
        _gap(),
        _bar(0.85, 'W2', false, 0.8),
        _gap(),
        _bar(0.45, 'W3', false, 0.5),
        _gap(),
        _bar(1.0, 'W4', true, 1.0, value: '280K'),
      ],
    );
  }

  Widget _bar(double frac, String label, bool highlight, double opacity,
      {String? value}) {
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fullHeight = 120.0;
          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (value != null)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              const SizedBox(height: 2),
              Container(
                width: double.infinity,
                height: fullHeight * frac,
                decoration: BoxDecoration(
                  color: (highlight ? AppColors.accent : AppColors.primary)
                      .withValues(alpha: opacity),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(8),
                    bottomLeft: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                  color: highlight ? AppColors.accent : AppColors.textTertiary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _gap() => const SizedBox(width: 8);
}

class _TxRow extends StatelessWidget {
  final String title;
  final String meta;
  final String amount;

  const _TxRow({
    required this.title,
    required this.meta,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.dSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 12,
            offset: Offset(0, 2),
          ),
        ],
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
              LucideIcons.dollarSign,
              size: 18,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
