import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_event.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_state.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/widgets/owner_report_shared_widgets.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:glass_alu_workshop_flutter/widgets/workbench_loading_view.dart';
import 'package:intl/intl.dart';

/// Master Executive & Plant Manager Command Center (`/reports/owner`)
/// consuming all 9 endpoints of `client.ownerReports` across 5 tabs.
class OwnerCommandCenterPage extends StatelessWidget {
  const OwnerCommandCenterPage({super.key, required this.client});

  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    final authState = context.read<AuthBloc>().state;
    final isSupervisor = authState is AuthAuthenticated &&
        authState.hasRole(WorkshopRole.supervisor);

    return BlocProvider(
      create: (_) => OwnerCommandCenterBloc(client)
        ..add(
          OwnerCommandCenterStarted(
            branchId: branchId,
            isSupervisor: isSupervisor,
          ),
        ),
      child: const _OwnerCommandCenterView(),
    );
  }
}

class _OwnerCommandCenterView extends StatefulWidget {
  const _OwnerCommandCenterView();

  @override
  State<_OwnerCommandCenterView> createState() =>
      _OwnerCommandCenterViewState();
}

class _OwnerCommandCenterViewState extends State<_OwnerCommandCenterView> {
  int _selectedTab = 0;
  final NumberFormat _currency =
      NumberFormat.currency(symbol: r'$', decimalDigits: 2);
  final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  Future<void> _pickCustomDateRange(
    BuildContext context,
    OwnerCommandCenterState state,
  ) async {
    final now = DateTime.now();
    final initialStart = state.startDate != null
        ? DateTime.tryParse(state.startDate!) ??
            now.subtract(const Duration(days: 30))
        : now.subtract(const Duration(days: 30));
    final initialEnd = state.endDate != null
        ? DateTime.tryParse(state.endDate!) ?? now
        : now;

    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
    );
    if (picked != null && context.mounted) {
      context.read<OwnerCommandCenterBloc>().add(
            OwnerCommandCenterPeriodChanged(
              period: 'CUSTOM',
              startDate: _isoDate.format(picked.start),
              endDate: _isoDate.format(picked.end),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<OwnerCommandCenterBloc>();

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) =>
          bloc.add(OwnerCommandCenterBranchChanged(bState.activeBranchId)),
      child: BlocConsumer<OwnerCommandCenterBloc, OwnerCommandCenterState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            AppSnack.show(
              context,
              state.errorMessage!,
              state.errorSeverity ?? AppSnackSeverity.error,
            );
            bloc.add(const OwnerCommandCenterErrorCleared());
          }
        },
        builder: (context, state) {
          return Padding(
            padding: EdgeInsets.all(context.isPhone ? 12 : 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, l10n, bloc, state),
                if (state.isRefreshing) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(
                    minHeight: 2,
                    color: AppPalette.primaryContainer,
                    backgroundColor: AppPalette.trackBg,
                  ),
                ],
                const SizedBox(height: 14),
                Expanded(
                  child: state.isLoading && state.dashboard == null
                      ? WorkbenchLoadingView(
                          title: l10n.ownerLoadingTitle,
                          stages: const [
                            'FETCHING EXECUTIVE TELEMETRY',
                            'AGGREGATING YIELD & SLA',
                            'SYNCING LEDGER STREAMS',
                          ],
                        )
                      : _buildActiveTab(context, l10n, bloc, state),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations l10n,
    OwnerCommandCenterBloc bloc,
    OwnerCommandCenterState state,
  ) {
    return ObsidianPageHeader(
      breadcrumb: l10n.ownerCommandCenterBreadcrumb,
      title: l10n.ownerCommandCenterTitle,
      rbacPills: [
        ObsidianRbacPill(
          label: state.isSupervisor ? 'ROLE::SUPERVISOR+' : 'ROLE::VIEWER',
          color: state.isSupervisor
              ? AppPalette.statusAvailable
              : AppPalette.secondary,
        ),
        if (state.fromCache)
          ObsidianRbacPill(
            label: l10n.ownerOfflineCachePill,
            color: AppPalette.statusWarning,
          ),
        if (state.period == 'CUSTOM' &&
            state.startDate != null &&
            state.endDate != null)
          ObsidianRbacPill(
            label: '${state.startDate} → ${state.endDate}',
            color: AppPalette.primaryContainer,
            showDot: false,
          ),
      ],
      tabs: [
        ObsidianTabItem(
          label: l10n.ownerTabExecutivePulse,
          icon: Icons.dashboard_rounded,
        ),
        ObsidianTabItem(
          label: l10n.ownerTabYieldScrap,
          count: state.agingMeta?.total ?? state.agingRemnants.length,
          icon: Icons.crop_free_rounded,
        ),
        ObsidianTabItem(
          label: l10n.ownerTabQualitySla,
          count: state.atRiskMeta?.total ?? state.atRiskOrders.length,
          icon: Icons.speed_rounded,
        ),
        ObsidianTabItem(
          label: l10n.ownerTabCashVendors,
          icon: Icons.account_balance_rounded,
        ),
        ObsidianTabItem(
          label: l10n.ownerTabAuditTrail,
          icon: Icons.history_edu_rounded,
        ),
      ],
      selectedTabIndex: _selectedTab,
      onTabChanged: (idx) => setState(() => _selectedTab = idx),
      actions: [
        SegmentedControl<String>(
          selected: state.period,
          onChanged: (p) {
            if (p == 'CUSTOM') {
              _pickCustomDateRange(context, state);
            } else {
              bloc.add(OwnerCommandCenterPeriodChanged(period: p));
            }
          },
          items: [
            SegmentedItem(value: 'DAILY', label: l10n.ownerPeriodDaily),
            SegmentedItem(value: 'WEEKLY', label: l10n.ownerPeriodWeekly),
            SegmentedItem(value: 'MONTHLY', label: l10n.ownerPeriodMonthly),
            SegmentedItem(value: 'QUARTERLY', label: l10n.ownerPeriodQuarterly),
            SegmentedItem(value: 'YEARLY', label: l10n.ownerPeriodYearly),
            SegmentedItem(value: 'CUSTOM', label: l10n.ownerPeriodCustom),
          ],
        ),
        if (state.period == 'CUSTOM')
          NeonButton(
            label: l10n.ownerPickDateRange,
            icon: Icons.date_range_rounded,
            dense: true,
            variant: NeonButtonVariant.ghost,
            onPressed: () => _pickCustomDateRange(context, state),
          ),
        NeonButton(
          label: l10n.ownerRefresh,
          icon: Icons.refresh_rounded,
          dense: true,
          onPressed: () => bloc.add(const OwnerCommandCenterRefreshed()),
        ),
      ],
    );
  }

  Widget _buildActiveTab(
    BuildContext context,
    AppLocalizations l10n,
    OwnerCommandCenterBloc bloc,
    OwnerCommandCenterState state,
  ) {
    switch (_selectedTab) {
      case 0:
        return _ExecutivePulseTab(
          l10n: l10n,
          currency: _currency,
          state: state,
        );
      case 1:
        return _YieldAndScrapTab(
          l10n: l10n,
          currency: _currency,
          state: state,
          onMinAgeChanged: (d) =>
              bloc.add(OwnerCommandCenterMinAgeDaysChanged(d)),
          onPageChanged: (p) => bloc.add(OwnerCommandCenterAgingPageChanged(p)),
        );
      case 2:
        return _QualityAndSlaTab(
          l10n: l10n,
          currency: _currency,
          state: state,
          onPageChanged: (p) => bloc.add(OwnerCommandCenterAtRiskPageChanged(p)),
        );
      case 3:
        return _CashAndVendorsTab(
          l10n: l10n,
          currency: _currency,
          state: state,
          onPageChanged: (p) =>
              bloc.add(OwnerCommandCenterSupplierPageChanged(p)),
        );
      case 4:
      default:
        return _AuditTrailTab(
          l10n: l10n,
          currency: _currency,
          state: state,
          onEventTypeChanged: (t) =>
              bloc.add(OwnerCommandCenterAuditEventTypeChanged(t)),
          onPageChanged: (p) => bloc.add(OwnerCommandCenterAuditPageChanged(p)),
        );
    }
  }
}

// ---------------------------------------------------------------------------
// TAB 1: EXECUTIVE PULSE
// ---------------------------------------------------------------------------
class _ExecutivePulseTab extends StatelessWidget {
  const _ExecutivePulseTab({
    required this.l10n,
    required this.currency,
    required this.state,
  });

