import 'package:flutter/widget_previews.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rawat/core/constants/rawat_formatters.dart';
import 'package:rawat/core/constants/spacing_tokens.dart';
import 'package:rawat/core/l10n/l10n_extensions.dart';
import 'package:rawat/core/providers/domain_providers.dart';
import 'package:rawat/core/providers/preview_fakes.dart';
import 'package:rawat/core/theme/app_colors.dart';
import 'package:rawat/core/theme/app_theme.dart';
import 'package:rawat/features/maintenance/domain/entities/asset_identity.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_enums.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_item.dart';
import 'package:rawat/features/maintenance/domain/entities/maintenance_log.dart';
import 'package:rawat/features/statistics/domain/entities/maintenance_statistics.dart';
import 'package:rawat/features/statistics/presentation/providers/statistics_providers.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final asyncStats = ref.watch(statisticsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: Text(l10n.statsTitle),
          ),
          ...asyncStats.when(
            loading: () => const <Widget>[
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              ),
            ],
            error: (err, _) => <Widget>[
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(err.toString(), textAlign: TextAlign.center),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          onPressed: () => ref.invalidate(statisticsProvider),
                          child: Text(l10n.reloadAction),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            data: (stats) => <Widget>[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                sliver: SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 760),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.statsSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.7,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _SummaryCardsSection(stats: stats),
                          const SizedBox(height: AppSpacing.md),
                          _ComplianceCard(stats: stats),
                          const SizedBox(height: AppSpacing.md),
                          _ExpenseRankingCard(stats: stats),
                          const SizedBox(height: AppSpacing.md),
                          _ForecastCard(stats: stats),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryCardsSection extends StatelessWidget {
  const _SummaryCardsSection({required this.stats});

  final MaintenanceStatistics stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final monthlyLabel = RawatFormatters.currencyIdr(
      stats.monthlyCost,
      localeName: l10n.localeName,
    );
    final yearlyLabel = RawatFormatters.currencyIdr(
      stats.yearlyCost,
      localeName: l10n.localeName,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 560;
        final cards = <Widget>[
          _MetricCard(
            icon: Icons.calendar_month_rounded,
            label: l10n.statsMonthlyExpense,
            value: monthlyLabel,
            accentColor: Theme.of(context).colorScheme.primary,
          ),
          _MetricCard(
            icon: Icons.account_balance_wallet_rounded,
            label: l10n.statsYearlyExpense,
            value: yearlyLabel,
            accentColor: Theme.of(context).colorScheme.secondary,
          ),
          _MetricCard(
            icon: Icons.task_alt_rounded,
            label: l10n.statsCompletedVsPending,
            value: l10n.statsCompletedPendingSummary(
              stats.completedCount,
              stats.pendingCount,
            ),
            accentColor: stats.pendingCount > 0
                ? AppColors.soonAmberText
                : AppColors.safeGreenText,
          ),
        ];

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              cards[0],
              const SizedBox(height: AppSpacing.sm),
              cards[1],
              const SizedBox(height: AppSpacing.sm),
              cards[2],
            ],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: cards[1]),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: cards[2]),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: accentColor),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComplianceCard extends StatelessWidget {
  const _ComplianceCard({required this.stats});

  final MaintenanceStatistics stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rate = stats.complianceRate;
    final percentText =
        stats.compliancePercent != null ? '${stats.compliancePercent}%' : '—';

    final barColor = rate == null
        ? theme.colorScheme.primary
        : (rate >= 0.8
            ? (isDark ? AppColors.safeGreenDarkText : AppColors.safeGreenText)
            : rate >= 0.5
                ? (isDark
                    ? AppColors.soonAmberDarkText
                    : AppColors.soonAmberText)
                : (isDark
                    ? AppColors.criticalRedDarkText
                    : AppColors.criticalRedText));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.verified_rounded, color: barColor, size: 20),
                Text(
                  l10n.statsComplianceTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  percentText,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: barColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (rate == null)
              Text(
                l10n.statsComplianceEmpty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: LinearProgressIndicator(
                  value: rate.clamp(0.0, 1.0),
                  minHeight: 10,
                  color: barColor,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.statsComplianceBreakdown(
                  stats.complianceOnTimeCount,
                  stats.complianceDelayedCount,
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseRankingCard extends StatelessWidget {
  const _ExpenseRankingCard({required this.stats});

  final MaintenanceStatistics stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.bar_chart_rounded,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.statsRankingTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (stats.expenseRanking.isEmpty)
              Text(
                l10n.statsRankingEmpty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              )
            else
              for (var i = 0; i < stats.expenseRanking.length; i++) ...[
                if (i > 0) const SizedBox(height: AppSpacing.sm),
                _ExpenseRankRow(rank: stats.expenseRanking[i]),
              ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseRankRow extends StatelessWidget {
  const _ExpenseRankRow({required this.rank});

  final AssetExpenseRank rank;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final costText = RawatFormatters.currencyIdr(
      rank.totalCost,
      localeName: l10n.localeName,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: 2,
          alignment: WrapAlignment.spaceBetween,
          children: [
            Text(
              '${rank.label} (${rank.sharePercent}%)',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              costText,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: LinearProgressIndicator(
            value: rank.shareFraction.clamp(0.0, 1.0),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

class _ForecastCard extends StatelessWidget {
  const _ForecastCard({required this.stats});

  final MaintenanceStatistics stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final forecastLabel = RawatFormatters.currencyIdr(
      stats.forecast30DaysCost,
      localeName: l10n.localeName,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.trending_up_rounded,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.statsForecastTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              forecastLabel,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.statsForecastHint(stats.forecastUpcomingTaskCount),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

DateTime _statsPreviewClock() => DateTime(2026, 11, 25);

Widget _buildStatsPreviewScope() {
  const sampleAsset = AssetIdentity(
    id: 'asset_car_1',
    name: 'Mobil Harian',
    category: MaintenanceCategory.vehicle,
  );
  final sampleItems = <MaintenanceItem>[
    MaintenanceItem(
      id: 'item_oli',
      name: 'Ganti Oli Mesin',
      category: MaintenanceCategory.vehicle,
      scope: MaintenanceScope.personal,
      triggerType: TriggerType.time,
      intervalValue: 90,
      unitLabel: 'hari',
      lastCompletedAt: DateTime(2026, 9, 10),
      assetId: sampleAsset.id,
    ),
    MaintenanceItem(
      id: 'item_ac',
      name: 'Cuci AC Ruang Tamu',
      category: MaintenanceCategory.homeElectronics,
      scope: MaintenanceScope.household,
      triggerType: TriggerType.time,
      intervalValue: 60,
      unitLabel: 'hari',
      lastCompletedAt: DateTime(2026, 10, 5),
    ),
  ];
  final sampleLogs = <MaintenanceLog>[
    MaintenanceLog(
      id: 'log_oli_1',
      itemId: 'item_oli',
      completedAt: DateTime(2026, 11, 10),
      previousLastCompletedAt: DateTime(2026, 8, 10),
      costAmount: 450000,
      dueAtCompletion: DateTime(2026, 11, 12),
    ),
    MaintenanceLog(
      id: 'log_ac_1',
      itemId: 'item_ac',
      completedAt: DateTime(2026, 10, 10),
      previousLastCompletedAt: DateTime(2026, 8, 1),
      costAmount: 150000,
      dueAtCompletion: DateTime(2026, 10, 5),
      wasSnoozed: true,
    ),
  ];

  return ProviderScope(
    overrides: [
      maintenanceRepositoryProvider.overrideWithValue(
        InMemoryMaintenanceRepository(
          initialItems: sampleItems,
          initialLogs: sampleLogs,
        ),
      ),
      assetRepositoryProvider.overrideWithValue(
        InMemoryAssetRepository(<AssetIdentity>[sampleAsset]),
      ),
      clockProvider.overrideWithValue(_statsPreviewClock),
    ],
    child: const StatisticsScreen(),
  );
}

@Preview(
  name: 'Statistik - Light',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Statistik - Dark',
  group: 'Screens',
  size: Size(390, 844),
  brightness: Brightness.dark,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Statistik Stress Test (320dp + 1.4x)',
  group: 'Responsive Audit',
  size: Size(320, 640),
  textScaleFactor: 1.4,
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
@Preview(
  name: 'Statistik Tablet (1024dp)',
  group: 'Responsive Audit',
  size: Size(1024, 768),
  brightness: Brightness.light,
  wrapper: rawatScreenPreviewHost,
)
Widget statisticsScreenPreview() => _buildStatsPreviewScope();
