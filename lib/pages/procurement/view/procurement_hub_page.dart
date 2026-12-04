import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_selectable_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/widgets/procurement_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Next-Gen Procurement Command Hub (`/procurement`).
class ProcurementHubPage extends StatelessWidget {
  const ProcurementHubPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.read<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(branchId: branchId),
      child: const _ProcurementHubView(),
    );
  }
}

class _ProcurementHubView extends StatefulWidget {
  const _ProcurementHubView();

  @override
  State<_ProcurementHubView> createState() => _ProcurementHubViewState();
}

class _ProcurementHubViewState extends State<_ProcurementHubView> {
  PurchaseOrderSummaryDto? _selectedPo;
  String _statusFilter = 'ALL';
  String _search = '';

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
      case 'APPROVED':
        return StatusTone.available;
      case 'CANCELLED':
        return StatusTone.occupied;
      case 'PARTIAL':
      case 'PARTIALLY_RECEIVED':
        return StatusTone.warning;
      default:
        return StatusTone.cyan;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
      case 'APPROVED':
        return AppPalette.statusAvailable;
      case 'CANCELLED':
        return AppPalette.statusOccupied;
      case 'PARTIAL':
      case 'PARTIALLY_RECEIVED':
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  void _selectPo(ProcurementCubit cubit, PurchaseOrderSummaryDto po) {
    setState(() => _selectedPo = po);
    cubit.loadPurchaseOrderDetail(po.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) => cubit.load(branchId: bState.activeBranchId),
      child: BlocConsumer<ProcurementCubit, ProcurementState>(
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
          final q = _search.trim().toLowerCase();
          final pos = state.purchaseOrders.where((p) {
            if (_statusFilter != 'ALL' &&
                p.status.toUpperCase() != _statusFilter) {
              return false;
            }
            if (q.isEmpty) return true;
            final supName = state.suppliers
                    .where((s) => s.id == p.supplierId)
                    .map((s) => s.name)
                    .firstOrNull ??
                '';
            return p.poNumber.toLowerCase().contains(q) ||
                supName.toLowerCase().contains(q);
          }).toList();

          if (_selectedPo != null) {
            _selectedPo =
                pos.where((p) => p.id == _selectedPo!.id).firstOrNull;
          }
          if (_selectedPo == null && pos.isNotEmpty) {
            _selectedPo = pos.first;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted &&
                  state.selectedPoDetail?.id != _selectedPo!.id &&
                  !state.isDetailLoading) {
                cubit.loadPurchaseOrderDetail(_selectedPo!.id);
              }
            });
          }

          final totalValue = state.purchaseOrders
              .fold<double>(0, (s, p) => s + p.totalAmount);
          final openCount = state.purchaseOrders
              .where((p) =>
                  p.status == 'DRAFT' ||
                  p.status == 'APPROVED' ||
                  p.status == 'PARTIALLY_RECEIVED' ||
                  p.status == 'PARTIAL')
              .length;
          final pendingAp = state.supplierInvoices
              .where((i) => i.status != 'PAID' && i.status != 'VOID')
              .fold<double>(0, (s, i) => s + (i.totalAmount - i.paidAmount));

          return ObsidianMasterDetail(
            hasSelection: _selectedPo != null,
            onBackToMaster: () => setState(() => _selectedPo = null),
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const ProcurementSubnavBar(currentRoute: '/procurement'),
                const SizedBox(height: 10),
                ObsidianPageHeader(
                  breadcrumb: 'PROCUREMENT & AP / PURCHASE ORDER COMMAND HUB',
                  title: l10n.navProcurement,
                  rbacPills: const [
                    ObsidianRbacPill(
                      label: 'ROLE::SUPERVISOR+',
                      color: AppPalette.secondary,
                    ),
                    ObsidianRbacPill(
                      label: 'ACID PO → GRN → AP',
                      color: AppPalette.statusAvailable,
                    ),
                  ],
                  actions: [
                    NeonButton(
                      label: l10n.procCashAndCarry,
                      icon: Icons.flash_on_outlined,
                      variant: NeonButtonVariant.ghost,
                      dense: true,
                      onPressed: () =>
                          context.go('/procurement/cash-and-carry'),
                    ),
                    NeonButton(
                      label: l10n.procNewPoTitle,
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => context.go('/procurement/orders/new'),
                    ),
                  ],
                ),
              ],
            ),
            kpiStrip: VitreousKpiGrid(
              items: [
                VitreousKpiItem(
                  label: l10n.procOpenPos,
                  value: '$openCount',
                  icon: Icons.inventory_2_outlined,
                  accentColor: AppPalette.primary,
                  footerLeft: '${state.purchaseOrders.length} total POs',
                  footerRight: 'ACTIVE PIPELINE',
                  footerRightColor: AppPalette.primaryContainer,
                ),
                VitreousKpiItem(
                  label: l10n.procGrnReceipts,
                  value: '${state.grns.length}',
                  icon: Icons.local_shipping_outlined,
                  accentColor: AppPalette.statusWarning,
                  footerLeft: 'Dock unloading logs',
                  footerRight: 'BAY SYNCED',
                ),
                VitreousKpiItem(
                  label: l10n.procTotalPoVolume,
                  value: '\$${totalValue.toStringAsFixed(0)}',
                  icon: Icons.fact_check_outlined,
                  accentColor: AppPalette.secondary,
                  footerLeft: 'Cumulative committed',
                  footerRight: '3-WAY MATCH',
                ),
                VitreousKpiItem(
                  label: l10n.procOpenApBalance,
                  value: '\$${pendingAp.toStringAsFixed(0)}',
                  icon: Icons.verified_outlined,
                  accentColor: pendingAp > 0
                      ? AppPalette.statusWarning
                      : AppPalette.statusAvailable,
                  footerLeft: '${state.supplierInvoices.length} supplier bills',
                  footerRight: pendingAp > 0 ? 'DUE' : 'SETTLED',
                ),
              ],
            ),
            master: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianFilterBar(
                  searchHint: l10n.procSearchPoHint,
                  onSearchChanged: (v) => setState(() => _search = v),
                  onRefresh: () => cubit.load(branchId: state.activeBranchId),
                  filterChips: [
                    for (final st in const [
                      'ALL',
                      'DRAFT',
                      'APPROVED',
                      'PARTIALLY_RECEIVED',
                      'RECEIVED',
                      'CANCELLED',
                    ])
                      ChipBadge(
                        label: st == 'PARTIALLY_RECEIVED' ? 'PARTIAL' : st,
                        tone: st == 'ALL'
                            ? StatusTone.cyan
                            : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () => setState(() => _statusFilter = st),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: state.isLoading && pos.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : pos.isEmpty
                          ? Center(
                              child: Text(
                                'No purchase orders match the active filter.',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: pos.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, idx) {
                                final po = pos[idx];
                                final supName = po.supplierName.isNotEmpty
                                    ? po.supplierName
                                    : state.suppliers
                                            .where((s) => s.id == po.supplierId)
                                            .map((s) => s.name)
                                            .firstOrNull ??
                                        po.supplierId;
                                final branchLabel = po.branchName.isNotEmpty
                                    ? po.branchName
                                    : state.branches
                                            .where((b) => b.id == po.branchId)
                                            .map((b) => b.code)
                                            .firstOrNull ??
                                        po.branchId;

                                return VitreousSelectableCard(
                                  selected: _selectedPo?.id == po.id,
                                  accentColor: _statusAccent(po.status),
                                  onTap: () => _selectPo(cubit, po),
                                  primaryCode: po.poNumber,
                                  branchPill: branchLabel,
                                  title: supName,
                                  trailingValue:
                                      '\$${po.totalAmount.toStringAsFixed(2)}',
                                  statusBadge: StatusBadge(
                                    label: po.status,
                                    tone: _statusTone(po.status),
                                  ),
                                  progressLeft: po.procurementMode,
                                  progressRight: po.createdAt,
                                );
                              },
                            ),
                ),
              ],
            ),
            detail: _selectedPo == null
                ? const SizedBox.shrink()
                : _buildPoInspector(context, cubit, state, _selectedPo!),
          );
        },
      ),
    );
  }

  Widget _buildPoInspector(
    BuildContext context,
    ProcurementCubit cubit,
    ProcurementState state,
    PurchaseOrderSummaryDto po,
  ) {
    final type = context.type;
    final detail =
        state.selectedPoDetail?.id == po.id ? state.selectedPoDetail : null;
    final supName = po.supplierName.isNotEmpty
        ? po.supplierName
        : state.suppliers
                .where((s) => s.id == po.supplierId)
                .map((s) => s.name)
                .firstOrNull ??
            po.supplierId;
    final canApprove = po.status == 'DRAFT';
    final canReceive = po.status == 'APPROVED' ||
        po.status == 'PARTIAL' ||
        po.status == 'PARTIALLY_RECEIVED';
    final canCancel = po.status == 'DRAFT' || po.status == 'APPROVED';

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      po.poNumber,
                      style: type.sans18.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$supName • Mode: ${po.procurementMode}${po.createdByName.isNotEmpty ? ' • By: ${po.createdByName}' : ''}',
                      style: type.mono11.copyWith(
                        color: AppPalette.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(label: po.status, tone: _statusTone(po.status)),
            ],
          ),
          const SizedBox(height: 14),
          // Lifecycle Stepper
          _LifecycleStepper(status: po.status),
          const SizedBox(height: 14),
          Text(
            'ORDER LINES',
            style: type.mono11.copyWith(
              color: AppPalette.outline,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: state.isDetailLoading && detail == null
                ? const Center(child: CircularProgressIndicator())
                : detail == null || detail.lines.isEmpty
                    ? Center(
                        child: Text(
                          'No line items loaded.',
                          style: type.sans12.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: detail.lines.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final line = detail.lines[idx];
                          final matName = line.materialCode.isNotEmpty
                              ? '${line.materialCode} — ${line.materialName}'
                              : state.materials
                                      .where((m) => m.id == line.materialId)
                                      .map((m) => '${m.code} — ${m.name}')
                                      .firstOrNull ??
                                  line.skuOrQr;
                          final pct = line.orderedQty > 0
                              ? (line.receivedQty / line.orderedQty)
                                  .clamp(0.0, 1.0)
                              : 0.0;

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppPalette.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppPalette.glassStroke),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        matName,
                                        style: type.sans13.copyWith(
                                          color: AppPalette.onSurface,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '\$${line.unitCost.toStringAsFixed(2)} / unit',
                                      style: type.mono11.copyWith(
                                        color: AppPalette.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(3),
                                  child: LinearProgressIndicator(
                                    value: pct,
                                    minHeight: 5,
                                    backgroundColor:
                                        AppPalette.surfaceContainerHighest,
                                    valueColor: const AlwaysStoppedAnimation(
                                      AppPalette.statusAvailable,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Received ${line.receivedQty} / Ordered ${line.orderedQty}',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (canApprove)
                NeonButton(
                  label: AppLocalizations.of(context).procApprovePo,
                  icon: Icons.verified_outlined,
                  variant: NeonButtonVariant.primary,
                  onPressed: () => cubit.approvePo(po.id),
                ),
              if (canReceive)
                NeonButton(
                  label: AppLocalizations.of(context).procReceiveAtGrn,
                  icon: Icons.local_shipping_outlined,
                  variant: NeonButtonVariant.primary,
                  onPressed: () =>
                      context.go('/procurement/grn/receive?po_id=${po.id}'),
                ),
              if (canCancel)
                NeonButton(
                  label: AppLocalizations.of(context).procCancelPo,
                  icon: Icons.cancel_outlined,
                  variant: NeonButtonVariant.danger,
                  onPressed: () async {
                    final ok = await ObsidianConfirmModal.show(
                      context,
                      title: 'Cancel Purchase Order?',
                      message: 'Cancel ${po.poNumber}?',
                      confirmLabel: 'Cancel PO',
                      isDanger: true,
                    );
                    if (ok) await cubit.cancelPo(po.id);
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LifecycleStepper extends StatelessWidget {
  const _LifecycleStepper({required this.status});
  final String status;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final stages = ['DRAFT', 'APPROVED', 'PARTIAL', 'RECEIVED'];
    final norm = status.toUpperCase() == 'PARTIALLY_RECEIVED'
        ? 'PARTIAL'
        : status.toUpperCase();
    final activeIdx = stages.indexOf(norm);

    return Row(
      children: List.generate(stages.length, (i) {
        final done = activeIdx >= i;
        final color = norm == 'CANCELLED'
            ? AppPalette.statusOccupied
            : done
                ? AppPalette.statusAvailable
                : AppPalette.outlineVariant;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  decoration: BoxDecoration(
                    color: AppPalette.a(color, 0.14),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: AppPalette.a(color, 0.5)),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    stages[i],
                    style: type.mono10.copyWith(
                      color: done ? AppPalette.onSurface : AppPalette.outline,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (i < stages.length - 1) const SizedBox(width: 4),
            ],
          ),
        );
      }),
    );
  }
}
