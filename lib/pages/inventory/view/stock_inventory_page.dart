import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/sheet_footprint_preview.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/stock_transfer_modal.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_selectable_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';

/// Next-Gen Stock Inventory, QR Remnants & Inter-Branch Transfer Cockpit (`/inventory/stock`).
class StockInventoryPage extends StatelessWidget {
  const StockInventoryPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final activeBranchId = context.read<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) =>
          StockInventoryCubit(client, branchId: activeBranchId)..load(),
      child: _StockInventoryView(client: client),
    );
  }
}

class _StockInventoryView extends StatefulWidget {
  const _StockInventoryView({required this.client});
  final GlassAluApiClient client;

  @override
  State<_StockInventoryView> createState() => _StockInventoryViewState();
}

class _StockInventoryViewState extends State<_StockInventoryView> {
  StockItemDto? _selected;
  String _typeFilter = 'ALL';
  String _statusFilter = 'ALL';
  String _search = '';

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'AVAILABLE':
        return StatusTone.available;
      case 'RESERVED':
        return StatusTone.warning;
      case 'CONSUMED':
      case 'DEPLETED':
      case 'SCRAPPED':
        return StatusTone.occupied;
      default:
        return StatusTone.cyan;
    }
  }

  Color _statusAccent(String status) {
    switch (status.toUpperCase()) {
      case 'AVAILABLE':
        return AppPalette.statusAvailable;
      case 'RESERVED':
        return AppPalette.statusWarning;
      case 'CONSUMED':
      case 'DEPLETED':
      case 'SCRAPPED':
        return AppPalette.statusOccupied;
      default:
        return AppPalette.primaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<StockInventoryCubit>();
    final branchState = context.watch<BranchContextCubit>().state;
    final branches = branchState.branches;

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) => cubit.syncBranch(bState.activeBranchId),
      child: BlocConsumer<StockInventoryCubit, PaginatedState<StockItemDto>>(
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
          final q = _search.trim().toLowerCase();
          final items = state.items.where((i) {
            if (q.isEmpty) return true;
            return i.skuOrQr.toLowerCase().contains(q) ||
                (i.rackLocation?.toLowerCase().contains(q) ?? false) ||
                i.materialId.toLowerCase().contains(q);
          }).toList();

          if (_selected != null) {
            _selected = items.where((i) => i.id == _selected!.id).firstOrNull;
          }
          _selected ??= items.firstOrNull;

          final totalOnHand =
              items.fold<int>(0, (s, i) => s + i.quantityOnHand);
          final totalReserved =
              items.fold<int>(0, (s, i) => s + i.quantityReserved);
          final remnantsCount = items.where((i) => i.isRemnant).length;
          final totalValuation = items.fold<double>(
            0,
            (s, i) => s + (i.quantityOnHand * i.weightedAvgCost),
          );

          return ObsidianMasterDetail(
            hasSelection: _selected != null,
            onBackToMaster: () => setState(() => _selected = null),
            header: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const InventorySubnavBar(currentRoute: '/inventory/stock'),
                const SizedBox(height: 10),
                ObsidianPageHeader(
                  breadcrumb: 'INVENTORY & CATALOG / A-FRAME RACKS & OFFCUTS',
                  title: l10n.navInventoryStock,
                  rbacPills: [
                    ObsidianRbacPill(
                      label: branchState.activeBranchId == null
                          ? 'SCOPE::ALL_BRANCHES'
                          : 'BRANCH::${branches.where((b) => b.id == branchState.activeBranchId).map((b) => b.code).firstOrNull ?? 'SCOPED'}',
                      color: AppPalette.primaryContainer,
                    ),
                    const ObsidianRbacPill(
                      label: 'WAC LEDGER SYNCED',
                      color: AppPalette.statusAvailable,
                    ),
                  ],
                  actions: [
                    NeonButton(
                      label: l10n.invAddStockItem,
                      icon: Icons.add_box_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showAddStockModal(context, cubit),
                    ),
                  ],
                ),
              ],
            ),
            kpiStrip: VitreousKpiGrid(
              items: [
                VitreousKpiItem(
                  label: l10n.invTotalOnHandUnits,
                  value: '$totalOnHand',
                  icon: Icons.layers_outlined,
                  accentColor: AppPalette.onSurface,
                  footerLeft: '${items.length} active rack lots',
                  footerRight: 'SYNCED',
                  footerRightColor: AppPalette.statusAvailable,
                ),
                VitreousKpiItem(
                  label: l10n.invReservedAllocation,
                  value: '$totalReserved',
                  icon: Icons.lock_clock_outlined,
                  accentColor: AppPalette.statusWarning,
                  footerLeft: 'Allocated to active SOs',
                  footerRight: totalOnHand > 0
                      ? '${((totalReserved / totalOnHand) * 100).toStringAsFixed(1)}% Commit'
                      : '0.0% Commit',
                ),
                VitreousKpiItem(
                  label: l10n.invQrRemnantsManaged,
                  value: '$remnantsCount',
                  icon: Icons.crop_free,
                  accentColor: AppPalette.secondary,
                  footerLeft: 'Reusable CNC offcuts',
                  footerRight: '0.75x WAC',
                ),
                VitreousKpiItem(
                  label: l10n.invGlobalWacValuation,
                  value: '\$${totalValuation.toStringAsFixed(0)}',
                  icon: Icons.account_balance_outlined,
                  accentColor: AppPalette.primaryContainer,
                  footerLeft: 'Moving weighted avg',
                  footerRight: 'ΔV = \$0.00 INV',
                  footerRightColor: AppPalette.statusAvailable,
                ),
              ],
            ),
            master: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianFilterBar(
                  searchHint: l10n.invSearchStockHint,
                  onSearchChanged: (v) => setState(() => _search = v),
                  onRefresh: () => cubit.load(),
                  filterChips: [
                    for (final opt in const [
                      ('ALL', 'All Stock', null),
                      ('FULL', 'Virgin Stock', false),
                      ('REMNANT', 'QR Remnants', true),
                    ])
                      ChipBadge(
                        label: opt.$2,
                        tone: StatusTone.cyan,
                        selected: _typeFilter == opt.$1,
                        onTap: () {
                          setState(() => _typeFilter = opt.$1);
                          cubit.setFilter('is_remnant', opt.$3);
                        },
                      ),
                    for (final st in const ['ALL', 'AVAILABLE', 'RESERVED'])
                      ChipBadge(
                        label: st == 'ALL' ? 'Any Status' : st,
                        tone: st == 'AVAILABLE'
                            ? StatusTone.available
                            : st == 'RESERVED'
                                ? StatusTone.warning
                                : StatusTone.cyan,
                        selected: _statusFilter == st,
                        onTap: () {
                          setState(() => _statusFilter = st);
                          cubit.setFilter('status', st == 'ALL' ? null : st);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: state.isLoading && items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? Center(
                              child: Text(
                                'No stock items match the active branch & filters.',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (_, idx) {
                                final item = items[idx];
                                final selected = _selected?.id == item.id;
                                final branchCode = item.branchCode.isNotEmpty
                                    ? item.branchCode
                                    : branches
                                            .where((b) => b.id == item.branchId)
                                            .map((b) => b.code)
                                            .firstOrNull ??
                                        item.branchId;

                                final ratio = item.quantityOnHand > 0
                                    ? (item.availableQty / item.quantityOnHand)
                                        .clamp(0.0, 1.0)
                                    : 0.0;

                                return VitreousSelectableCard(
                                  selected: selected,
                                  accentColor: _statusAccent(item.status),
                                  onTap: () => setState(() => _selected = item),
                                  primaryCode: item.skuOrQr,
                                  branchPill: branchCode,
                                  title:
                                      'Rack: ${item.rackLocation ?? 'UNASSIGNED'}${item.widthMm > 0 ? ' • ${item.widthMm.toStringAsFixed(0)}×${item.heightMm.toStringAsFixed(0)} mm' : item.lengthMm > 0 ? ' • ${item.lengthMm.toStringAsFixed(0)} mm' : ''}',
                                  trailingValue:
                                      '\$${item.weightedAvgCost.toStringAsFixed(2)}',
                                  statusBadge: StatusBadge(
                                    label: item.isRemnant
                                        ? 'QR REMNANT'
                                        : item.status,
                                    tone: item.isRemnant
                                        ? StatusTone.available
                                        : _statusTone(item.status),
                                  ),
                                  progressRatio: ratio,
                                  progressLeft: 'AVAILABILITY',
                                  progressRight:
                                      '${item.availableQty} / ${item.quantityOnHand} UNITS',
                                );
                              },
                            ),
                ),
              ],
            ),
            detail: _selected == null
                ? const SizedBox.shrink()
                : _buildInspector(context, _selected!, cubit, branches),
          );
        },
      ),
    );
  }

  Widget _buildInspector(
    BuildContext context,
    StockItemDto item,
    StockInventoryCubit cubit,
    List<BranchDto> branches,
  ) {
    final type = context.type;
    final branchName = item.branchName.isNotEmpty
        ? (item.branchCode.isNotEmpty
            ? '${item.branchCode} — ${item.branchName}'
            : item.branchName)
        : branches
                .where((b) => b.id == item.branchId)
                .map((b) => '${b.code} — ${b.name}')
                .firstOrNull ??
            item.branchId;
    final materialLabel = item.materialCode.isNotEmpty
        ? '${item.materialCode}${item.materialName.isNotEmpty ? ' — ${item.materialName}' : ''}'
        : item.materialId;

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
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
                        item.skuOrQr,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$branchName • Rack: ${item.rackLocation ?? 'UNASSIGNED'}',
                        style: type.mono11.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: item.status,
                  tone: _statusTone(item.status),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SheetFootprintPreview(item: item),
            const SizedBox(height: 16),
            _specGrid(context, [
              ('On-Hand Qty', '${item.quantityOnHand}'),
              ('Reserved Qty', '${item.quantityReserved}'),
              ('Unreserved Available', '${item.availableQty}'),
              (
                'Moving WAC / Unit',
                '\$${item.weightedAvgCost.toStringAsFixed(2)}'
              ),
              (
                'Total Line Value',
                '\$${(item.quantityOnHand * item.weightedAvgCost).toStringAsFixed(2)}'
              ),
              ('Material', materialLabel),
              if (item.materialCategory.isNotEmpty)
                ('Category', item.materialCategory),
              if (item.lengthMm > 0)
                ('Length', '${item.lengthMm.toStringAsFixed(0)} mm'),
            ]),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                NeonButton(
                  label: AppLocalizations.of(context).invInterBranchTransfer,
                  icon: Icons.compare_arrows_rounded,
                  variant: NeonButtonVariant.primary,
                  onPressed: item.availableQty <= 0 || branches.length < 2
                      ? null
                      : () async {
                          final res = await showStockTransferModal(
                            context: context,
                            item: item,
                            branches: branches,
                          );
                          if (res == null || !context.mounted) return;
                          final receipt = await cubit.transferStock(
                            fromBranchId: item.branchId,
                            toBranchId: res.toBranchId,
                            stockItemId: item.id,
                            quantity: res.quantity,
                          );
                          if (receipt != null && context.mounted) {
                            AppSnack.show(
                              context,
                              'Transferred ${receipt.transferredQty} units @ \$${receipt.unitValuationCost.toStringAsFixed(2)} WAC (ΔV = \$0.00).',
                              AppSnackSeverity.success,
                            );
                          }
                        },
                ),
                NeonButton(
                  label: AppLocalizations.of(context).invAdjustQtyRack,
                  icon: Icons.edit_outlined,
                  variant: NeonButtonVariant.ghost,
                  onPressed: () => _showEditStockModal(context, cubit, item),
                ),
                NeonButton(
                  label: AppLocalizations.of(context).invScrapDelete,
                  icon: Icons.delete_outline,
                  variant: NeonButtonVariant.danger,
                  onPressed: () async {
                    final ok = await ObsidianConfirmModal.show(
                      context,
                      title: 'Delete Stock Item?',
                      message:
                          'Remove ${item.skuOrQr} from active branch stock?',
                      confirmLabel: 'Delete',
                      isDanger: true,
                    );
                    if (ok) {
                      await cubit.deleteStockItem(item.id);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _specGrid(BuildContext context, List<(String, String)> rows) {
    final type = context.type;
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: rows
          .map(
            (r) => Container(
              width: 175,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.$1.toUpperCase(),
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r.$2,
                    style: type.mono12.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Future<void> _showAddStockModal(
    BuildContext context,
    StockInventoryCubit cubit,
  ) async {
    final branches = context.read<BranchContextCubit>().state.branches;
    final activeBranch = context.read<BranchContextCubit>().state.activeBranchId;
    final matResp = await widget.client.inventoryProcurement.listMaterials(
      page: const PageFilterQuery(limit: 100),
    );
    if (!context.mounted) return;
    final materials = matResp.data;

    String? branchId =
        activeBranch ?? (branches.isNotEmpty ? branches.first.id : null);
    String? materialId = materials.isNotEmpty ? materials.first.id : null;
    final skuCtrl = TextEditingController(
      text: 'STK-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    );
    final widthCtrl = TextEditingController(text: '3210');
    final heightCtrl = TextEditingController(text: '2250');
    final qtyCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: '112.00');
    final rackCtrl = TextEditingController(text: 'BAY-A1');
    bool isRemnant = false;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).invRegisterStockItem,
          subtitle: AppLocalizations.of(ctx).invRegisterStockSubtitle,
          icon: Icons.add_box_outlined,
          endpointTag: 'POST /api/stock',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).invSaveStockItem,
          onPrimary: () async {
            if (materialId == null) return;
            final created = await cubit.createStockItem(
              CreateStockItemRequest(
                branchId: branchId,
                materialId: materialId!,
                skuOrQr: skuCtrl.text.trim(),
                isRemnant: isRemnant,
                widthMm: double.tryParse(widthCtrl.text) ?? 0,
                heightMm: double.tryParse(heightCtrl.text) ?? 0,
                costPerSheet: double.tryParse(costCtrl.text) ?? 0,
                quantityOnHand: int.tryParse(qtyCtrl.text) ?? 1,
                rackLocation: rackCtrl.text.trim(),
              ),
            );
            if (created != null && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (branches.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: branchId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: branches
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
              if (materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Material'),
                  items: materials
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text(
                            '${m.code} — ${m.name} (${m.stockUnitType})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => materialId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: skuCtrl,
                      decoration: const InputDecoration(labelText: 'SKU / QR'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: rackCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Rack Bay'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: widthCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Width (mm)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Height (mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Qty On-Hand'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Unit Cost (\$)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Mark as QR Remnant Offcut'),
                value: isRemnant,
                onChanged: (v) => setState(() => isRemnant = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditStockModal(
    BuildContext context,
    StockInventoryCubit cubit,
    StockItemDto item,
  ) async {
    final qtyCtrl = TextEditingController(text: '${item.quantityOnHand}');
    final costCtrl = TextEditingController(
      text: item.weightedAvgCost.toStringAsFixed(2),
    );
    final rackCtrl = TextEditingController(text: item.rackLocation ?? '');
    String status = item.status;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: AppLocalizations.of(ctx).invAdjustStockItem,
          subtitle: item.skuOrQr,
          icon: Icons.edit_outlined,
          endpointTag: 'PUT /api/stock/${item.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).invSaveAdjustment,
          onPrimary: () async {
            final updated = await cubit.updateStockItem(
              item.id,
              UpdateStockItemRequest(
                quantityOnHand: int.tryParse(qtyCtrl.text),
                costPerSheet: double.tryParse(costCtrl.text),
                rackLocation: rackCtrl.text.trim(),
                status: status,
              ),
            );
            if (updated != null && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Quantity On-Hand'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Unit Cost (\$)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: rackCtrl,
                decoration: const InputDecoration(labelText: 'Rack Location'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: status,
                dropdownColor: AppPalette.surfaceContainer,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const ['AVAILABLE', 'RESERVED', 'CONSUMED', 'SCRAPPED']
                    .map((s) => DropdownMenuItem(
                          value: s,
                          child: Text(s, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => status = v);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
