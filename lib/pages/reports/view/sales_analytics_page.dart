import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 7.1: Full-Spectrum Executive Sales Analytics (`/reports/sales`).
class SalesAnalyticsPage extends StatelessWidget {
  const SalesAnalyticsPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesAnalyticsCubit(client)..load(),
      child: const _SalesAnalyticsView(),
    );
  }
}

class _SalesAnalyticsView extends StatefulWidget {
  const _SalesAnalyticsView();

  @override
  State<_SalesAnalyticsView> createState() => _SalesAnalyticsViewState();
}

class _SalesAnalyticsViewState extends State<_SalesAnalyticsView> {
  String _dimension = 'by_branch';

  static const _dimensions = [
    ('by_branch', 'Branches'),
    ('by_material_category', 'Materials'),
    ('by_customer_tier', 'Tiers'),
    ('top_customers', 'Top Customers'),
    ('by_salesperson', 'Salespersons'),
    ('payment_mix', 'Payment Mix'),
    ('ar_aging', 'AR Aging'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<SalesAnalyticsCubit>();

    return BlocConsumer<SalesAnalyticsCubit, SalesAnalyticsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          AppSnack.show(
            context,
            state.errorMessage!,
            state.errorSeverity ?? AppSnackSeverity.error,
          );
          cubit.clearError();
        }
      },
      builder: (context, state) {
        final summary =
            (state.report['summary'] as Map<String, dynamic>?) ?? const {};
        final breakdownRaw = state.report[_dimension];
        final rows = breakdownRaw is List
            ? breakdownRaw.cast<Map<String, dynamic>>()
            : const <Map<String, dynamic>>[];

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'EXECUTIVE INTELLIGENCE / FULL-SPECTRUM',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        l10n.navReportsSales,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  SegmentedControl<String>(
                    selected: state.period,
                    onChanged: (p) => cubit.load(period: p),
                    items: const [
                      SegmentedItem(value: 'DAILY', label: 'Daily'),
                      SegmentedItem(value: 'WEEKLY', label: 'Weekly'),
                      SegmentedItem(value: 'MONTHLY', label: 'Monthly'),
                      SegmentedItem(value: 'QUARTERLY', label: 'Quarter'),
                      SegmentedItem(value: 'YEARLY', label: 'Year'),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.isLoading && state.report.isEmpty)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                Expanded(
                  child: ListView(
                    children: [
                      ObsidianKpiStrip(
                        cards: [
                          MetricCard(
                            label: 'Gross Revenue',
                            value: _money(summary['gross_revenue']),
                            icon: Icons.attach_money,
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Total COGS',
                            value: _money(summary['total_cogs']),
                            icon: Icons.layers_outlined,
                            tone: StatusTone.neutral,
                          ),
                          MetricCard(
                            label: 'Gross Margin \$',
                            value: _money(summary['gross_margin_amount']),
                            icon: Icons.trending_up,
                            tone: StatusTone.available,
                          ),
                          MetricCard(
                            label: 'Gross Margin %',
                            value: _pct(summary['gross_margin_pct']),
                            icon: Icons.percent,
                            tone: StatusTone.available,
                          ),
                          MetricCard(
                            label: 'Collected Cash',
                            value: _money(summary['total_collected']),
                            icon: Icons.payments_outlined,
                            tone: StatusTone.available,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ObsidianKpiStrip(
                        cards: [
                          MetricCard(
                            label: 'Outstanding AR',
                            value: _money(summary['outstanding_ar']),
                            icon: Icons.account_balance_wallet_outlined,
                            tone: StatusTone.warning,
                          ),
                          MetricCard(
                            label: 'Total Quotes',
                            value: '${summary['total_quotes'] ?? 0}',
                            icon: Icons.request_quote_outlined,
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Total Orders',
                            value: '${summary['total_orders'] ?? 0}',
                            icon: Icons.assignment_turned_in_outlined,
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Quote→Order %',
                            value:
                                _pct(summary['quote_to_order_conversion_pct']),
                            icon: Icons.transform_outlined,
                            tone: StatusTone.available,
                          ),
                          MetricCard(
                            label: 'Avg Order Value',
                            value: _money(summary['average_order_value']),
                            icon: Icons.analytics_outlined,
                            tone: StatusTone.cyan,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final d in _dimensions) ...[
                              ChipBadge(
                                label: d.$2,
                                tone: StatusTone.cyan,
                                selected: _dimension == d.$1,
                                onTap: () => setState(() => _dimension = d.$1),
                              ),
                              const SizedBox(width: 6),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      GlassPanel(
                        padding: const EdgeInsets.all(14),
                        child: breakdownRaw is Map
                            ? _MapBreakdownView(data: breakdownRaw)
                            : rows.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 28,
                                    ),
                                    child: Center(
                                      child: Text(
                                        'No dimensional records for $_dimension.',
                                        style: type.sans12.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  )
                                : Column(
                                    children: [
                                      for (var i = 0; i < rows.length; i++) ...[
                                        if (i > 0)
                                          const Divider(
                                            height: 1,
                                            color: AppPalette.glassStroke,
                                          ),
                                        _DimensionRowTile(row: rows[i]),
                                      ],
                                    ],
                                  ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _money(dynamic v) =>
      '\$${((v as num?)?.toDouble() ?? 0).toStringAsFixed(0)}';

  String _pct(dynamic v) =>
      '${((v as num?)?.toDouble() ?? 0).toStringAsFixed(1)}%';
}

class _DimensionRowTile extends StatelessWidget {
  const _DimensionRowTile({required this.row});
  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final title = row['branch_name'] ??
        row['category'] ??
        row['customer_tier'] ??
        row['customer_name'] ??
        row['salesperson_name'] ??
        row['payment_method'] ??
        row['bucket'] ??
        row.values.firstOrNull ??
        'Item';
    final revenue = ((row['revenue'] ??
            row['total_revenue'] ??
            row['amount'] ??
            row['total_amount'] ??
            0) as num)
        .toDouble();
    final margin = (row['margin_pct'] ?? row['gross_margin_pct']) as num?;
    final count = row['order_count'] ?? row['count'] ?? row['invoice_count'];

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(
        '$title',
        style: type.sans13.copyWith(
          color: AppPalette.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: count != null
          ? Text(
              'Count: $count',
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (margin != null) ...[
            StatusBadge(
              label: 'GM ${margin.toDouble().toStringAsFixed(1)}%',
              tone: margin >= 20 ? StatusTone.available : StatusTone.warning,
            ),
            const SizedBox(width: 10),
          ],
          Text(
            '\$${revenue.toStringAsFixed(2)}',
            style: type.mono12.copyWith(
              color: AppPalette.primaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MapBreakdownView extends StatelessWidget {
  const _MapBreakdownView({required this.data});
  final Map data;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        for (final entry in data.entries)
          MetricCard(
            label: '${entry.key}',
            value: entry.value is num
                ? '\$${(entry.value as num).toDouble().toStringAsFixed(0)}'
                : '${entry.value}',
            tone: StatusTone.cyan,
          ),
      ],
    );
  }
}
