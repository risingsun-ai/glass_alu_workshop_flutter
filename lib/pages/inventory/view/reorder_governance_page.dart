import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Next-Gen Par & Reorder Point Governance (`/inventory/reorder`).
/// Implements Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI cards +
/// `aeaddbeaa67a4d54a76aa720de60f516` 3-col Alert Calibration Cards & Par Matrix Table.
class ReorderGovernancePage extends StatelessWidget {
  const ReorderGovernancePage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ReorderGovernanceCubit(client)..load(branchId: branchId),
      child: const _ReorderGovernanceView(),
    );
  }
}

class _ReorderGovernanceView extends StatefulWidget {
  const _ReorderGovernanceView();

  @override
  State<_ReorderGovernanceView> createState() => _ReorderGovernanceViewState();
}

class _ReorderGovernanceViewState extends State<_ReorderGovernanceView> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ReorderGovernanceCubit>();
    final isPhone = context.isPhone;

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) => cubit.load(branchId: bState.activeBranchId),
      child: BlocConsumer<ReorderGovernanceCubit, ReorderState>(
        listener: (context, state) {
          if (state.feedbackMessage != null) {
            AppSnack.show(
              context,
              state.feedbackMessage!,
              state.feedbackSeverity ?? AppSnackSeverity.info,
            );
            cubit.clearFeedback();
          }
        },
        builder: (context, state) {
          final totalRecommended = state.alerts.fold<int>(
            0,
            (s, a) => s + a.recommendedOrderQty,
          );
          final q = _search.trim().toLowerCase();
          final filteredRules = state.levels.where((r) {
            if (q.isEmpty) return true;
            final label = r.sku.isNotEmpty || r.catalogItemName.isNotEmpty
                ? '${r.sku} ${r.catalogItemName} ${r.materialCode}'
                : state.catalogItems
                        .where((c) => c.id == r.catalogItemId)
                        .map((c) => '${c.sku} ${c.name}')
                        .firstOrNull ??
                    r.catalogItemId;
            return label.toLowerCase().contains(q);
          }).toList();

          return Padding(
            padding: EdgeInsets.all(isPhone ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const InventorySubnavBar(currentRoute: '/inventory/reorder'),
                const SizedBox(height: 10),
                ObsidianPageHeader(
                  breadcrumb: 'INVENTORY & CATALOG / PAR & REORDER GOVERNANCE',
                  title: l10n.navInventoryReorder,
                  rbacPills: const [
                    ObsidianRbacPill(
                      label: 'VIRGIN-ONLY STOCKOUT GUARD',
                      color: AppPalette.statusAvailable,
                    ),
                  ],
                  actions: [
                    NeonButton(
                      label: l10n.invUpsertParRule,
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () =>
                          _showUpsertParModal(context, cubit, state),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI Metric Cards
                VitreousKpiGrid(
                  items: [
                    VitreousKpiItem(
                      label: l10n.invTrippedAlerts,
                      value: '${state.alerts.length}',
                      unit: 'SKUS',
                      progress: state.levels.isNotEmpty
                          ? (state.alerts.length / state.levels.length)
                              .clamp(0.0, 1.0)
                          : 0.0,
                      icon: Icons.warning_amber_rounded,
                      accentColor: state.alerts.isNotEmpty
                          ? AppPalette.statusOccupied
                          : AppPalette.statusAvailable,
                      footerLeft: 'Virgin stock <= reorder point',
                      footerRight:
                          state.alerts.isNotEmpty ? 'BREACH' : 'NOMINAL',
                    ),
                    VitreousKpiItem(
                      label: l10n.invReplenishmentReq,
                      value: '$totalRecommended',
                      unit: 'UNITS',
                      progress: totalRecommended > 0 ? 0.65 : 1.0,
                      icon: Icons.add_shopping_cart,
                      accentColor: AppPalette.statusWarning,
                      footerLeft: 'Recommended batch to reach Par',
                      footerRight: '1-CLICK PO',
                    ),
                    VitreousKpiItem(
                      label: l10n.invConfiguredParRules,
                      value: '${state.levels.length}',
                      unit: 'RULES',
                      progress: state.levels.isNotEmpty ? 0.88 : 0.0,
                      icon: Icons.rule_outlined,
                      accentColor: AppPalette.primary,
                      footerLeft: 'Branch × Material thresholds',
                      footerRight: 'ENFORCED',
                      footerRightColor: AppPalette.statusAvailable,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Main Scrollable Workspace matching `aeaddbeaa67a4d54a76aa720de60f516`
                Expanded(
                  child: state.isLoading &&
                          state.alerts.isEmpty &&
                          state.levels.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Section 1: Virgin Stockout Alerts Header + 3-col Grid
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 22,
                                        decoration: BoxDecoration(
                                          color: state.alerts.isNotEmpty
                                              ? AppPalette.statusOccupied
                                              : AppPalette.statusAvailable,
                                          borderRadius:
                                              BorderRadius.circular(2),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'VIRGIN STOCKOUT ALERTS // ACTIVE REORDER TRIGGERS',
                                        style: type.mono12Bold.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                  StatusBadge(
                                    label:
                                        '${state.alerts.length} BREACHES DETECTED',
                                    tone: state.alerts.isNotEmpty
                                        ? StatusTone.occupied
                                        : StatusTone.available,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (state.alerts.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: AppPalette.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppPalette.glassStroke,
                                    ),
                                  ),
                                  child: Text(
                                    'All virgin stock levels are healthy above reorder points.',
                                    style: type.sans13.copyWith(
                                      color: AppPalette.statusAvailable,
                                    ),
                                  ),
                                )
                              else
                                LayoutBuilder(
                                  builder: (context, box) {
                                    final cols = box.maxWidth >= 960
                                        ? 3
                                        : box.maxWidth >= 600
                                            ? 2
                                            : 1;
                                    const gap = 16.0;
                                    final w =
                                        (box.maxWidth - gap * (cols - 1)) /
                                            cols;
                                    return Wrap(
                                      spacing: gap,
                                      runSpacing: gap,
                                      children: state.alerts
                                          .map(
                                            (a) => SizedBox(
                                              width: w,
                                              child: _AlertCalibrationCard(
                                                alert: a,
                                                onCreatePo: () => context.go(
                                                  '/procurement/orders/new?branch_id=${a.branchId}&catalog_item_id=${a.catalogItemId}&qty=${a.recommendedOrderQty}',
                                                ),
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    );
                                  },
                                ),
                              const SizedBox(height: 20),

                              // Section 2: Par Governance Matrix Filter + Table
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppPalette.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppPalette.glassStroke),
                                ),
                                child: Wrap(
                                  spacing: 12,
                                  runSpacing: 10,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      'PAR GOVERNANCE MATRIX (${filteredRules.length} RULES)',
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.primaryContainer,
                                      ),
                                    ),
                                    SizedBox(
                                      width: 260,
                                      child: TextField(
                                        onChanged: (v) =>
                                            setState(() => _search = v),
                                        style: type.sans12.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: l10n.invSearchSkuHint,
                                          prefixIcon:
                                              const Icon(Icons.search, size: 17),
                                          filled: true,
                                          fillColor:
                                              AppPalette.surfaceContainerLowest,
                                          isDense: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppPalette.surfaceContainerLow,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppPalette.glassStroke),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: filteredRules.isEmpty
                                    ? Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Center(
                                          child: Text(
                                            'No par rules configured yet.',
                                            style: type.sans13.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      )
                                    : LayoutBuilder(
                                        builder: (context, box) =>
                                            SingleChildScrollView(
                                          scrollDirection: Axis.horizontal,
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minWidth: box.maxWidth,
                                            ),
                                            child: DataTable(
                                              headingRowColor:
                                                  WidgetStateProperty.all(
                                                AppPalette
                                                    .surfaceContainerLowest,
                                              ),
                                              dataRowMinHeight: 62,
                                              dataRowMaxHeight: 74,
                                              horizontalMargin: 16,
                                              columnSpacing: 24,
                                              columns: [
                                                DataColumn(
                                                  label: Text(
                                                    'BRANCH & MATERIAL',
                                                    style: type.mono10Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                DataColumn(
                                                  label: Text(
                                                    'SAFETY STOCK',
                                                    style: type.mono10Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                DataColumn(
                                                  label: Text(
                                                    'REORDER POINT (ROP)',
                                                    style: type.mono10Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                DataColumn(
                                                  label: Text(
                                                    'TARGET PAR LEVEL',
                                                    style: type.mono10Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                                DataColumn(
                                                  numeric: true,
                                                  label: Text(
                                                    'ACTIONS',
                                                    style: type.mono10Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                              rows: filteredRules.map((r) {
                                                final branchLabel =
                                                    r.branchName.isNotEmpty
                                                        ? r.branchName
                                                        : state.branches
                                                                .where((b) =>
                                                                    b.id ==
                                                                    r.branchId)
                                                                .map((b) =>
                                                                    b.code)
                                                                .firstOrNull ??
                                                            r.branchId;
                                                final matLabel = r.sku.isNotEmpty
                                                    ? '${r.sku} — ${r.catalogItemName}'
                                                    : state.catalogItems
                                                            .where(
                                                              (c) =>
                                                                  c.id ==
                                                                  r.catalogItemId,
                                                            )
                                                            .map(
                                                              (c) =>
                                                                  '${c.sku} — ${c.name}',
                                                            )
                                                            .firstOrNull ??
                                                        r.catalogItemId;
                                                return DataRow(
                                                  cells: [
                                                    DataCell(
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          StatusBadge(
                                                            label: branchLabel,
                                                            tone:
                                                                StatusTone.cyan,
                                                          ),
                                                          const SizedBox(
                                                              width: 10),
                                                          Text(
                                                            matLabel,
                                                            style: type.sans13
                                                                .copyWith(
                                                              color: AppPalette
                                                                  .onSurface,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    DataCell(
                                                      Text(
                                                        '${r.safetyStockQty}',
                                                        style: type.mono12
                                                            .copyWith(
                                                          color: AppPalette
                                                              .onSurface,
                                                        ),
                                                      ),
                                                    ),
                                                    DataCell(
                                                      Text(
                                                        '${r.reorderPointQty}',
                                                        style: type.mono12Bold
                                                            .copyWith(
                                                          color: AppPalette
                                                              .statusWarning,
                                                        ),
                                                      ),
                                                    ),
                                                    DataCell(
                                                      Text(
                                                        '${r.parLevelQty}',
                                                        style: type.mono12Bold
                                                            .copyWith(
                                                          color: AppPalette
                                                              .primaryContainer,
                                                        ),
                                                      ),
                                                    ),
                                                    DataCell(
                                                      IconButton(
                                                        icon: const Icon(
                                                          Icons.delete_outline,
                                                          color: AppPalette
                                                              .statusOccupied,
                                                          size: 18,
                                                        ),
                                                        onPressed: () async {
                                                          final ok =
                                                              await ObsidianConfirmModal
                                                                  .show(
                                                            context,
                                                            title:
                                                                'Delete Par Rule?',
                                                            message:
                                                                'Remove reorder threshold for $matLabel?',
                                                            confirmLabel:
                                                                'Delete',
                                                            isDanger: true,
                                                          );
                                                          if (ok) {
                                                            await cubit
                                                                .deleteReorderLevel(
                                                                    r.id);
                                                          }
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                );
                                              }).toList(),
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showUpsertParModal(
    BuildContext context,
    ReorderGovernanceCubit cubit,
    ReorderState state,
  ) async {
    String? branchId = state.activeBranchId ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    String? catalogItemId =
        state.catalogItems.isNotEmpty ? state.catalogItems.first.id : null;
    String? supplierId;
    final reorderCtrl = TextEditingController(text: '10');
    final safetyCtrl = TextEditingController(text: '5');
    final parCtrl = TextEditingController(text: '40');
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).invUpsertParRuleTitle,
          subtitle: AppLocalizations.of(ctx).invUpsertParRuleSubtitle,
          icon: Icons.rule_outlined,
          endpointTag: 'POST /api/inventory/reorder-levels',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).invSaveParRule,
          onPrimary: () async {
            if (branchId == null || catalogItemId == null) return;
            final reorder = int.tryParse(reorderCtrl.text) ?? 0;
            final par = int.tryParse(parCtrl.text) ?? 0;
            if (par < reorder) {
              setState(
                () => errorText = 'Par level must be >= Reorder point.',
              );
              return;
            }
            final ok = await cubit.upsertReorderLevel(
              UpsertReorderLevelReq(
                branchId: branchId!,
                catalogItemId: catalogItemId!,
                reorderPointQty: reorder,
                safetyStockQty: int.tryParse(safetyCtrl.text),
                parLevelQty: par,
                preferredSupplierId: supplierId,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.branches.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: branchId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: state.branches
                      .map(
                        (b) => DropdownMenuItem(
                          value: b.id,
                          child: Text(
                            '${b.code} — ${b.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => branchId = v),
                ),
              const SizedBox(height: 10),
              if (state.catalogItems.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: catalogItemId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Catalog Item'),
                  items: state.catalogItems
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(
                            '${c.sku} — ${c.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => catalogItemId = v),
                ),
              const SizedBox(height: 10),
              if (state.suppliers.isNotEmpty)
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: supplierId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(
                    labelText: 'Preferred Supplier (Optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None'),
                    ),
                    ...state.suppliers.map(
                      (s) => DropdownMenuItem<String?>(
                        value: s.id,
                        child: Text(
                          '${s.code} — ${s.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => supplierId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: safetyCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Safety Stock'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: reorderCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Reorder Point'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: parCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Par Level',
                        errorText: errorText,
                      ),
                      onChanged: (_) => setState(() => errorText = null),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stitch `aeaddbeaa67a4d54a76aa720de60f516` Critical Alert Calibration Card.
class _AlertCalibrationCard extends StatelessWidget {
  const _AlertCalibrationCard({
    required this.alert,
    required this.onCreatePo,
  });

  final ReorderAlertDto alert;
  final VoidCallback onCreatePo;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final critical = alert.availableQty <= 0 ||
        alert.availableQty < (alert.reorderPointQty * 0.5);
    final accent =
        critical ? AppPalette.statusOccupied : AppPalette.statusWarning;
    final par = alert.parLevelQty <= 0 ? 1 : alert.parLevelQty;
    final pct = (alert.availableQty / par).clamp(0.0, 1.0);
    final ropPct = (alert.reorderPointQty / par).clamp(0.0, 1.0);

    return Container(
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 4, color: accent),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppPalette.surfaceContainer,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  alert.branchCode,
                                  style: type.mono10Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                              ),
                              Text(
                                alert.sku.isNotEmpty
                                    ? alert.sku
                                    : alert.materialCode,
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            alert.catalogItemName,
                            style: type.sans16.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(accent, 0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        critical ? 'CRITICAL BREACH' : 'AT REORDER POINT',
                        style: type.mono9Bold.copyWith(color: accent),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'STOCK LEVEL CALIBRATION',
                            style: type.mono9.copyWith(
                              color: AppPalette.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '${alert.availableQty} (${(pct * 100).toStringAsFixed(0)}% OF PAR)',
                            style: type.mono10Bold.copyWith(color: accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3),
                            child: LinearProgressIndicator(
                              value: pct,
                              minHeight: 10,
                              backgroundColor: AppPalette.surfaceContainer,
                              valueColor: AlwaysStoppedAnimation(accent),
                            ),
                          ),
                          Positioned.fill(
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: ropPct,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Container(
                                  width: 2,
                                  color: AppPalette.statusWarning,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _legendCell(type, '${alert.availableQty}', 'On-Hand',
                              accent),
                          _legendCell(type, '${alert.onOrderQty}', 'On Order',
                              AppPalette.secondary),
                          _legendCell(type, '${alert.reorderPointQty}',
                              'Reorder (ROP)', AppPalette.statusWarning),
                          _legendCell(type, '${alert.parLevelQty}',
                              'Target Par', AppPalette.primaryContainer),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recommended Batch:',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        '+${alert.recommendedOrderQty} Units',
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.statusAvailable,
                        ),
                      ),
                    ],
                  ),
                ),
                if (alert.preferredSupplierName != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Preferred: ${alert.preferredSupplierName}',
                    style: type.mono10.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                const SizedBox(height: 14),
                NeonButton(
                  label: AppLocalizations.of(context).invCreatePo,
                  icon: Icons.shopping_cart_checkout,
                  variant: NeonButtonVariant.primary,
                  expanded: true,
                  onPressed: onCreatePo,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendCell(
    AppTypography type,
    String val,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Text(val, style: type.mono11Bold.copyWith(color: color)),
        Text(
          label,
          style: type.mono8.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      ],
    );
  }
}
