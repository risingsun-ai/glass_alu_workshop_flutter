import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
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
  int _tab = 0;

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
                  tabs: [
                    ObsidianTabItem(
                      label: 'Low-Stock Alerts',
                      count: state.alerts.length,
                      icon: Icons.warning_amber_rounded,
                    ),
                    ObsidianTabItem(
                      label: 'Configured Par Rules',
                      count: state.levels.length,
                      icon: Icons.rule_outlined,
                    ),
                  ],
                  selectedTabIndex: _tab,
                  onTabChanged: (v) => setState(() => _tab = v),
                  actions: [
                    NeonButton(
                      label: 'Upsert Par Rule',
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showUpsertParModal(context, cubit, state),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                VitreousKpiGrid(
                  items: [
                    VitreousKpiItem(
                      label: 'Stockout Alerts',
                      value: '${state.alerts.length}',
                      icon: Icons.warning_amber_rounded,
                      accentColor: state.alerts.isNotEmpty
                          ? AppPalette.statusOccupied
                          : AppPalette.statusAvailable,
                      footerLeft: 'Virgin stock <= reorder point',
                      footerRight: state.alerts.isNotEmpty ? 'ACTION REQ' : 'NOMINAL',
                    ),
                    VitreousKpiItem(
                      label: 'Recommended Replenish',
                      value: '$totalRecommended',
                      icon: Icons.add_shopping_cart,
                      accentColor: AppPalette.statusWarning,
                      footerLeft: 'Total units to reach Par',
                      footerRight: '1-CLICK PO',
                    ),
                    VitreousKpiItem(
                      label: 'Active Par Rules',
                      value: '${state.levels.length}',
                      icon: Icons.rule_outlined,
                      accentColor: AppPalette.primaryContainer,
                      footerLeft: 'Branch × Material thresholds',
                      footerRight: 'ENFORCED',
                      footerRightColor: AppPalette.statusAvailable,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: state.isLoading &&
                          state.alerts.isEmpty &&
                          state.levels.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : _tab == 0
                          ? _buildAlertsList(context, state, type)
                          : _buildRulesList(context, cubit, state, type),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAlertsList(
    BuildContext context,
    ReorderState state,
    AppTypography type,
  ) {
    if (state.alerts.isEmpty) {
      return Center(
        child: Text(
          'All virgin stock levels are healthy above reorder points.',
          style: type.sans13.copyWith(color: AppPalette.statusAvailable),
        ),
      );
    }

    return ListView.separated(
      itemCount: state.alerts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final a = state.alerts[i];
        final par = a.parLevelQty <= 0 ? 1 : a.parLevelQty;
        final fillRatio = (a.availableQty / par).clamp(0.0, 1.0);
        final reorderRatio = (a.reorderPointQty / par).clamp(0.0, 1.0);
        final critical = a.availableQty <= 0;

        return GlassPanel(
          padding: const EdgeInsets.all(14),
          border: Border.all(
            color: AppPalette.a(
              critical ? AppPalette.statusOccupied : AppPalette.statusWarning,
              0.45,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  StatusBadge(label: a.branchCode, tone: StatusTone.cyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${a.materialCode} — ${a.materialName}',
                      style: type.sans14.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: '+${a.recommendedOrderQty} TO PAR',
                    tone: critical ? StatusTone.occupied : StatusTone.warning,
                  ),
                  const SizedBox(width: 10),
                  NeonButton(
                    label: 'Draft PO',
                    icon: Icons.shopping_cart_checkout,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => context.go(
                      '/procurement/orders/new?branch_id=${a.branchId}&material_id=${a.materialId}&qty=${a.recommendedOrderQty}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Visual Par-Level Fill Gauge
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: fillRatio,
                      minHeight: 8,
                      backgroundColor: AppPalette.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation(
                        critical
                            ? AppPalette.statusOccupied
                            : AppPalette.statusWarning,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: reorderRatio,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 2,
                          color: AppPalette.primaryContainer,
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
                  Text(
                    'Available (Virgin): ${a.availableQty} • Reorder Trigger: ${a.reorderPointQty} • Par Target: ${a.parLevelQty}',
                    style: type.mono11.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  if (a.preferredSupplierName != null)
                    Text(
                      'Preferred: ${a.preferredSupplierName}',
                      style: type.mono11.copyWith(color: AppPalette.secondary),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRulesList(
    BuildContext context,
    ReorderGovernanceCubit cubit,
    ReorderState state,
    AppTypography type,
  ) {
    if (state.levels.isEmpty) {
      return Center(
        child: Text(
          'No par rules configured yet.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }

    return ListView.separated(
      itemCount: state.levels.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final r = state.levels[i];
        final branchCode = state.branches
                .where((b) => b.id == r.branchId)
                .map((b) => b.code)
                .firstOrNull ??
            r.branchId;
        final matLabel = state.materials
                .where((m) => m.id == r.materialId)
                .map((m) => '${m.code} — ${m.name}')
                .firstOrNull ??
            r.materialId;

        return GlassPanel(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              StatusBadge(label: branchCode, tone: StatusTone.cyan),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      matLabel,
                      style: type.sans14.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Reorder Point: ${r.reorderPointQty} • Safety Stock: ${r.safetyStockQty} • Par Level: ${r.parLevelQty}',
                      style: type.mono11.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppPalette.statusOccupied,
                  size: 18,
                ),
                onPressed: () async {
                  final ok = await ObsidianConfirmModal.show(
                    context,
                    title: 'Delete Par Rule?',
                    message: 'Remove reorder threshold for $matLabel?',
                    confirmLabel: 'Delete',
                    isDanger: true,
                  );
                  if (ok) await cubit.deleteReorderLevel(r.id);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showUpsertParModal(
    BuildContext context,
    ReorderGovernanceCubit cubit,
    ReorderState state,
  ) async {
    String? branchId = state.activeBranchId ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    String? materialId =
        state.materials.isNotEmpty ? state.materials.first.id : null;
    String? supplierId;
    final reorderCtrl = TextEditingController(text: '10');
    final safetyCtrl = TextEditingController(text: '5');
    final parCtrl = TextEditingController(text: '40');
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: 'Upsert Branch Par & Reorder Rule',
          subtitle: 'Enforces par_level_qty >= reorder_point_qty',
          icon: Icons.rule_outlined,
          endpointTag: 'POST /api/inventory/reorder-levels',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Par Rule',
          onPrimary: () async {
            if (branchId == null || materialId == null) return;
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
                materialId: materialId!,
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
              if (state.materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Material'),
                  items: state.materials
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            '${m.code} — ${m.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => materialId = v),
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
