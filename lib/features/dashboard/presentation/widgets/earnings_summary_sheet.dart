import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../earnings/domain/entities/earnings_summary.dart';

class EarningsSummarySheet extends StatelessWidget {
  const EarningsSummarySheet({
    super.key,
    required this.summary,
    required this.rating,
    required this.acceptanceRate,
  });

  final EarningsSummary summary;
  final double rating;
  final double acceptanceRate;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = summary.dailyTarget <= 0
        ? 0.0
        : (summary.todayEarnings / summary.dailyTarget).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
      decoration: BoxDecoration(
        color: (isDark ? AppColors.darkSurface : Colors.white)
            .withValues(alpha: 0.97),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(
          top: BorderSide(
            color: isDark
                ? AppColors.darkBorder
                : Colors.white.withValues(alpha: 0.8),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 28,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's earnings",
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppColors.textSecondary,
                            letterSpacing: 0.2,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppConfig.currencySymbol}${summary.todayEarnings.toStringAsFixed(0)}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.flag_rounded,
                        size: 14, color: AppColors.primaryDark),
                    const SizedBox(width: 4),
                    Text(
                      'Target ${AppConfig.currencySymbol}${summary.dailyTarget.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (summary.isDemoSample)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Demo sample data — not withdrawable income',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.border.withValues(alpha: 0.7),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _MetricTile(
                icon: Icons.two_wheeler_rounded,
                label: 'Rides',
                value: '${summary.completedRides}',
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.schedule_rounded,
                label: 'Online',
                value: _hours(summary.onlineDuration),
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.payments_outlined,
                label: 'Avg / ride',
                value:
                    '${AppConfig.currencySymbol}${summary.averagePerRide.toStringAsFixed(0)}',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _MetricTile(
                icon: Icons.star_rounded,
                label: 'Rating',
                value: rating.toStringAsFixed(2),
                accent: AppColors.secondary,
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.thumb_up_alt_outlined,
                label: 'Acceptance',
                value: '${acceptanceRate.toStringAsFixed(0)}%',
              ),
              const SizedBox(width: 8),
              _MetricTile(
                icon: Icons.bolt_rounded,
                label: 'Incentive',
                value: '${(summary.incentiveProgress * 100).round()}%',
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _hours(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes % 60;
    return '${h}h ${m}m';
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    this.accent,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkBackground.withValues(alpha: 0.65)
              : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: accent ?? AppColors.primaryDark),
            const SizedBox(height: 8),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
