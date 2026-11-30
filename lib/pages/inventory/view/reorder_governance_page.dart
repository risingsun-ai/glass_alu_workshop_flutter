import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.2: Reorder Governance & Par/Low-Stock Alerts (`/inventory/reorder`).
class ReorderGovernancePage extends StatelessWidget {
  const ReorderGovernancePage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ReorderGovernanceCubit(client)..load(),
      child: _ReorderGovernanceView(client: client),
    );
  }
}

class _ReorderGovernanceView extends StatefulWidget {
  const _ReorderGovernanceView({required this.client});
  final GlassAluApiClient client;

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

    return BlocConsumer<ReorderGovernanceCubit, ReorderState>(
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
        return Padding(
          padding: EdgeInsets.all(isPhone ? 12 : 16),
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
                        'REPLENISHMENT / PAR GOVERNANCE',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        l10n.navInventoryReorder,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedControl<int>(
                        selected: _tab,
                        onChanged: (v) => setState(() => _tab = v),
                        items: [
                          SegmentedItem(
                            value: 0,
                            label: 'Low-Stock Alerts (${state.alerts.length})',
                          ),
                          SegmentedItem(
                            value: 1,
                            label: 'Par Rules (${state.levels.length})',
                          ),
                        ],
                      ),
                      NeonButton(
                        label: 'Upsert Par Rule',
                        icon: Icons.add,
                        variant: NeonButtonVariant.primary,
                        dense: true,
                        onPressed: () => _showUpsertParDialog(context, cubit),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ObsidianKpiStrip(
                cards: [
                  MetricCard(
                    label: 'Critical Alerts',
                    value: '${state.alerts.length}',
                    icon: Icons.warning_amber_rounded,
                    tone: state.alerts.isNotEmpty
                        ? StatusTone.occupied
                        : StatusTone.available,
                  ),
                  MetricCard(
                    label: 'Configured Par Rules',
                    value: '${state.levels.length}',
                    icon: Icons.rule_outlined,
                    tone: StatusTone.cyan,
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
                        ? state.alerts.isEmpty
                            ? Center(
                                child: Text(
                                  'All stock levels are healthy above reorder points.',
                                  style: type.sans13.copyWith(
                                    color: AppPalette.statusAvailable,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: state.alerts.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, i) {
                                  final a = state.alerts[i];
                                  return GlassPanel(
                                    padding: const EdgeInsets.all(14),
                                    child: Wrap(
                                      spacing: 12,
                                      runSpacing: 8,
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                StatusBadge(
                                                  label: a.branchCode,
                                                  tone: StatusTone.cyan,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  '${a.materialCode} — ${a.materialName}',
                                                  style: type.sans14.copyWith(
                                                    color: AppPalette.onSurface,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Available: ${a.availableQty} • Reorder Pt: ${a.reorderPointQty} • Par: ${a.parLevelQty} • Supplier: ${a.preferredSupplierName ?? '-'}',
                                              style: type.mono11.copyWith(
                                                color:
                                                    AppPalette.onSurfaceVariant,
                                              ),
                                            ),
                                          ],
                                        ),
                                        NeonButton(
                                          label:
                                              'Create PO (${a.recommendedOrderQty})',
                                          icon: Icons.shopping_cart_outlined,
                                          variant: NeonButtonVariant.primary,
                                          dense: true,
                                          onPressed: () => context.go(
                                            '/procurement/orders/new?material_id=${a.materialId}&qty=${a.recommendedOrderQty}&branch_id=${a.branchId}',
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                        : ListView.separated(
                            itemCount: state.levels.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final lvl = state.levels[i];
                              return GlassPanel(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${lvl['material_name'] ?? lvl['material_id']} (${lvl['branch_code'] ?? lvl['branch_id']})',
                                            style: type.sans13.copyWith(
                                              color: AppPalette.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Reorder Point: ${lvl['reorder_point_qty']} • Par Level: ${lvl['par_level_qty']}',
                                            style: type.mono11.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppPalette.statusOccupied,
                                      ),
                                      onPressed: () => cubit.deleteReorderLevel(
                                        lvl['id']?.toString() ?? '',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showUpsertParDialog(
    BuildContext context,
    ReorderGovernanceCubit cubit,
  ) async {
    final branches =
        (await widget.client.inventoryProcurement.listBranches()).data;
    final materials =
        (await widget.client.inventoryProcurement.listMaterials()).data;
    if (!context.mounted) return;

    var branchId = branches.isNotEmpty ? branches.first.id : null;
    var materialId = materials.isNotEmpty ? materials.first.id : null;
    final reorderCtrl = TextEditingController(text: '10');
    final parCtrl = TextEditingController(text: '40');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: const Text('Upsert Par / Reorder Rule'),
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
                  controller: reorderCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Reorder Point Qty'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: parCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Par Level Qty'),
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
              child: const Text('Save Rule'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && branchId != null && materialId != null) {
      await cubit.upsertReorderLevel({
        'branch_id': branchId,
        'material_id': materialId,
        'reorder_point_qty': int.tryParse(reorderCtrl.text) ?? 10,
        'par_level_qty': int.tryParse(parCtrl.text) ?? 40,
      });
    }
  }
}
