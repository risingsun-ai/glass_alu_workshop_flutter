import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';

/// Screen 5.1: Stock Inventory, QR Remnants & Inter-Branch Transfer (`/inventory/stock`).
class StockInventoryPage extends StatelessWidget {
  const StockInventoryPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StockInventoryCubit(client)..load(),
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
  String _typeFilter = 'ALL'; // ALL, FULL, REMNANT

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'AVAILABLE':
        return StatusTone.available;
      case 'RESERVED':
        return StatusTone.warning;
      case 'CONSUMED':
      case 'SCRAPPED':
        return StatusTone.occupied;
      default:
        return StatusTone.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<StockInventoryCubit>();

    return BlocConsumer<StockInventoryCubit, PaginatedState<StockItemDto>>(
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
        final items = state.items;
        if (_selected == null && items.isNotEmpty) {
          _selected = items.first;
        }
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
          header: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'WAREHOUSE & REMNANTS / LIVE LEDGER',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navInventoryStock,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              NeonButton(
                label: 'Add Stock Item',
                icon: Icons.add_box_outlined,
                variant: NeonButtonVariant.primary,
                dense: true,
                onPressed: () => _showStockModal(context, cubit),
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'On-Hand Units',
                value: '$totalOnHand',
                icon: Icons.inventory_2_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Reserved Units',
                value: '$totalReserved',
                icon: Icons.lock_outline,
                tone: StatusTone.warning,
              ),
              MetricCard(
                label: 'QR Remnants',
                value: '$remnantsCount',
                icon: Icons.qr_code_2,
                tone: StatusTone.available,
              ),
              MetricCard(
                label: 'WAC Valuation',
                value: '\$${totalValuation.toStringAsFixed(0)}',
                icon: Icons.attach_money,
                tone: StatusTone.available,
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final opt in const [
                      ('ALL', 'All Stock', null),
                      ('FULL', 'Full Sheets/Bars', false),
                      ('REMNANT', 'QR Remnants', true),
                    ]) ...[
                      ChipBadge(
                        label: opt.$2,
                        tone: StatusTone.cyan,
                        selected: _typeFilter == opt.$1,
                        onTap: () {
                          setState(() => _typeFilter = opt.$1);
                          cubit.setFilter('is_remnant', opt.$3);
                        },
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final item = items[i];
                          return ObsidianSelectableCard(
                            title: item.skuOrQr,
                            subtitle:
                                '${item.widthMm.toInt()} × ${item.heightMm.toInt()} mm',
                            badge: StatusBadge(
                              label: item.isRemnant ? 'REMNANT' : item.status,
                              tone: item.isRemnant
                                  ? StatusTone.cyan
                                  : _statusTone(item.status),
                            ),
                            trailingPrimary: '${item.quantityOnHand} pcs',
                            trailingSecondary:
                                'WAC \$${item.weightedAvgCost.toStringAsFixed(2)}',
                            footerLeft:
                                'Rack: ${item.rackLocation ?? 'Unassigned'}',
                            footerRight: 'Resv: ${item.quantityReserved}',
                            accentColor: item.isRemnant
                                ? AppPalette.primaryContainer
                                : AppPalette.statusAvailable,
                            selected: _selected?.id == item.id,
                            onTap: () => setState(() => _selected = item),
                          );
                        },
                      ),
              ),
            ],
          ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a stock item')),
                )
              : GlassPanel(
                  padding: const EdgeInsets.all(16),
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
                                _selected!.skuOrQr,
                                style: type.mono16BoldTight.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                              Text(
                                '${_selected!.widthMm.toInt()} × ${_selected!.heightMm.toInt()} mm • Rack ${_selected!.rackLocation ?? '-'}',
                                style: type.mono11.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              NeonButton(
                                label: 'Transfer Branch',
                                icon: Icons.swap_horiz,
                                dense: true,
                                onPressed: () => _showTransferDialog(
                                  context,
                                  cubit,
                                  _selected!,
                                ),
                              ),
                              NeonButton(
                                label: 'Edit',
                                icon: Icons.edit_outlined,
                                variant: NeonButtonVariant.primary,
                                dense: true,
                                onPressed: () => _showStockModal(
                                  context,
                                  cubit,
                                  existing: _selected,
                                ),
                              ),
                              NeonButton(
                                label: 'Scrap / Delete',
                                icon: Icons.delete_outline,
                                variant: NeonButtonVariant.danger,
                                dense: true,
                                onPressed: () async {
                                  final ok = await cubit
                                      .deleteStockItem(_selected!.id);
                                  if (ok && mounted) {
                                    setState(() => _selected = null);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          MetricCard(
                            label: 'On Hand',
                            value: '${_selected!.quantityOnHand}',
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Reserved',
                            value: '${_selected!.quantityReserved}',
                            tone: StatusTone.warning,
                          ),
                          MetricCard(
                            label: 'Sheet Cost',
                            value:
                                '\$${_selected!.costPerSheet.toStringAsFixed(2)}',
                            tone: StatusTone.neutral,
                          ),
                          MetricCard(
                            label: 'Weighted Avg Cost',
                            value:
                                '\$${_selected!.weightedAvgCost.toStringAsFixed(2)}',
                            tone: StatusTone.available,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Future<void> _showStockModal(
    BuildContext context,
    StockInventoryCubit cubit, {
    StockItemDto? existing,
  }) async {
    final skuCtrl = TextEditingController(
      text: existing?.skuOrQr ??
          'SKU-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
    );
    final wCtrl = TextEditingController(
      text: '${(existing?.widthMm ?? 2440).toInt()}',
    );
    final hCtrl = TextEditingController(
      text: '${(existing?.heightMm ?? 1220).toInt()}',
    );
    final qtyCtrl = TextEditingController(
      text: '${existing?.quantityOnHand ?? 10}',
    );
    final costCtrl = TextEditingController(
      text: (existing?.costPerSheet ?? 120).toStringAsFixed(2),
    );
    final rackCtrl = TextEditingController(
      text: existing?.rackLocation ?? 'A-01',
    );

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.chromePanel,
        title: Text(existing == null ? 'Add Stock Item' : 'Edit Stock Item'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: skuCtrl,
                  decoration: const InputDecoration(labelText: 'SKU / QR Code'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: wCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Width (mm)'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: hCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Height (mm)'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Qty On Hand'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Cost / Sheet'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: rackCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Rack Location'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (ok == true) {
      final payload = {
        'sku_or_qr': skuCtrl.text.trim(),
        'width_mm': double.tryParse(wCtrl.text) ?? 2440,
        'height_mm': double.tryParse(hCtrl.text) ?? 1220,
        'quantity_on_hand': int.tryParse(qtyCtrl.text) ?? 1,
        'cost_per_sheet': double.tryParse(costCtrl.text) ?? 0,
        'rack_location': rackCtrl.text.trim(),
      };
      if (existing == null) {
        final branches =
            (await widget.client.inventoryProcurement.listBranches()).data;
        final materials =
            (await widget.client.inventoryProcurement.listMaterials()).data;
        if (branches.isNotEmpty) payload['branch_id'] = branches.first.id;
        if (materials.isNotEmpty) payload['material_id'] = materials.first.id;
        await cubit.createStockItem(payload);
      } else {
        final updated = await cubit.updateStockItem(existing.id, payload);
        if (updated != null && mounted) setState(() => _selected = updated);
      }
    }
  }

  Future<void> _showTransferDialog(
    BuildContext context,
    StockInventoryCubit cubit,
    StockItemDto item,
  ) async {
    final branches =
        (await widget.client.inventoryProcurement.listBranches()).data;
    if (!context.mounted) return;
    String? toBranchId = branches
        .where((b) => b.id != item.branchId)
        .firstOrNull
        ?.id;
    final qtyCtrl = TextEditingController(text: '1');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: Text('Transfer ${item.skuOrQr}'),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: toBranchId,
                  decoration:
                      const InputDecoration(labelText: 'Destination Branch'),
                  items: branches
                      .where((b) => b.id != item.branchId)
                      .map(
                        (b) => DropdownMenuItem(
                          value: b.id,
                          child: Text(b.name),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => toBranchId = v),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Transfer'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && toBranchId != null) {
      final msg = await cubit.transferStock(
        fromBranchId: item.branchId,
        toBranchId: toBranchId!,
        stockItemId: item.id,
        quantity: int.tryParse(qtyCtrl.text) ?? 1,
        operatorId: 'supervisor',
      );
      if (msg != null && context.mounted) {
        AppSnack.show(context, msg, AppSnackSeverity.success);
      }
    }
  }
}
