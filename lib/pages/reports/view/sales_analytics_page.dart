import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:go_router/go_router.dart';

/// Screen 7.1: Full-Spectrum Sales & Margin Intelligence Dashboard (`/reports/sales`).
class SalesAnalyticsPage extends StatelessWidget {
  const SalesAnalyticsPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => SalesAnalyticsCubit(client)..load(branchId: branchId),
      child: const _SalesAnalyticsView(),
    );
  }
}

class _SalesAnalyticsView extends StatelessWidget {
  const _SalesAnalyticsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<SalesAnalyticsCubit>();
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;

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
        final kpis =
            (state.report['summary'] as Map<String, dynamic>?) ??
            (state.report['kpis'] as Map<String, dynamic>?) ??
            state.report;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.navSalesDashboard,
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SegmentedControl<String>(
                        selected: state.period,
                        onChanged: (p) =>
                            cubit.load(period: p, branchId: branchId),
                        items: const [
                          SegmentedItem(value: 'DAILY', label: 'Daily'),
                          SegmentedItem(value: 'WEEKLY', label: 'Weekly'),
                          SegmentedItem(value: 'MONTHLY', label: 'Monthly'),
                          SegmentedItem(value: 'YEARLY', label: 'Yearly'),
                        ],
                      ),
                      const SizedBox(width: 8),
                      NeonButton(
                        label: 'Inventory Audit',
                        icon: Icons.account_balance_wallet_outlined,
                        onPressed: () => context.go('/reports/inventory'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.primaryContainer,
                  ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Gross Revenue',
                        value: _num(kpis['gross_revenue']),
                        unit: 'USD',
                        icon: Icons.attach_money,
                        tone: StatusTone.cyan,
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Gross Margin %',
                        value: _num(kpis['gross_margin_pct']),
                        unit: '%',
                        icon: Icons.trending_up,
                        tone: StatusTone.available,
                        valueColor: AppPalette.statusAvailable,
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Open AR',
                        value: _num(
                          kpis['accounts_receivable_open'] ?? kpis['open_ar'],
                        ),
                        unit: 'USD',
                        icon: Icons.account_balance,
                        tone: StatusTone.warning,
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Avg Cutting Yield',
                        value: _num(kpis['avg_cutting_yield_pct']),
                        unit: '%',
                        icon: Icons.content_cut,
                        tone: StatusTone.cyan,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  static String _num(dynamic v) {
    if (v is num) return v.toStringAsFixed(2);
    return '0.00';
  }
}
