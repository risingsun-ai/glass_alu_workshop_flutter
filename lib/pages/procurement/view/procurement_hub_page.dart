import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.3: Procurement Hub — Purchase Orders, GRN Dock & Cash & Carry (`/procurement`).
class ProcurementHubPage extends StatelessWidget {
  const ProcurementHubPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(),
      child: _ProcurementHubView(client: client),
    );
  }
}

class _ProcurementHubView extends StatefulWidget {
  const _ProcurementHubView({required this.client});
  final GlassAluApiClient client;

  @override
  State<_ProcurementHubView> createState() => _ProcurementHubViewState();
}

class _ProcurementHubViewState extends State<_ProcurementHubView> {
  Map<String, dynamic>? _selectedPo;
  String _statusFilter = 'ALL';

  StatusTone _statusTone(String status) {
    switch (status.toUpperCase()) {
      case 'RECEIVED':
      case 'APPROVED':
        return StatusTone.available;
      case 'CANCELLED':
        return StatusTone.occupied;
      case 'PARTIAL':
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
        return AppPalette.statusWarning;
      default:
        return AppPalette.primaryContainer;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();

    return BlocConsumer<ProcurementCubit, ProcurementState>(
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
        final pos = state.purchaseOrders.where((p) {
          if (_statusFilter == 'ALL') return true;
          return p['status']?.toString().toUpperCase() == _statusFilter;
        }).toList();

        if (_selectedPo == null && pos.isNotEmpty) {
          _selectedPo = pos.first;
        }

        final totalValue = state.purchaseOrders.fold<double>(
          0,
          (s, p) => s + ((p['total_amount'] as num?)?.toDouble() ?? 0),
        );
        final openCount = state.purchaseOrders
            .where((p) =>
                p['status'] == 'DRAFT' ||
                p['status'] == 'APPROVED' ||
                p['status'] == 'PARTIAL')
            .length;

        return ObsidianMasterDetail(
          hasSelection: _selectedPo != null,
          onBackToMaster: () => setState(() => _selectedPo = null),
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
                    'PROCUREMENT / PURCHASING & RECEIVING',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navProcurement,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  NeonButton(
                    label: 'Cash & Carry',
                    icon: Icons.point_of_sale,
                    dense: true,
                    onPressed: () => _showCashAndCarryDialog(context, cubit),
                  ),
                  NeonButton(
                    label: 'New PO',
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => context.go('/procurement/orders/new'),
                  ),
                ],
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'Purchase Orders',
                value: '${state.purchaseOrders.length}',
                icon: Icons.shopping_bag_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Open / Receiving',
                value: '$openCount',
                icon: Icons.local_shipping_outlined,
                tone: StatusTone.warning,
              ),
              MetricCard(
                label: 'Total PO Spend',
                value: '\$${totalValue.toStringAsFixed(0)}',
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
                    for (final st in const [
                      'ALL',
                      'DRAFT',
                      'APPROVED',
                      'PARTIAL',
                      'RECEIVED',
                      'CANCELLED',
                    ]) ...[
                      ChipBadge(
                        label: st,
                        tone: st == 'ALL' ? StatusTone.cyan : _statusTone(st),
                        selected: _statusFilter == st,
                        onTap: () => setState(() => _statusFilter = st),
                      ),
                      const SizedBox(width: 6),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && state.purchaseOrders.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: pos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final po = pos[i];
                          final st = po['status']?.toString() ?? 'DRAFT';
                          final total =
                              ((po['total_amount'] ?? 0) as num).toDouble();
                          return ObsidianSelectableCard(
                            title: po['po_number']?.toString() ?? 'PO',
                            subtitle: po['supplier_name']?.toString() ??
                                po['supplier_id']?.toString() ??
                                '',
                            badge: StatusBadge(
                              label: st,
                              tone: _statusTone(st),
                            ),
                            trailingPrimary: '\$${total.toStringAsFixed(2)}',
                            trailingSecondary:
                                po['branch_name']?.toString() ?? '',
                            footerLeft:
                                'Lines: ${(po['lines'] as List?)?.length ?? 0}',
                            footerRight: po['expected_date']?.toString() ?? '',
                            accentColor: _statusAccent(st),
                            selected: _selectedPo?['id'] == po['id'],
                            onTap: () async {
                              setState(() => _selectedPo = po);
                              final detail = await cubit.getPurchaseOrderDetail(
                                po['id']?.toString() ?? '',
                              );
                              if (detail != null && mounted) {
                                setState(() => _selectedPo = detail);
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          detail: _selectedPo == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a purchase order')),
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
                                _selectedPo!['po_number']?.toString() ?? 'PO',
                                style: type.mono16BoldTight.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                              Text(
                                _selectedPo!['supplier_name']?.toString() ??
                                    _selectedPo!['supplier_id']?.toString() ??
                                    '',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (_selectedPo!['status'] == 'DRAFT')
                                NeonButton(
                                  label: 'Approve PO',
                                  icon: Icons.verified_outlined,
                                  variant: NeonButtonVariant.primary,
                                  dense: true,
                                  onPressed: () => cubit.approvePo(
                                    _selectedPo!['id']?.toString() ?? '',
                                  ),
                                ),
                              if (_selectedPo!['status'] == 'APPROVED' ||
                                  _selectedPo!['status'] == 'PARTIAL')
                                NeonButton(
                                  label: 'Receive Goods (GRN)',
                                  icon: Icons.local_shipping_outlined,
                                  variant: NeonButtonVariant.primary,
                                  dense: true,
                                  onPressed: () => context.go(
                                    '/procurement/grn/receive?po_id=${_selectedPo!['id']}',
                                  ),
                                ),
                              if (_selectedPo!['status'] != 'CANCELLED' &&
                                  _selectedPo!['status'] != 'RECEIVED')
                                NeonButton(
                                  label: 'Cancel PO',
                                  icon: Icons.cancel_outlined,
                                  variant: NeonButtonVariant.danger,
                                  dense: true,
                                  onPressed: () => cubit.cancelPo(
                                    _selectedPo!['id']?.toString() ?? '',
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'PO LINE ITEMS',
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          itemCount:
                              ((_selectedPo!['lines'] as List?) ?? const [])
                                  .length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppPalette.glassStroke,
                          ),
                          itemBuilder: (_, i) {
                            final l = (_selectedPo!['lines'] as List)[i]
                                as Map<String, dynamic>;
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                l['material_name']?.toString() ??
                                    l['material_id']?.toString() ??
                                    'Material',
                                style: type.sans12.copyWith(
                                  color: AppPalette.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                'Ordered: ${l['ordered_qty']} • Received: ${l['received_qty'] ?? 0}',
                                style: type.mono10.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                              trailing: Text(
                                '\$${((l['unit_cost'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                                style: type.mono12.copyWith(
                                  color: AppPalette.primaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Future<void> _showCashAndCarryDialog(
    BuildContext context,
    ProcurementCubit cubit,
  ) async {
    final branches =
        (await widget.client.inventoryProcurement.listBranches()).data;
    final materials =
        (await widget.client.inventoryProcurement.listMaterials()).data;
    if (!context.mounted) return;
    var branchId = branches.isNotEmpty ? branches.first.id : null;
    var materialId = materials.isNotEmpty ? materials.first.id : null;
    final qtyCtrl = TextEditingController(text: '2');
    final costCtrl = TextEditingController(text: '90');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: const Text('Cash & Carry Walk-In Receipt'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (branches.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: branchId,
                    decoration: const InputDecoration(labelText: 'Branch'),
                    items: branches
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(b.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => branchId = v),
                  ),
                const SizedBox(height: 8),
                if (materials.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: materialId,
                    decoration: const InputDecoration(labelText: 'Material'),
                    items: materials
                        .map(
                          (m) => DropdownMenuItem(
                            value: m.id,
                            child: Text(m.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => materialId = v),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: costCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Unit Cost'),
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
              child: const Text('Process Cash Tender'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && branchId != null && materialId != null) {
      await cubit.processCashAndCarry({
        'branch_id': branchId,
        'material_id': materialId,
        'quantity': int.tryParse(qtyCtrl.text) ?? 1,
        'unit_cost': double.tryParse(costCtrl.text) ?? 0,
        'payment_method': 'CASH',
        'operator_id': 'supervisor',
      });
    }
  }
}
