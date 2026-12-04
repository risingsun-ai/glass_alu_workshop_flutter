import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 7.1: Full-Spectrum Executive Sales Analytics (`/reports/sales`).
/// Covers `/api/reports/sales/summary`, `/api/reports/sales/full-spectrum`, and `/api/reports/sales/ar-aging`.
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
  int _tab = 0; // 0: Executive Summary, 1: Full-Spectrum, 2: AR Aging
  String _dimension = 'by_branch';

  static const _dimensions = [
    ('by_branch', 'By Branch'),
    ('by_material_category', 'By Material'),
    ('by_customer_tier', 'By Tier'),
    ('top_customers', 'Top Customers'),
    ('by_salesperson', 'Salespersons'),
    ('payment_mix', 'Payment Mix'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;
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
        final summary = state.executiveSummary.isNotEmpty
            ? state.executiveSummary
            : ((state.report['summary'] as Map<String, dynamic>?) ?? const {});
        final breakdownRaw = state.report[_dimension];
        final rows = breakdownRaw is List
            ? breakdownRaw.whereType<Map<String, dynamic>>().toList()
            : const <Map<String, dynamic>>[];

        final grossRev = ((summary['gross_revenue'] ?? 0) as num).toDouble();
        final grossProfit = ((summary['gross_profit'] ?? 0) as num).toDouble();
        final marginPct =
            ((summary['gross_margin_pct'] ?? 0) as num).toDouble();
        final cashCollected =
            ((summary['total_cash_collected'] ?? 0) as num).toDouble();
        final openAr =
            ((summary['accounts_receivable_open'] ?? 0) as num).toDouble();
        final yieldPct =
            ((summary['avg_cutting_yield_pct'] ?? 0) as num).toDouble();
        final quotesCreated = (summary['quotes_created'] ?? 0) as num;
        final quotesConverted = (summary['quotes_converted'] ?? 0) as num;
        final ordersCount = (summary['orders_count'] ?? 0) as num;
        final convPct =
            ((summary['quote_conversion_rate_pct'] ?? 0) as num).toDouble();
        final netRevExTax =
            ((summary['net_revenue_ex_tax'] ?? 0) as num).toDouble();
        final taxCollected =
            ((summary['total_tax_collected'] ?? 0) as num).toDouble();
        final discounts =
            ((summary['total_discounts'] ?? 0) as num).toDouble();
        final cogs = ((summary['total_cogs'] ?? 0) as num).toDouble();

        final maxRev = rows.fold<double>(
          1.0,
          (acc, r) {
            final v = ((r['net_revenue'] ?? 0) as num).toDouble();
            return v > acc ? v : acc;
          },
        );

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb: 'REPORTS & ANALYTICS / SALES EXECUTIVE TELEMETRY',
                title: l10n.navReportsSales,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'ROLE::SUPERVISOR+',
                    color: AppPalette.secondary,
                  ),
                  ObsidianRbacPill(
                    label: '/summary • /full-spectrum • /ar-aging',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                tabs: [
                  ObsidianTabItem(
                    label: l10n.repExecSummaryTab,
                    icon: Icons.summarize_outlined,
                  ),
                  ObsidianTabItem(
                    label: l10n.repFullSpectrumTab,
                    icon: Icons.bar_chart_outlined,
                  ),
                  ObsidianTabItem(
                    label: l10n.repArAgingTab,
                    count: state.arAging.length,
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ],
                selectedTabIndex: _tab,
                onTabChanged: (v) => setState(() => _tab = v),
                actions: [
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
                  NeonButton(
                    label: l10n.salesRefresh,
                    icon: Icons.refresh,
                    dense: true,
                    onPressed: () => cubit.load(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (state.isLoading && state.report.isEmpty)
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                )
              else
                Expanded(
                  child: ListView(
                    children: [
                      ObsidianKpiStrip(
                        tiles: [
                          ObsidianKpiTile(
                            eyebrow: 'Gross Revenue',
                            value: _money(grossRev),
                            badge: '${ordersCount.toInt()} ORDERS',
                            subtitle:
                                'Quotes: $quotesCreated ($quotesConverted conv)',
                            metaRight: '${convPct.toStringAsFixed(1)}% CONV',
                            accentColor: AppPalette.primaryContainer,
                            progress: (convPct / 100).clamp(0.0, 1.0),
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'Gross Profit & Margin',
                            value: '${marginPct.toStringAsFixed(1)}%',
                            badge: marginPct >= 25 ? 'HEALTHY' : 'BELOW FLOOR',
                            highlighted: marginPct < 25 && grossRev > 0,
                            valueColor: marginPct >= 25
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                            accentColor: marginPct >= 25
                                ? AppPalette.statusAvailable
                                : AppPalette.statusWarning,
                            subtitle: l10n.repNetProfitSubtitle(_money(grossProfit)),
                            metaRight: 'COGS: ${_money(cogs)}',
                            progress: (marginPct / 50).clamp(0.0, 1.0),
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'Cash Collected',
                            value: _money(cashCollected),
                            badge: 'SETTLED',
                            subtitle: l10n.repOpenArSubtitle(_money(openAr)),
                            accentColor: AppPalette.secondary,
                            progress: (cashCollected + openAr) > 0
                                ? cashCollected / (cashCollected + openAr)
                                : 0,
                          ),
                          ObsidianKpiTile(
                            eyebrow: 'Avg 2D Cutting Yield',
                            value: '${yieldPct.toStringAsFixed(1)}%',
                            badge: 'NESTING',
                            valueColor: AppPalette.statusAvailable,
                            accentColor: AppPalette.statusAvailable,
                            subtitle:
                                'Area: ${((summary['total_glass_acp_area_m2'] ?? 0) as num).toDouble().toStringAsFixed(1)} m²',
                            progress: (yieldPct / 100).clamp(0.0, 1.0),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_tab == 0) ...[
                        ObsidianSectionCard(
                          title:
                              'Executive Financial Ledger // ${summary['window_start'] ?? ''} → ${summary['window_end'] ?? ''}',
                          child: ObsidianKpiStrip(
                            tiles: [
                              ObsidianKpiTile(
                                eyebrow: 'Net Revenue (Ex Tax)',
                                value: _money(netRevExTax),
                                accentColor: AppPalette.primaryContainer,
                              ),
                              ObsidianKpiTile(
                                eyebrow: 'Tax Collected',
                                value: _money(taxCollected),
                                accentColor: AppPalette.secondary,
                              ),
                              ObsidianKpiTile(
                                eyebrow: 'Total Discounts',
                                value: _money(discounts),
                                accentColor: AppPalette.statusWarning,
                              ),
                              ObsidianKpiTile(
                                eyebrow: 'Open Receivables',
                                value: _money(openAr),
                                valueColor: openAr > 0
                                    ? AppPalette.statusWarning
                                    : AppPalette.statusAvailable,
                                accentColor: openAr > 0
                                    ? AppPalette.statusWarning
                                    : AppPalette.statusAvailable,
                              ),
                            ],
                          ),
                        ),
                      ] else if (_tab == 1) ...[
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final d in _dimensions) ...[
                                ChipBadge(
                                  label: d.$2,
                                  tone: StatusTone.cyan,
                                  selected: _dimension == d.$1,
                                  onTap: () =>
                                      setState(() => _dimension = d.$1),
                                ),
                                const SizedBox(width: 6),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        ObsidianSectionCard(
                          title:
                              'Full-Spectrum Breakdown // ${_dimensions.firstWhere((d) => d.$1 == _dimension).$2}',
                          trailing: Text(
                            '${rows.length} RECORDS',
                            style: type.mono9Bold.copyWith(
                              color: AppPalette.primaryContainer,
                            ),
                          ),
                          child: rows.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 28,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'No dimensional records for $_dimension.',
                                      style: type.mono11.copyWith(
                                        color: AppPalette.outline,
                                      ),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0; i < rows.length; i++) ...[
                                      if (i > 0)
                                        const Divider(
                                          height: 16,
                                          color: AppPalette.glassStroke,
                                        ),
                                      _DimensionBarRow(
                                        row: rows[i],
                                        maxValue: maxRev,
                                        radii: radii,
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ] else ...[
                        ObsidianSectionCard(
                          title:
                              'Customer AR Aging & Credit Exposure (/api/reports/sales/ar-aging)',
                          trailing: Text(
                            '${state.arAging.length} ACCOUNTS',
                            style: type.mono9Bold.copyWith(
                              color: AppPalette.statusWarning,
                            ),
                          ),
                          child: state.arAging.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 28,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'No open AR aging balances.',
                                      style: type.mono11.copyWith(
                                        color: AppPalette.outline,
                                      ),
                                    ),
                                  ),
                                )
                              : Column(
                                  children: [
                                    for (var i = 0;
                                        i < state.arAging.length;
                                        i++) ...[
                                      if (i > 0)
                                        const Divider(
                                          height: 16,
                                          color: AppPalette.glassStroke,
                                        ),
                                      _ArAgingRowCard(
                                        row: state.arAging[i],
                                        radii: radii,
                                      ),
                                    ],
                                  ],
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _money(double v) => '\$${v.toStringAsFixed(0)}';
}

class _DimensionBarRow extends StatelessWidget {
  const _DimensionBarRow({
    required this.row,
    required this.maxValue,
    required this.radii,
  });

  final Map<String, dynamic> row;
  final double maxValue;
  final AppRadii radii;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final label =
        (row['dimension_label'] ?? row['dimension_key'] ?? 'Item').toString();
    final keyCode = (row['dimension_key'] ?? '').toString();
    final primaryAmt = ((row['net_revenue'] ?? 0) as num).toDouble();
    final margin = (row['gross_margin_pct'] as num?)?.toDouble();
    final orders = (row['order_count'] as num?)?.toInt() ?? 0;
    final ratio = (primaryAmt / maxValue).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: type.sans13.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (keyCode.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainerLowest,
                        borderRadius: radii.smBorder,
                        border: Border.all(color: AppPalette.glassStroke),
                      ),
                      child: Text(
                        keyCode,
                        style: type.mono9.copyWith(color: AppPalette.outline),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (margin != null) ...[
              StatusBadge(
                label: 'GM ${margin.toStringAsFixed(1)}%',
                tone: margin >= 25 ? StatusTone.available : StatusTone.warning,
              ),
              const SizedBox(width: 10),
            ],
            Text(
              '\$${primaryAmt.toStringAsFixed(2)}',
              style: type.mono12Bold.copyWith(color: AppPalette.primaryContainer),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: radii.fullBorder,
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 4,
            color: AppPalette.primaryContainer,
            backgroundColor: AppPalette.trackBg,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Orders: $orders • Area: ${((row['total_area_m2'] ?? 0) as num).toDouble().toStringAsFixed(1)} m² • Units: ${row['total_units'] ?? 0}',
          style: type.mono9.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _ArAgingRowCard extends StatelessWidget {
  const _ArAgingRowCard({required this.row, required this.radii});

  final Map<String, dynamic> row;
  final AppRadii radii;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final total = ((row['total_outstanding'] ?? 0) as num).toDouble();
    final limit = ((row['credit_limit'] ?? 0) as num).toDouble();
    final cur = ((row['current_not_due'] ?? 0) as num).toDouble();
    final d30 = ((row['days_1_30_overdue'] ?? 0) as num).toDouble();
    final d60 = ((row['days_31_60_overdue'] ?? 0) as num).toDouble();
    final d60p = ((row['days_60_plus_overdue'] ?? 0) as num).toDouble();
    final overLimit = limit > 0 && total > limit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      '${row['customer_name'] ?? 'Customer'}',
                      overflow: TextOverflow.ellipsis,
                      style: type.sans13.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: '${row['customer_tier'] ?? 'RETAIL'}',
                    tone: overLimit ? StatusTone.occupied : StatusTone.cyan,
                  ),
                ],
              ),
            ),
            Text(
              '\$${total.toStringAsFixed(2)} / \$${limit.toStringAsFixed(0)}',
              style: type.mono12Bold.copyWith(
                color: overLimit
                    ? AppPalette.statusOccupied
                    : AppPalette.statusWarning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            Text(
              'Current: \$${cur.toStringAsFixed(0)}',
              style: type.mono10.copyWith(color: AppPalette.statusAvailable),
            ),
            Text(
              '1-30d: \$${d30.toStringAsFixed(0)}',
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            ),
            Text(
              '31-60d: \$${d60.toStringAsFixed(0)}',
              style: type.mono10.copyWith(color: AppPalette.statusWarning),
            ),
            Text(
              '60d+: \$${d60p.toStringAsFixed(0)}',
              style: type.mono10.copyWith(
                color: d60p > 0
                    ? AppPalette.statusOccupied
                    : AppPalette.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
