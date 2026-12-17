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
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';

/// Branch Inventory, FIFO Cost Layers, QR Remnants & Inter-Branch Transfers (`/inventory/stock`).
class StockInventoryPage extends StatelessWidget {
  const StockInventoryPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final activeBranchId =
        context.read<BranchContextCubit>().state.activeBranchId;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              StockInventoryCubit(client, branchId: activeBranchId)..load(),
        ),
        BlocProvider(
          create: (_) => RemnantsCubit(client, branchId: activeBranchId)..load(),
        ),
      ],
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
  String _viewTab = 'INVENTORY'; // 'INVENTORY' | 'REMNANTS'
  BranchInventoryDto? _selectedItem;
  RemnantDto? _selectedRemnant;
  String _unitFilter = 'ALL';
  String _remnantStatusFilter = 'ALL';
  String _search = '';

  List<CostLayerDto> _costLayers = const [];
  bool _loadingLayers = false;
  String? _layersForId;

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

  Future<void> _fetchCostLayers(
    StockInventoryCubit cubit,
    String branchInventoryId,
  ) async {
    if (_layersForId == branchInventoryId && _loadingLayers) return;
    setState(() {
      _loadingLayers = true;
      _layersForId = branchInventoryId;
    });
    final layers = await cubit.loadCostLayers(branchInventoryId);
    if (!mounted || _layersForId != branchInventoryId) return;
    setState(() {
      _costLayers = layers;
      _loadingLayers = false;
    });
  }

  void _selectItem(StockInventoryCubit cubit, BranchInventoryDto item) {
    setState(() => _selectedItem = item);
    _fetchCostLayers(cubit, item.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<StockInventoryCubit>();
    final remnantsCubit = context.read<RemnantsCubit>();
    final branchState = context.watch<BranchContextCubit>().state;
    final branches = branchState.branches;

    return BlocListener<BranchContextCubit, BranchContextState>(
      listenWhen: (p, c) => p.activeBranchId != c.activeBranchId,
      listener: (_, bState) {
        cubit.syncBranch(bState.activeBranchId);
        remnantsCubit.syncBranch(bState.activeBranchId);
      },
      child: BlocConsumer<StockInventoryCubit,
          PaginatedState<BranchInventoryDto>>(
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
        builder: (context, invState) {
          return BlocConsumer<RemnantsCubit, PaginatedState<RemnantDto>>(
            listener: (context, rState) {
              if (rState.errorMessage != null) {
                AppSnack.show(
                  context,
                  rState.errorMessage!,
                  rState.errorSeverity ?? AppSnackSeverity.error,
                );
                remnantsCubit.clearError();
              }
            },
            builder: (context, remState) {
              final q = _search.trim().toLowerCase();
              final items = invState.items.where((i) {
                if (_unitFilter != 'ALL' && i.stockUnitType != _unitFilter) {
                  return false;
                }
                if (q.isEmpty) return true;
                return i.sku.toLowerCase().contains(q) ||
                    i.catalogItemName.toLowerCase().contains(q) ||
                    i.materialCode.toLowerCase().contains(q) ||
                    i.materialName.toLowerCase().contains(q) ||
                    (i.defaultRackLocation ?? '').toLowerCase().contains(q);
              }).toList();

              final remnants = remState.items.where((r) {
                if (q.isEmpty) return true;
                return r.qrCode.toLowerCase().contains(q) ||
                    r.materialCode.toLowerCase().contains(q) ||
                    r.materialName.toLowerCase().contains(q) ||
                    (r.rackLocation ?? '').toLowerCase().contains(q);
              }).toList();

              if (_selectedItem != null) {
                _selectedItem =
                    items.where((i) => i.id == _selectedItem!.id).firstOrNull;
              }
              if (_selectedItem == null && items.isNotEmpty) {
                _selectedItem = items.first;
                if (_layersForId != _selectedItem!.id) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _selectedItem != null) {
                      _fetchCostLayers(cubit, _selectedItem!.id);
                    }
                  });
                }
              }

              if (_selectedRemnant != null) {
                _selectedRemnant = remnants
                    .where((r) => r.id == _selectedRemnant!.id)
                    .firstOrNull;
              }
              _selectedRemnant ??= remnants.firstOrNull;

              final totalOnHand =
                  items.fold<int>(0, (s, i) => s + i.quantityOnHand);
              final totalReserved =
                  items.fold<int>(0, (s, i) => s + i.quantityReserved);
              final totalValuation = items.fold<double>(
                0,
                (s, i) => s + (i.quantityOnHand * i.weightedAvgCost),
              );
              final remnantsAvailable = remnants
                  .where((r) => r.status.toUpperCase() == 'AVAILABLE')
                  .length;

              final hasSelection = _viewTab == 'INVENTORY'
                  ? _selectedItem != null
                  : _selectedRemnant != null;

              return ObsidianMasterDetail(
                hasSelection: hasSelection,
                onBackToMaster: () => setState(() {
                  _selectedItem = null;
                  _selectedRemnant = null;
                }),
                header: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const InventorySubnavBar(currentRoute: '/inventory/stock'),
                    const SizedBox(height: 10),
                    ObsidianPageHeader(
                      breadcrumb:
                          'INVENTORY & CATALOG / BRANCH STOCK, FIFO COST LAYERS & QR REMNANTS',
                      title: l10n.navInventoryStock,
                      rbacPills: [
                        ObsidianRbacPill(
                          label: branchState.activeBranchId == null
                              ? 'SCOPE::ALL_BRANCHES'
                              : 'BRANCH::${branches.where((b) => b.id == branchState.activeBranchId).map((b) => b.code).firstOrNull ?? 'SCOPED'}',
                          color: AppPalette.primaryContainer,
                        ),
                      ],
                      actions: [
                        ChipBadge(
                          label: 'Branch Stock (${items.length})',
                          tone: StatusTone.cyan,
                          selected: _viewTab == 'INVENTORY',
                          onTap: () => setState(() => _viewTab = 'INVENTORY'),
                        ),
                        ChipBadge(
                          label: 'QR Remnants (${remnants.length})',
                          tone: StatusTone.available,
                          selected: _viewTab == 'REMNANTS',
                          onTap: () => setState(() => _viewTab = 'REMNANTS'),
                        ),
                        NeonButton(
                          label: 'Adjust / Opening Bal',
                          icon: Icons.tune_rounded,
                          variant: NeonButtonVariant.primary,
                          dense: true,
                          onPressed: () => _showAdjustInventoryModal(
                            context,
                            cubit,
                            branches,
                            branchState.activeBranchId,
                          ),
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
                      footerLeft: '${items.length} active catalog lots',
                      footerRight: 'SYNCED',
                      footerRightColor: AppPalette.statusAvailable,
                    ),
                    VitreousKpiItem(
                      label: l10n.invReservedAllocation,
                      value: '$totalReserved',
                      icon: Icons.lock_clock_outlined,
                      accentColor: AppPalette.statusWarning,
                      footerLeft: 'Allocated to active jobs/SOs',
                      footerRight: totalOnHand > 0
                          ? '${((totalReserved / totalOnHand) * 100).toStringAsFixed(1)}% Commit'
                          : '0.0% Commit',
                    ),
                    VitreousKpiItem(
                      label: l10n.invQrRemnantsManaged,
                      value: '$remnantsAvailable',
                      icon: Icons.crop_free,
                      accentColor: AppPalette.secondary,
                      footerLeft: '${remnants.length} total tracked offcuts',
                      footerRight: 'REMNANTS',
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
                      searchHint: _viewTab == 'INVENTORY'
                          ? l10n.invSearchStockHint
                          : 'Search remnant QR, material code, rack...',
                      onSearchChanged: (v) => setState(() => _search = v),
                      onRefresh: () {
                        if (_viewTab == 'INVENTORY') {
                          cubit.load();
                        } else {
                          remnantsCubit.load();
                        }
                      },
                      filterChips: _viewTab == 'INVENTORY'
                          ? [
                              for (final ut in const [
                                'ALL',
                                'SHEET2D',
                                'PROFILE1D',
                                'PIECE_UNIT',
                              ])
                                ChipBadge(
                                  label: ut,
                                  tone: StatusTone.cyan,
                                  selected: _unitFilter == ut,
                                  onTap: () => setState(() => _unitFilter = ut),
                                ),
                            ]
                          : [
                              for (final st in const [
                                'ALL',
                                'AVAILABLE',
                                'RESERVED',
                                'CONSUMED',
                                'SCRAPPED',
                              ])
                                ChipBadge(
                                  label: st,
                                  tone: st == 'AVAILABLE'
                                      ? StatusTone.available
                                      : st == 'RESERVED'
                                          ? StatusTone.warning
                                          : StatusTone.cyan,
                                  selected: _remnantStatusFilter == st,
                                  onTap: () {
                                    setState(() => _remnantStatusFilter = st);
                                    remnantsCubit.setFilter(
                                      'status',
                                      st == 'ALL' ? null : st,
                                    );
                                  },
                                ),
                            ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: _viewTab == 'INVENTORY'
                          ? _buildInventoryList(
                              type,
                              invState,
                              items,
                              branches,
                              cubit,
                            )
                          : _buildRemnantsList(
                              type,
                              remState,
                              remnants,
                              branches,
                            ),
                    ),
                  ],
                ),
                detail: _viewTab == 'INVENTORY'
                    ? (_selectedItem == null
                        ? const SizedBox.shrink()
                        : _buildInventoryInspector(
                            context,
                            _selectedItem!,
                            cubit,
                            branches,
                          ))
                    : (_selectedRemnant == null
                        ? const SizedBox.shrink()
                        : _buildRemnantInspector(
                            context,
                            _selectedRemnant!,
                            remnantsCubit,
                            branches,
                          )),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInventoryList(
    AppTypography type,
    PaginatedState<BranchInventoryDto> state,
    List<BranchInventoryDto> items,
    List<BranchDto> branches,
    StockInventoryCubit cubit,
  ) {
    if (state.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No branch inventory rows match the active branch & filters.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final item = items[idx];
        final selected = _selectedItem?.id == item.id;
        final branchCode = item.branchCode.isNotEmpty
            ? item.branchCode
            : branches
                    .where((b) => b.id == item.branchId)
                    .map((b) => b.code)
                    .firstOrNull ??
                item.branchId;
        final ratio = item.quantityOnHand > 0
            ? (item.availableQty / item.quantityOnHand).clamp(0.0, 1.0)
            : 0.0;
        final statusLabel = item.availableQty > 0
            ? 'AVAILABLE'
            : (item.quantityReserved > 0 ? 'RESERVED' : 'DEPLETED');

        return VitreousSelectableCard(
          selected: selected,
          accentColor: _statusAccent(statusLabel),
          onTap: () => _selectItem(cubit, item),
          primaryCode: item.sku,
          branchPill: branchCode,
          title:
              '${item.catalogItemName.isNotEmpty ? item.catalogItemName : item.materialName} • Rack: ${item.defaultRackLocation ?? 'UNASSIGNED'}',
          trailingValue: '\$${item.weightedAvgCost.toStringAsFixed(2)}',
          statusBadge: StatusBadge(
            label: item.stockUom,
            tone: _statusTone(statusLabel),
          ),
          progressRatio: ratio,
          progressLeft: 'AVAILABILITY',
          progressRight: '${item.availableQty} / ${item.quantityOnHand} UNITS',
        );
      },
    );
  }

  Widget _buildRemnantsList(
    AppTypography type,
    PaginatedState<RemnantDto> state,
    List<RemnantDto> remnants,
    List<BranchDto> branches,
  ) {
    if (state.isLoading && remnants.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (remnants.isEmpty) {
      return Center(
        child: Text(
          'No QR remnants match the active branch & status filter.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return ListView.separated(
      itemCount: remnants.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, idx) {
        final r = remnants[idx];
        final selected = _selectedRemnant?.id == r.id;
        final branchCode = r.branchCode.isNotEmpty
            ? r.branchCode
            : branches
                    .where((b) => b.id == r.branchId)
                    .map((b) => b.code)
                    .firstOrNull ??
                r.branchId;
        final dim = r.widthMm > 0
            ? '${r.widthMm.toStringAsFixed(0)}×${r.heightMm.toStringAsFixed(0)} mm'
            : '${r.lengthMm.toStringAsFixed(0)} mm';

        return VitreousSelectableCard(
          selected: selected,
          accentColor: _statusAccent(r.status),
          onTap: () => setState(() => _selectedRemnant = r),
          primaryCode: r.qrCode,
          branchPill: branchCode,
          title: 'Rack: ${r.rackLocation ?? 'UNASSIGNED'} • $dim',
          trailingValue: '\$${r.valuationCost.toStringAsFixed(2)}',
          statusBadge: StatusBadge(
            label: r.status,
            tone: _statusTone(r.status),
          ),
        );
      },
    );
  }

  Widget _buildInventoryInspector(
    BuildContext context,
    BranchInventoryDto item,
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
    final statusLabel = item.availableQty > 0
        ? 'AVAILABLE'
        : (item.quantityReserved > 0 ? 'RESERVED' : 'DEPLETED');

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
                        item.sku,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (item.catalogItemName.isNotEmpty)
                        Text(
                          item.catalogItemName,
                          style: type.sans13.copyWith(
                            color: AppPalette.onSurfaceVariant,
                          ),
                        ),
                      const SizedBox(height: 2),
                      Text(
                        '$branchName • Rack: ${item.defaultRackLocation ?? 'UNASSIGNED'}',
                        style: type.mono11.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: statusLabel,
                  tone: _statusTone(statusLabel),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SheetFootprintPreview(item: item),
            const SizedBox(height: 16),
            _specGrid(context, [
              ('On-Hand Qty', '${item.quantityOnHand} ${item.stockUom}'),
              ('Reserved Qty', '${item.quantityReserved}'),
              ('Unreserved Available', '${item.availableQty}'),
              (
                'Moving WAC / Unit',
                '\$${item.weightedAvgCost.toStringAsFixed(2)}',
              ),
              (
                'Total Line Value',
                '\$${(item.quantityOnHand * item.weightedAvgCost).toStringAsFixed(2)}',
              ),
              ('Material', materialLabel),
              if (item.materialCategory.isNotEmpty)
                ('Category', item.materialCategory),
              ('Valuation', item.valuationMethod),
            ]),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                  'FIFO COST LAYERS',
                  style: type.mono11Bold.copyWith(
                    color: AppPalette.primaryContainer,
                  ),
                ),
                const Spacer(),
                if (_loadingLayers)
                  const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  IconButton(
                    iconSize: 16,
                    tooltip: 'Refresh Cost Layers',
                    onPressed: () => _fetchCostLayers(cubit, item.id),
                    icon: const Icon(
                      Icons.refresh,
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (!_loadingLayers && _costLayers.isEmpty)
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Text(
                  'No open FIFO cost layers for this branch lot.',
                  style:
                      type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
                ),
              )
            else
              Column(
                children: _costLayers
                    .take(6)
                    .map(
                      (layer) => Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppPalette.glassStroke),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              layer.receivedAt.length >= 10
                                  ? layer.receivedAt.substring(0, 10)
                                  : layer.receivedAt,
                              style: type.mono10.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${layer.remainingQty} / ${layer.originalQty} rem',
                              style: type.mono11Bold.copyWith(
                                color: AppPalette.onSurface,
                              ),
                            ),
                            Text(
                              '\$${layer.unitCost.toStringAsFixed(2)}',
                              style: type.mono11Bold.copyWith(
                                color: AppPalette.statusAvailable,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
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
                            catalogItemId: item.catalogItemId,
                            quantity: res.quantity,
                            notes: res.notes,
                          );
                          if (receipt != null && context.mounted) {
                            AppSnack.show(
                              context,
                              'Transferred ${receipt.transferredQty} units (${receipt.transferNumber}) @ \$${receipt.unitValuationCost.toStringAsFixed(2)} WAC.',
                              AppSnackSeverity.success,
                            );
                          }
                        },
                ),
                NeonButton(
                  label: AppLocalizations.of(context).invAdjustQtyRack,
                  icon: Icons.edit_outlined,
                  variant: NeonButtonVariant.ghost,
                  onPressed: () => _showAdjustInventoryModal(
                    context,
                    cubit,
                    branches,
                    item.branchId,
                    prefillCatalogItemId: item.catalogItemId,
                    prefillSku: item.sku,
                    prefillRack: item.defaultRackLocation,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemnantInspector(
    BuildContext context,
    RemnantDto remnant,
    RemnantsCubit remnantsCubit,
    List<BranchDto> branches,
  ) {
    final type = context.type;
    final branchName = remnant.branchName.isNotEmpty
        ? (remnant.branchCode.isNotEmpty
            ? '${remnant.branchCode} — ${remnant.branchName}'
            : remnant.branchName)
        : branches
                .where((b) => b.id == remnant.branchId)
                .map((b) => '${b.code} — ${b.name}')
                .firstOrNull ??
            remnant.branchId;
    final materialLabel = remnant.materialCode.isNotEmpty
        ? '${remnant.materialCode}${remnant.materialName.isNotEmpty ? ' — ${remnant.materialName}' : ''}'
        : remnant.materialId;
    final isAvailable = remnant.status.toUpperCase() == 'AVAILABLE';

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
                        remnant.qrCode,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$branchName • Rack: ${remnant.rackLocation ?? 'UNASSIGNED'}',
                        style: type.mono11.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: remnant.status,
                  tone: _statusTone(remnant.status),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SheetFootprintPreview(remnant: remnant),
            const SizedBox(height: 16),
            _specGrid(context, [
              ('Width', '${remnant.widthMm.toStringAsFixed(0)} mm'),
              ('Height', '${remnant.heightMm.toStringAsFixed(0)} mm'),
              if (remnant.lengthMm > 0)
                ('Length', '${remnant.lengthMm.toStringAsFixed(0)} mm'),
              (
                'Valuation Cost',
                '\$${remnant.valuationCost.toStringAsFixed(2)}',
              ),
              ('Material', materialLabel),
              ('Rack Location', remnant.rackLocation ?? 'UNASSIGNED'),
              if (remnant.parentLayoutId != null)
                ('Parent Layout', remnant.parentLayoutId!),
            ]),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                NeonButton(
                  label: 'Transfer Remnant',
                  icon: Icons.compare_arrows_rounded,
                  variant: NeonButtonVariant.primary,
                  onPressed: !isAvailable || branches.length < 2
                      ? null
                      : () async {
                          final res = await showStockTransferModal(
                            context: context,
                            remnant: remnant,
                            branches: branches,
                          );
                          if (res == null || !context.mounted) return;
                          final receipt = await remnantsCubit.transferRemnant(
                            fromBranchId: remnant.branchId,
                            toBranchId: res.toBranchId,
                            remnantId: remnant.id,
                            notes: res.notes,
                          );
                          if (receipt != null && context.mounted) {
                            AppSnack.show(
                              context,
                              'Transferred remnant ${remnant.qrCode} (${receipt.transferNumber}).',
                              AppSnackSeverity.success,
                            );
                          }
                        },
                ),
                NeonButton(
                  label: 'Scrap Remnant',
                  icon: Icons.delete_sweep_outlined,
                  variant: NeonButtonVariant.danger,
                  onPressed: !isAvailable
                      ? null
                      : () => _showScrapRemnantModal(
                            context,
                            remnantsCubit,
                            remnant,
                          ),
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
                    style: type.mono9.copyWith(
                      color: AppPalette.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    r.$2,
                    style: type.mono12Bold.copyWith(
                      color: AppPalette.onSurface,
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

  Future<void> _showAdjustInventoryModal(
    BuildContext context,
    StockInventoryCubit cubit,
    List<BranchDto> branches,
    String? initialBranchId, {
    String? prefillCatalogItemId,
    String? prefillSku,
    String? prefillRack,
  }) async {
    List<CatalogItemDto> catalogItems = const [];
    if (prefillCatalogItemId == null) {
      try {
        final page = await widget.client.catalogUom
            .listCatalogItems(page: const PageFilterQuery(limit: 100));
        catalogItems = page.data;
      } catch (_) {}
    }
    if (!context.mounted) return;

    String? branchId = initialBranchId ?? branches.firstOrNull?.id;
    String? catalogItemId = prefillCatalogItemId ?? catalogItems.firstOrNull?.id;
    final deltaCtrl = TextEditingController(text: '1');
    final costCtrl = TextEditingController();
    final rackCtrl = TextEditingController(text: prefillRack ?? '');
    final reasonCtrl = TextEditingController();
    bool isOpeningBalance = false;
    String? errorText;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: prefillSku != null
              ? 'Adjust Inventory: $prefillSku'
              : 'Adjust Branch Inventory',
          subtitle: 'Cycle count adjustment or opening stock balance.',
          icon: Icons.tune_rounded,
          endpointTag: 'POST /api/branch-inventory/adjust',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Apply Adjustment',
          primaryIcon: Icons.check_circle_outline,
          onPrimary: () async {
            final delta = int.tryParse(deltaCtrl.text.trim()) ?? 0;
            final reason = reasonCtrl.text.trim();
            if (catalogItemId == null || catalogItemId!.isEmpty) {
              setModalState(() => errorText = 'Select a catalog item.');
              return;
            }
            if (delta == 0) {
              setModalState(
                () => errorText = 'Quantity delta must be non-zero (+/-).',
              );
              return;
            }
            if (reason.isEmpty) {
              setModalState(() => errorText = 'Audit reason is required.');
              return;
            }
            final updated = await cubit.adjustInventory(
              AdjustBranchInventoryReq(
                branchId: branchId,
                catalogItemId: catalogItemId!,
                quantityDelta: delta,
                unitCost: double.tryParse(costCtrl.text.trim()),
                rackLocation:
                    rackCtrl.text.trim().isEmpty ? null : rackCtrl.text.trim(),
                isOpeningBalance: isOpeningBalance,
                reason: reason,
              ),
            );
            if (updated != null && ctx.mounted) {
              Navigator.of(ctx).pop();
              if (_selectedItem?.id == updated.id) {
                _fetchCostLayers(cubit, updated.id);
              }
            }
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (branches.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: branchId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: branches
                      .map(
                        (b) => DropdownMenuItem(
                          value: b.id,
                          child: Text('${b.code} — ${b.name}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setModalState(() => branchId = v),
                ),
              const SizedBox(height: 10),
              if (prefillCatalogItemId == null && catalogItems.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: catalogItemId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Catalog Item'),
                  items: catalogItems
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
                  onChanged: (v) => setModalState(() => catalogItemId = v),
                ),
              if (prefillCatalogItemId == null) const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: deltaCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Quantity Delta (+/-)',
                        hintText: 'e.g. 5 or -2',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: costCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Unit Cost (for +)',
                        hintText: 'Optional',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: rackCtrl,
                decoration: const InputDecoration(
                  labelText: 'Rack Location (optional)',
                  hintText: 'e.g. RACK-A2',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                decoration: InputDecoration(
                  labelText: 'Audit Reason *',
                  hintText: 'Physical cycle count / Opening balance',
                  errorText: errorText,
                ),
                onChanged: (_) => setModalState(() => errorText = null),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Record as Opening Balance'),
                value: isOpeningBalance,
                onChanged: (v) => setModalState(() => isOpeningBalance = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showScrapRemnantModal(
    BuildContext context,
    RemnantsCubit cubit,
    RemnantDto remnant,
  ) async {
    final reasonCtrl = TextEditingController();
    String? errorText;
    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Scrap Remnant ${remnant.qrCode}',
          subtitle:
              'Writes off valuation (\$${remnant.valuationCost.toStringAsFixed(2)}) and marks remnant SCRAPPED.',
          icon: Icons.delete_sweep_outlined,
          endpointTag: 'POST /api/remnants/${remnant.id}/scrap',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Confirm Scrap',
          primaryIcon: Icons.warning_amber_rounded,
          onPrimary: () async {
            final reason = reasonCtrl.text.trim();
            if (reason.isEmpty) {
              setModalState(() => errorText = 'Scrap reason is required.');
              return;
            }
            final res = await cubit.scrapRemnant(remnant.id, reason);
            if (res != null && ctx.mounted) {
              Navigator.of(ctx).pop();
            }
          },
          body: TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'Scrap Reason *',
              hintText: 'Edge crack / contaminated surface',
              errorText: errorText,
            ),
            onChanged: (_) => setModalState(() => errorText = null),
          ),
        ),
      ),
    );
  }
}