  final AppLocalizations l10n;
  final NumberFormat currency;
  final OwnerCommandCenterState state;

  String _deltaBadge(double delta) {
    final sign = delta >= 0 ? '+' : '';
    return '$sign${delta.toStringAsFixed(1)}%';
  }

  Color _deltaColor(double delta, {bool lowerIsBetter = false}) {
    final positive = lowerIsBetter ? delta <= 0 : delta >= 0;
    return positive ? AppPalette.statusAvailable : AppPalette.statusOccupied;
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final d = state.dashboard;
    if (d == null) {
      return Center(
        child: Text(
          l10n.emptyListMessage,
          style: type.mono12.copyWith(color: AppPalette.outline),
        ),
      );
    }

    final yieldRep = state.yieldReport;
    final sla = state.slaReport;
    final atRisk = state.atRiskOrders.take(4).toList();

    return ListView(
      children: [
        VitreousKpiGrid(
          items: [
            VitreousKpiItem(
              label: l10n.ownerKpiNetRevenue,
              value: currency.format(d.netRevenue.currentValue),
              icon: Icons.payments_rounded,
              accentColor: AppPalette.primaryContainer,
              footerLeft: 'Prior: ${currency.format(d.netRevenue.previousValue)}',
              footerRight: _deltaBadge(d.netRevenue.deltaPct),
              footerRightColor: _deltaColor(d.netRevenue.deltaPct),
              progress: 0.78,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiGrossProfit,
              value: currency.format(d.grossProfit.currentValue),
              icon: Icons.trending_up_rounded,
              accentColor: AppPalette.statusAvailable,
              footerLeft: 'Margin: ${d.grossMarginPct.toStringAsFixed(1)}%',
              footerRight: _deltaBadge(d.grossProfit.deltaPct),
              footerRightColor: _deltaColor(d.grossProfit.deltaPct),
              progress: (d.grossMarginPct / 100).clamp(0.0, 1.0),
              visual: VitreousKpiVisual.donutRing,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiNetCashFlow,
              value: currency.format(d.netCashFlow.currentValue),
              icon: Icons.account_balance_wallet_rounded,
              accentColor: AppPalette.statusReserved,
              footerLeft:
                  'In ${currency.format(d.cashInflows)} · Out ${currency.format(d.cashOutflows)}',
              footerRight: _deltaBadge(d.netCashFlow.deltaPct),
              footerRightColor: _deltaColor(d.netCashFlow.deltaPct),
              visual: VitreousKpiVisual.pieChart,
              slices: [
                VitreousKpiSlice(
                  label: 'IN',
                  value: d.cashInflows,
                  color: AppPalette.statusAvailable,
                ),
                VitreousKpiSlice(
                  label: 'OUT',
                  value: d.cashOutflows,
                  color: AppPalette.statusWarning,
                ),
              ],
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiSheetYield,
              value: d.avgCuttingYieldPct.currentValue.toStringAsFixed(2),
              unit: '%',
              icon: Icons.grid_on_rounded,
              accentColor: AppPalette.primaryContainer,
              footerLeft:
                  'Prior: ${d.avgCuttingYieldPct.previousValue.toStringAsFixed(2)}%',
              footerRight: _deltaBadge(d.avgCuttingYieldPct.deltaPct),
              footerRightColor: _deltaColor(d.avgCuttingYieldPct.deltaPct),
              progress:
                  (d.avgCuttingYieldPct.currentValue / 100).clamp(0.0, 1.0),
              visual: VitreousKpiVisual.donutRing,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiBreakageRate,
              value: d.breakageRatePct.currentValue.toStringAsFixed(2),
              unit: '%',
              icon: Icons.warning_amber_rounded,
              accentColor: AppPalette.statusOccupied,
              footerLeft: 'Remake: ${currency.format(d.remakeCostLoss)}',
              footerRight: _deltaBadge(d.breakageRatePct.deltaPct),
              footerRightColor: _deltaColor(
                d.breakageRatePct.deltaPct,
                lowerIsBetter: true,
              ),
              progress: (d.breakageRatePct.currentValue / 20).clamp(0.0, 1.0),
              visual: VitreousKpiVisual.donutRing,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiOnTimeDelivery,
              value: d.onTimeDeliveryPct.toStringAsFixed(1),
              unit: '%',
              icon: Icons.local_shipping_rounded,
              accentColor: AppPalette.statusAvailable,
              footerLeft: '${d.openWipJobs} active WIP jobs',
              footerRight: 'OTD',
              progress: (d.onTimeDeliveryPct / 100).clamp(0.0, 1.0),
              visual: VitreousKpiVisual.donutRing,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiWarehouseValuation,
              value: currency.format(d.liveInventoryValuation),
              icon: Icons.inventory_2_rounded,
              accentColor: AppPalette.statusWarning,
              footerLeft: '${d.lowStockAlertCount} low-stock par alerts',
              footerRight: 'STOCK',
              progress: d.lowStockAlertCount > 0 ? 0.55 : 0.9,
            ),
            VitreousKpiItem(
              label: l10n.ownerKpiOpenArAp,
              value: currency.format(d.openArReceivables),
              unit: 'AR',
              icon: Icons.swap_horiz_rounded,
              accentColor: AppPalette.secondaryViolet,
              footerLeft: 'AP Due: ${currency.format(d.openApPayables)}',
              footerRight: 'AR / AP',
              visual: VitreousKpiVisual.pieChart,
              slices: [
                VitreousKpiSlice(
                  label: 'AR',
                  value: d.openArReceivables,
                  color: AppPalette.primaryContainer,
                ),
                VitreousKpiSlice(
                  label: 'AP',
                  value: d.openApPayables,
                  color: AppPalette.secondaryViolet,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final twoCol = constraints.maxWidth >= 860;
            final financePanel = GlassPanel(
              type: GlassPanelType.flat,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'FINANCIAL & CASHFLOW PULSE',
                    style: type.mono11Bold
                        .copyWith(color: AppPalette.primaryContainer),
                  ),
                  const SizedBox(height: 12),
                  MetricRatioBar(
                    label: l10n.ownerKpiGrossProfit,
                    trailingText:
                        '${currency.format(d.grossProfit.currentValue)} (${d.grossMarginPct.toStringAsFixed(1)}%)',
                    ratio: (d.grossMarginPct / 100).clamp(0.0, 1.0),
                    barColor: AppPalette.statusAvailable,
                  ),
                  MetricRatioBar(
                    label: 'Cash Inflows vs Outflows',
                    trailingText:
                        '${currency.format(d.cashInflows)} / ${currency.format(d.cashOutflows)}',
                    ratio: (d.cashInflows + d.cashOutflows) > 0
                        ? d.cashInflows / (d.cashInflows + d.cashOutflows)
                        : 0.0,
                    barColor: AppPalette.statusReserved,
                  ),
                  MetricRatioBar(
                    label: l10n.ownerKpiOpenArAp,
                    trailingText:
                        'AR ${currency.format(d.openArReceivables)} · AP ${currency.format(d.openApPayables)}',
                    ratio: (d.openArReceivables + d.openApPayables) > 0
                        ? d.openArReceivables /
                            (d.openArReceivables + d.openApPayables)
                        : 0.0,
                    barColor: AppPalette.secondaryViolet,
                  ),
                  if (yieldRep != null)
                    MetricRatioBar(
                      label: l10n.ownerYieldSectionTitle,
                      trailingText:
                          '${yieldRep.overallYieldPct.toStringAsFixed(1)}% · Reuse ${yieldRep.remnantReuseRatioPct.toStringAsFixed(1)}%',
                      ratio: (yieldRep.overallYieldPct / 100).clamp(0.0, 1.0),
                      barColor: AppPalette.primaryContainer,
                    ),
                ],
              ),
            );

            final opsPanel = GlassPanel(
              type: GlassPanelType.flat,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OPERATIONS & AT-RISK ORDERS',
                    style: type.mono11Bold
                        .copyWith(color: AppPalette.statusWarning),
                  ),
                  const SizedBox(height: 12),
                  if (sla != null) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StageCycleChip(
                          label: 'DRAFT JOBS',
                          value: '${sla.wipDraftJobs}',
                          accentColor: AppPalette.outline,
                        ),
                        StageCycleChip(
                          label: 'RESERVED',
                          value: '${sla.wipReservedJobs}',
                          accentColor: AppPalette.statusReserved,
                        ),
                        StageCycleChip(
                          label: 'RELEASED',
                          value: '${sla.wipReleasedJobs}',
                          accentColor: AppPalette.statusAvailable,
                        ),
                        StageCycleChip(
                          label: l10n.ownerStageWipPieces,
                          value: '${sla.wipPendingPieces} pcs',
                          accentColor: AppPalette.statusWarning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (atRisk.isEmpty)
                    Text(
                      l10n.ownerAtRiskOrdersEmpty,
                      style: type.sans12.copyWith(color: AppPalette.outline),
                    )
                  else
                    for (final o in atRisk)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              o.isOverdue
                                  ? Icons.alarm_off_rounded
                                  : Icons.schedule_rounded,
                              size: 16,
                              color: o.isOverdue
                                  ? AppPalette.statusOccupied
                                  : AppPalette.primaryContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${o.orderNumber} · ${o.customerName}',
                                style: type.mono11
                                    .copyWith(color: AppPalette.onSurface),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              o.isOverdue
                                  ? '${o.daysUntilDue.abs()}d OVERDUE'
                                  : 'In ${o.daysUntilDue}d',
                              style: type.mono10Bold.copyWith(
                                color: o.isOverdue
                                    ? AppPalette.statusOccupied
                                    : AppPalette.statusAvailable,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            );

            if (!twoCol) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  financePanel,
                  const SizedBox(height: 12),
                  opsPanel,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: financePanel),
                const SizedBox(width: 14),
                Expanded(child: opsPanel),
              ],
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 2: YIELD & SCRAP
// ---------------------------------------------------------------------------
class _YieldAndScrapTab extends StatelessWidget {
  const _YieldAndScrapTab({
    required this.l10n,
    required this.currency,
    required this.state,
    required this.onMinAgeChanged,
    required this.onPageChanged,
  });

  final AppLocalizations l10n;
  final NumberFormat currency;
  final OwnerCommandCenterState state;
  final ValueChanged<int> onMinAgeChanged;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final y = state.yieldReport;
    final materials = y?.byMaterial ?? const <MaterialYieldScrapRow>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (y != null) ...[
          VitreousKpiGrid(
            items: [
              VitreousKpiItem(
                label: l10n.ownerKpiSheetYield,
                value: y.overallYieldPct.toStringAsFixed(1),
                unit: '%',
                icon: Icons.grid_on_rounded,
                accentColor: AppPalette.primaryContainer,
                footerLeft:
                    '${y.totalRawAreaM2.toStringAsFixed(1)} m² raw area',
                footerRight: 'YIELD',
                progress: (y.overallYieldPct / 100).clamp(0.0, 1.0),
                visual: VitreousKpiVisual.pieChart,
                slices: [
                  VitreousKpiSlice(
                    label: 'OFFCUT',
                    value: y.totalReusableOffcutsProducedM2,
                    color: AppPalette.statusAvailable,
                  ),
                  VitreousKpiSlice(
                    label: 'SCRAP',
                    value: y.totalDeadScrapAreaM2,
                    color: AppPalette.statusOccupied,
                  ),
                ],
              ),
              VitreousKpiItem(
                label: 'Sheets Consumed',
                value: '${y.totalSheetsConsumed}',
                unit: 'sheets',
                icon: Icons.layers_rounded,
                accentColor: AppPalette.statusReserved,
                footerLeft:
                    'Offcuts: ${y.totalReusableOffcutsProducedM2.toStringAsFixed(1)} m²',
                footerRight: 'RAW',
                progress: 0.75,
              ),
              VitreousKpiItem(
                label: 'Dead Scrap Loss',
                value: currency.format(y.totalDeadScrapCost),
                icon: Icons.delete_sweep_rounded,
                accentColor: AppPalette.statusOccupied,
                footerLeft:
                    '${y.totalDeadScrapAreaM2.toStringAsFixed(1)} m² irrecoverable',
                footerRight: 'SCRAP',
                progress: (y.totalRawAreaM2 > 0
                        ? y.totalDeadScrapAreaM2 / y.totalRawAreaM2
                        : 0.0)
                    .clamp(0.0, 1.0),
                visual: VitreousKpiVisual.donutRing,
              ),
              VitreousKpiItem(
                label: 'Remnant Reuse Ratio',
                value: y.remnantReuseRatioPct.toStringAsFixed(1),
                unit: '%',
                icon: Icons.recycling_rounded,
                accentColor: AppPalette.statusAvailable,
                footerLeft:
                    '${y.remnantsConsumedCount} used / ${y.remnantsProducedCount} minted',
                footerRight: 'REUSE',
                progress: (y.remnantReuseRatioPct / 100).clamp(0.0, 1.0),
                visual: VitreousKpiVisual.donutRing,
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        GlassPanel(
          type: GlassPanelType.flat,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ownerYieldSectionTitle,
                style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              ),
              const SizedBox(height: 10),
              if (materials.isEmpty)
                Text(
                  l10n.ownerYieldNoJobs,
                  style: type.sans14.copyWith(color: AppPalette.outline),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: materials.length,
                    itemBuilder: (_, i) {
                      final m = materials[i];
                      final util = m.avgUtilizationPct;
                      final barColor = util >= 82.0
                          ? AppPalette.statusAvailable
                          : util >= 70.0
                              ? AppPalette.statusWarning
                              : AppPalette.statusOccupied;
                      return MetricRatioBar(
                        label: '${m.materialCode} · ${m.materialName}',
                        trailingText:
                            '${util.toStringAsFixed(1)}% · Scrap ${currency.format(m.estimatedDeadScrapCost)}',
                        ratio: util / 100.0,
                        barColor: barColor,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.ownerAgingRemnantsTitle,
                style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              ),
            ),
            DropdownButton<int>(
              value: state.minAgeDays,
              dropdownColor: AppPalette.surfaceContainerHigh,
              style: type.mono11.copyWith(color: AppPalette.onSurface),
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(value: 0, child: Text(l10n.ownerAgeAll)),
                DropdownMenuItem(value: 15, child: Text(l10n.ownerAge15)),
                DropdownMenuItem(value: 30, child: Text(l10n.ownerAge30)),
                DropdownMenuItem(value: 60, child: Text(l10n.ownerAge60)),
              ],
              onChanged: (v) {
                if (v != null) onMinAgeChanged(v);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ObsidianDataTable<AgingRemnantItemDto>(
            items: state.agingRemnants,
            isLoading: state.isRefreshing,
            emptyMessage: l10n.ownerAgingRemnantsEmpty,
            meta: state.agingMeta,
            onPageChanged: onPageChanged,
            columns: const [
              DataColumn(label: Text('SKU / QR & MATERIAL')),
              DataColumn(label: Text('DIMENSIONAL PROFILE')),
              DataColumn(label: Text('RACK LOCATION')),
              DataColumn(label: Text('VALUATION / STATUS')),
            ],
            rowBuilder: (r) {
              final accent = r.ageDays >= 60
                  ? AppPalette.statusOccupied
                  : r.ageDays >= 30
                      ? AppPalette.statusWarning
                      : AppPalette.primaryContainer;
              return [
                DataCell(
                  MatrixLeadingCell(
                    accentColor: accent,
                    code: r.skuOrQr,
                    tag: '${r.ageDays}D OLD',
                    title: '${r.materialCode} · Branch ${r.branchCode}',
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary:
                        '${r.widthMm.toStringAsFixed(0)} × ${r.heightMm.toStringAsFixed(0)} mm',
                    secondary: 'Area: ${r.areaM2.toStringAsFixed(2)} m²',
                  ),
                ),
                DataCell(
                  ChipBadge(
                    label: r.rackLocation ?? 'UNASSIGNED',
                    tone: r.rackLocation != null
                        ? StatusTone.cyan
                        : StatusTone.warning,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: currency.format(r.valuationCost),
                    secondary: 'QR TRACKED',
                    primaryColor: AppPalette.statusAvailable,
                  ),
                ),
              ];
            },
            mobileCardBuilder: (_, r) {
              final accent = r.ageDays >= 60
                  ? AppPalette.statusOccupied
                  : r.ageDays >= 30
                      ? AppPalette.statusWarning
                      : AppPalette.primaryContainer;
              return MatrixMobileCard(
                accentColor: accent,
                code: r.skuOrQr,
                tag: '${r.ageDays}D OLD',
                title: '${r.materialCode} · ${r.branchCode}',
                subtitle:
                    '${r.widthMm.toStringAsFixed(0)}×${r.heightMm.toStringAsFixed(0)} mm · ${r.rackLocation ?? 'UNASSIGNED'}',
                trailingPrimary: currency.format(r.valuationCost),
                trailingSecondary: '${r.areaM2.toStringAsFixed(2)} m²',
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 3: QUALITY & SLA
// ---------------------------------------------------------------------------
class _QualityAndSlaTab extends StatelessWidget {
  const _QualityAndSlaTab({
    required this.l10n,
    required this.currency,
    required this.state,
    required this.onPageChanged,
  });

  final AppLocalizations l10n;
  final NumberFormat currency;
  final OwnerCommandCenterState state;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final sla = state.slaReport;
    final brk = state.breakageReport;
    final byOp = brk?.byOperator ?? const <BreakageByDimensionRow>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sla != null || brk != null) ...[
          VitreousKpiGrid(
            items: [
              if (sla != null)
                VitreousKpiItem(
                  label: l10n.ownerKpiOnTimeDelivery,
                  value: sla.onTimeDeliveryPct.toStringAsFixed(1),
                  unit: '%',
                  icon: Icons.local_shipping_rounded,
                  accentColor: AppPalette.statusAvailable,
                  footerLeft:
                      '${sla.onTimeDeliveriesCount} / ${sla.deliveredOrdersCount} delivered on time',
                  footerRight: 'OTD',
                  progress: (sla.onTimeDeliveryPct / 100).clamp(0.0, 1.0),
                  visual: VitreousKpiVisual.donutRing,
                ),
              if (brk != null)
                VitreousKpiItem(
                  label: l10n.ownerKpiBreakageRate,
                  value: brk.overallBreakageRatePct.toStringAsFixed(2),
                  unit: '%',
                  icon: Icons.warning_amber_rounded,
                  accentColor: AppPalette.statusOccupied,
                  footerLeft:
                      '${brk.totalBrokenPieces} / ${brk.totalPiecesProcessed} pcs broken',
                  footerRight: 'QUALITY',
                  progress:
                      (brk.overallBreakageRatePct / 15).clamp(0.0, 1.0),
                  visual: VitreousKpiVisual.donutRing,
                ),
              if (brk != null)
                VitreousKpiItem(
                  label: 'Remake Material Cost',
                  value: currency.format(brk.directRemakeMaterialCost),
                  icon: Icons.build_circle_outlined,
                  accentColor: AppPalette.statusWarning,
                  footerLeft: '${brk.remakeJobsSpawned} remake jobs spawned',
                  footerRight: 'REMAKE',
                  progress: 0.5,
                ),
              if (sla != null)
                VitreousKpiItem(
                  label: l10n.ownerStageWipPieces,
                  value: '${sla.wipPendingPieces}',
                  unit: 'pcs',
                  icon: Icons.precision_manufacturing_rounded,
                  accentColor: AppPalette.primaryContainer,
                  footerLeft:
                      '${sla.wipDraftJobs + sla.wipReservedJobs + sla.wipReleasedJobs} active jobs',
                  footerRight: 'WIP',
                  visual: VitreousKpiVisual.pieChart,
                  slices: [
                    VitreousKpiSlice(
                      label: 'DRAFT',
                      value: sla.wipDraftJobs.toDouble(),
                      color: AppPalette.outline,
                    ),
                    VitreousKpiSlice(
                      label: 'RSVD',
                      value: sla.wipReservedJobs.toDouble(),
                      color: AppPalette.statusReserved,
                    ),
                    VitreousKpiSlice(
                      label: 'REL',
                      value: sla.wipReleasedJobs.toDouble(),
                      color: AppPalette.statusAvailable,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        GlassPanel(
          type: GlassPanelType.flat,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.ownerSlaCycleTitle,
                style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              ),
              const SizedBox(height: 12),
              if (sla != null)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    StageCycleChip(
                      label: l10n.ownerStageQuoteToOrder,
                      value: '${sla.avgQuoteToOrderHours.toStringAsFixed(1)} h',
                    ),
                    StageCycleChip(
                      label: l10n.ownerStageQueueToRelease,
                      value:
                          '${sla.avgJobQueueToReleaseHours.toStringAsFixed(1)} h',
                    ),
                    StageCycleChip(
                      label: l10n.ownerStageCutToComplete,
                      value:
                          '${sla.avgFloorCutToCompleteHours.toStringAsFixed(1)} h',
                    ),
                    StageCycleChip(
                      label: l10n.ownerStageOrderToDelivery,
                      value:
                          '${sla.avgOrderToDeliveryHours.toStringAsFixed(1)} h',
                    ),
                    StageCycleChip(
                      label: l10n.ownerStageWipPieces,
                      value: '${sla.wipPendingPieces} pcs',
                      accentColor: AppPalette.statusWarning,
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassPanel(
          type: GlassPanelType.flat,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${l10n.ownerBreakageByOpTitle} (${brk?.totalBrokenPieces ?? 0} / ${brk?.totalPiecesProcessed ?? 0})',
                style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              ),
              const SizedBox(height: 10),
              if (byOp.isEmpty)
                Text(
                  l10n.ownerBreakageEmpty,
                  style: type.sans14.copyWith(color: AppPalette.outline),
                )
              else
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 150),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: byOp.length,
                    itemBuilder: (_, i) {
                      final op = byOp[i];
                      return MetricRatioBar(
                        label: op.label,
                        trailingText:
                            '${op.breakageRatePct.toStringAsFixed(2)}% (${op.brokenPieces}/${op.totalPieces})',
                        ratio: (op.breakageRatePct / 15.0).clamp(0.0, 1.0),
                        barColor: op.breakageRatePct <= 2.0
                            ? AppPalette.statusAvailable
                            : AppPalette.statusOccupied,
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.ownerAtRiskOrdersTitle,
          style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ObsidianDataTable<AtRiskOrderDto>(
            items: state.atRiskOrders,
            isLoading: state.isRefreshing,
            emptyMessage: l10n.ownerAtRiskOrdersEmpty,
            meta: state.atRiskMeta,
            onPageChanged: onPageChanged,
            columns: const [
              DataColumn(label: Text('ORDER & CUSTOMER')),
              DataColumn(label: Text('BRANCH & STATUS')),
              DataColumn(label: Text('DELIVERY SLA')),
              DataColumn(label: Text('ORDER VALUE')),
            ],
            rowBuilder: (o) {
              final accent = o.isOverdue
                  ? AppPalette.statusOccupied
                  : AppPalette.statusAvailable;
              return [
                DataCell(
                  MatrixLeadingCell(
                    accentColor: accent,
                    code: o.orderNumber,
                    tag: o.isOverdue
                        ? '${o.daysUntilDue.abs()}D OVERDUE'
                        : 'IN ${o.daysUntilDue}D',
                    title: o.customerName,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: 'Branch: ${o.branchCode}',
                    secondary: 'Status: ${o.status}',
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: o.requestedDeliveryDate ?? 'TBD',
                    secondary: o.isOverdue ? 'SLA BREACHED' : 'ON SCHEDULE',
                    primaryColor: accent,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: currency.format(o.totalAmount),
                    secondary: 'TOTAL ORDER',
                    primaryColor: AppPalette.statusAvailable,
                  ),
                ),
              ];
            },
            mobileCardBuilder: (_, o) {
              final accent = o.isOverdue
                  ? AppPalette.statusOccupied
                  : AppPalette.statusAvailable;
              return MatrixMobileCard(
                accentColor: accent,
                code: o.orderNumber,
                tag: o.isOverdue
                    ? '${o.daysUntilDue.abs()}D OVERDUE'
                    : 'IN ${o.daysUntilDue}D',
                title: o.customerName,
                subtitle:
                    '${o.branchCode} · ${o.status} · Due ${o.requestedDeliveryDate ?? 'TBD'}',
                trailingPrimary: currency.format(o.totalAmount),
                trailingSecondary: o.isOverdue ? 'OVERDUE' : 'ON TIME',
                trailingColor: accent,
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 4: CASH & VENDORS
// ---------------------------------------------------------------------------
class _CashAndVendorsTab extends StatelessWidget {
  const _CashAndVendorsTab({
    required this.l10n,
    required this.currency,
    required this.state,
    required this.onPageChanged,
  });

  final AppLocalizations l10n;
  final NumberFormat currency;
  final OwnerCommandCenterState state;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cf = state.cashflowReport;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!state.isSupervisor || cf == null)
          RbacLockedNotice(message: l10n.ownerCashflowRbacNotice)
        else ...[
          VitreousKpiGrid(
            items: [
              VitreousKpiItem(
                label: l10n.ownerKpiNetCashFlow,
                value: currency.format(cf.netOperatingCashFlow),
                icon: Icons.account_balance_wallet_rounded,
                accentColor: cf.netOperatingCashFlow >= 0
                    ? AppPalette.statusAvailable
                    : AppPalette.statusOccupied,
                footerLeft:
                    'In ${currency.format(cf.customerCashInflows)} · Out ${currency.format(cf.totalCashOutflows)}',
                footerRight: 'NET CASH',
                visual: VitreousKpiVisual.pieChart,
                slices: [
                  VitreousKpiSlice(
                    label: 'IN',
                    value: cf.customerCashInflows,
                    color: AppPalette.statusAvailable,
                  ),
                  VitreousKpiSlice(
                    label: 'OUT',
                    value: cf.totalCashOutflows,
                    color: AppPalette.statusWarning,
                  ),
                ],
              ),
              VitreousKpiItem(
                label: 'Customer Cash Inflows',
                value: currency.format(cf.customerCashInflows),
                icon: Icons.arrow_downward_rounded,
                accentColor: AppPalette.primaryContainer,
                footerLeft: 'Open AR: ${currency.format(cf.totalOpenAr)}',
                footerRight: 'INFLOW',
                progress: 0.75,
              ),
              VitreousKpiItem(
                label: 'Total Cash Outflows',
                value: currency.format(cf.totalCashOutflows),
                icon: Icons.arrow_upward_rounded,
                accentColor: AppPalette.statusWarning,
                footerLeft:
                    'Inv ${currency.format(cf.supplierInvoiceOutflows)} · C&C ${currency.format(cf.cashAndCarryOutflows)}',
                footerRight: 'OUTFLOW',
                visual: VitreousKpiVisual.pieChart,
                slices: [
                  VitreousKpiSlice(
                    label: 'INV',
                    value: cf.supplierInvoiceOutflows,
                    color: AppPalette.statusReserved,
                  ),
                  VitreousKpiSlice(
                    label: 'C&C',
                    value: cf.cashAndCarryOutflows,
                    color: AppPalette.statusWarning,
                  ),
                ],
              ),
              VitreousKpiItem(
                label: 'Open Payables (AP)',
                value: currency.format(cf.totalOpenAp),
                icon: Icons.receipt_long_rounded,
                accentColor: AppPalette.secondaryViolet,
                footerLeft: '${cf.apAging.length} suppliers with open AP',
                footerRight: 'AP DUE',
                progress: (cf.totalOpenAr + cf.totalOpenAp) > 0
                    ? cf.totalOpenAp / (cf.totalOpenAr + cf.totalOpenAp)
                    : 0.0,
                visual: VitreousKpiVisual.donutRing,
              ),
            ],
          ),
          const SizedBox(height: 12),
          GlassPanel(
            type: GlassPanelType.flat,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.ownerCashflowTitle,
                  style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
                ),
                const SizedBox(height: 10),
                if (cf.apAging.isEmpty)
                  Text(
                    l10n.ownerCashflowEmptyAp,
                    style: type.sans14.copyWith(color: AppPalette.outline),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 140),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: cf.apAging.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: AppPalette.glassStroke),
                      itemBuilder: (_, i) {
                        final row = cf.apAging[i];
                        return Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${row.supplierCode} · ${row.supplierName}',
                                    style: type.sans14.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    'Current: ${currency.format(row.currentNotDue)} · '
                                    '1-30d: ${currency.format(row.days1To30Overdue)} · '
                                    '31-60d: ${currency.format(row.days31To60Overdue)} · '
                                    '60+d: ${currency.format(row.days60PlusOverdue)}',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              currency.format(row.totalPayable),
                              style: type.mono12Bold.copyWith(
                                color: AppPalette.statusWarning,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        Text(
          l10n.ownerSupplierScorecardTitle,
          style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ObsidianDataTable<SupplierScorecardRow>(
            items: state.supplierScorecard,
            isLoading: state.isRefreshing,
            emptyMessage: l10n.ownerSupplierScorecardEmpty,
            meta: state.supplierMeta,
            onPageChanged: onPageChanged,
            columns: const [
              DataColumn(label: Text('SUPPLIER PROFILE')),
              DataColumn(label: Text('LEAD TIME & VOLUME')),
              DataColumn(label: Text('QUALITY & REJECTION')),
              DataColumn(label: Text('TOTAL SPEND')),
            ],
            rowBuilder: (s) {
              final accent = s.rejectionRatePct > 5.0
                  ? AppPalette.statusOccupied
                  : AppPalette.statusAvailable;
              return [
                DataCell(
                  MatrixLeadingCell(
                    accentColor: accent,
                    code: s.supplierCode,
                    tag: '${s.poCount} PO · ${s.grnCount} GRN',
                    title: s.supplierName,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: 'Lead: ${s.avgDeliveryLeadDays.toStringAsFixed(1)}d',
                    secondary: 'Cash & Carry: ${s.cashAndCarryCount} trips',
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: '${s.rejectionRatePct.toStringAsFixed(1)}% REJECT',
                    secondary:
                        '${s.acceptedUnits} acc / ${s.rejectedUnits} rej',
                    primaryColor: accent,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: currency.format(s.totalSpend),
                    secondary: 'TOTAL SPEND',
                    primaryColor: AppPalette.statusAvailable,
                  ),
                ),
              ];
            },
            mobileCardBuilder: (_, s) {
              final accent = s.rejectionRatePct > 5.0
                  ? AppPalette.statusOccupied
                  : AppPalette.statusAvailable;
              return MatrixMobileCard(
                accentColor: accent,
                code: s.supplierCode,
                tag: '${s.poCount} PO / ${s.grnCount} GRN',
                title: s.supplierName,
                subtitle:
                    'Lead: ${s.avgDeliveryLeadDays.toStringAsFixed(1)}d · Reject: ${s.rejectionRatePct.toStringAsFixed(1)}% · C&C: ${s.cashAndCarryCount}',
                trailingPrimary: currency.format(s.totalSpend),
                trailingSecondary: 'SPEND',
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// TAB 5: AUDIT TRAIL
// ---------------------------------------------------------------------------
class _AuditTrailTab extends StatelessWidget {
  const _AuditTrailTab({
    required this.l10n,
    required this.currency,
    required this.state,
    required this.onEventTypeChanged,
    required this.onPageChanged,
  });

  final AppLocalizations l10n;
  final NumberFormat currency;
  final OwnerCommandCenterState state;
  final ValueChanged<String?> onEventTypeChanged;
  final ValueChanged<int> onPageChanged;

  static const _eventTypes = [
    'CONSUME_SHEET',
    'PRODUCE_REMNANT',
    'GRN_RECEIPT',
    'CASH_CARRY_RECEIPT',
    'TRANSFER_OUT',
    'ADJUSTMENT',
  ];

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    if (!state.isSupervisor) {
      return Center(child: RbacLockedNotice(message: l10n.ownerAuditRbacNotice));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.ownerAuditLedgerTitle,
                style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
              ),
            ),
            DropdownButton<String?>(
              value: state.auditEventType,
              dropdownColor: AppPalette.surfaceContainerHigh,
              style: type.mono11.copyWith(color: AppPalette.onSurface),
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.ownerAuditAllEvents),
                ),
                for (final et in _eventTypes)
                  DropdownMenuItem(value: et, child: Text(et)),
              ],
              onChanged: onEventTypeChanged,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ObsidianDataTable<AuditLedgerEntryDto>(
            items: state.auditLedger,
            isLoading: state.isRefreshing,
            emptyMessage: l10n.ownerAuditLedgerEmpty,
            meta: state.auditMeta,
            onPageChanged: onPageChanged,
            columns: const [
              DataColumn(label: Text('LEDGER SKU & EVENT')),
              DataColumn(label: Text('BRANCH & OPERATOR')),
              DataColumn(label: Text('REFERENCE & TIME')),
              DataColumn(label: Text('DELTA & VALUE')),
            ],
            rowBuilder: (e) {
              final positive = e.quantityDelta >= 0;
              final accent = positive
                  ? AppPalette.statusAvailable
                  : AppPalette.statusWarning;
              return [
                DataCell(
                  MatrixLeadingCell(
                    accentColor: accent,
                    code: e.skuOrQr,
                    tag: e.eventType,
                    title: 'Material: ${e.materialCode}',
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: 'Branch: ${e.branchCode}',
                    secondary:
                        'Operator: ${e.operatorName ?? e.operatorId ?? 'SYSTEM'}',
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: 'Ref: ${e.referenceDoc ?? '—'}',
                    secondary: e.createdAt,
                  ),
                ),
                DataCell(
                  MatrixMetricCell(
                    primary: '${positive ? '+' : ''}${e.quantityDelta} qty',
                    secondary:
                        'Value Δ: ${currency.format(e.totalValueDelta)}',
                    primaryColor: accent,
                  ),
                ),
              ];
            },
            mobileCardBuilder: (_, e) {
              final positive = e.quantityDelta >= 0;
              final accent = positive
                  ? AppPalette.statusAvailable
                  : AppPalette.statusWarning;
              return MatrixMobileCard(
                accentColor: accent,
                code: e.skuOrQr,
                tag: e.eventType,
                title: '${e.materialCode} · ${e.branchCode}',
                subtitle:
                    'Op: ${e.operatorName ?? e.operatorId ?? 'SYSTEM'} · Ref: ${e.referenceDoc ?? '—'}',
                trailingPrimary: '${positive ? '+' : ''}${e.quantityDelta}',
                trailingSecondary: currency.format(e.totalValueDelta),
                trailingColor: accent,
              );
            },
          ),
        ),
      ],
    );
  }
}
