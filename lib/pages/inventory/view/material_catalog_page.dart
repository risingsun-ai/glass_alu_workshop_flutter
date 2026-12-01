import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/material_catalog_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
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

/// Multi-Type Material Catalog (`/inventory/materials`).
/// Covers SHEET_2D, PROFILE_1D, PIECE_UNIT, LINEAR_M, and ROLL_M2.
class MaterialCatalogPage extends StatelessWidget {
  const MaterialCatalogPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MaterialCatalogCubit(client)..load(),
      child: const _MaterialCatalogView(),
    );
  }
}

class _MaterialCatalogView extends StatefulWidget {
  const _MaterialCatalogView();

  @override
  State<_MaterialCatalogView> createState() => _MaterialCatalogViewState();
}

class _MaterialCatalogViewState extends State<_MaterialCatalogView> {
  MaterialDto? _selected;

  static const _unitTypes = [
    'SHEET_2D',
    'PROFILE_1D',
    'PIECE_UNIT',
    'LINEAR_M',
    'ROLL_M2',
  ];

  StatusTone _unitTone(String unitType) {
    switch (unitType) {
      case 'SHEET_2D':
        return StatusTone.cyan;
      case 'PROFILE_1D':
        return StatusTone.available;
      case 'PIECE_UNIT':
        return StatusTone.warning;
      default:
        return StatusTone.cyan;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cubit = context.read<MaterialCatalogCubit>();

    return BlocConsumer<MaterialCatalogCubit, MaterialCatalogState>(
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
        final items = state.filteredMaterials;
        if (_selected != null) {
          _selected = items.where((m) => m.id == _selected!.id).firstOrNull;
        }
        _selected ??= items.firstOrNull;

        final sheetsCount =
            state.materials.where((m) => m.stockUnitType == 'SHEET_2D').length;
        final profilesCount =
            state.materials.where((m) => m.stockUnitType == 'PROFILE_1D').length;
        final hardwareCount =
            state.materials.where((m) => m.stockUnitType == 'PIECE_UNIT').length;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InventorySubnavBar(currentRoute: '/inventory/materials'),
              const SizedBox(height: 10),
              ObsidianPageHeader(
                breadcrumb: 'INVENTORY & CATALOG / MULTI-TYPE MATERIAL PHYSICS',
                title: 'Material Catalog',
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'WEIGHTED_AVG VALUATION',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                actions: [
                  NeonButton(
                    label: 'Register Material',
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _showCreateMaterialModal(context, cubit),
                  ),
                ],
              ),
            ],
          ),
          kpiStrip: VitreousKpiGrid(
            items: [
              VitreousKpiItem(
                label: 'Total SKUs',
                value: '${state.materials.length}',
                icon: Icons.layers_outlined,
                accentColor: AppPalette.primaryContainer,
                footerLeft: 'Multi-type material catalog',
                footerRight: 'WAC',
              ),
              VitreousKpiItem(
                label: '2D Sheets',
                value: '$sheetsCount',
                icon: Icons.crop_square,
                accentColor: AppPalette.primary,
                footerLeft: 'Jumbo float & ACP',
                footerRight: 'SHEET_2D',
              ),
              VitreousKpiItem(
                label: '1D Profiles',
                value: '$profilesCount',
                icon: Icons.straighten,
                accentColor: AppPalette.statusAvailable,
                footerLeft: '6000mm extrusions',
                footerRight: 'PROFILE_1D',
              ),
              VitreousKpiItem(
                label: 'Hardware / Pieces',
                value: '$hardwareCount',
                icon: Icons.hardware_outlined,
                accentColor: AppPalette.statusWarning,
                footerLeft: 'Sealants & fittings',
                footerRight: 'PIECE_UNIT',
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianFilterBar(
                searchHint: 'Search code (GL-6MM-CLR), name, category...',
                onSearchChanged: cubit.setSearchQuery,
                onRefresh: cubit.load,
                filterChips: [
                  ChipBadge(
                    label: 'All Types',
                    tone: StatusTone.cyan,
                    selected: state.unitTypeFilter == null,
                    onTap: () => cubit.setUnitTypeFilter(null),
                  ),
                  for (final ut in _unitTypes)
                    ChipBadge(
                      label: ut,
                      tone: _unitTone(ut),
                      selected: state.unitTypeFilter == ut,
                      onTap: () => cubit.setUnitTypeFilter(ut),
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
                              'No materials match the filter.',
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
                              final m = items[idx];
                              return VitreousSelectableCard(
                                selected: _selected?.id == m.id,
                                accentColor: AppPalette.primaryContainer,
                                onTap: () => setState(() => _selected = m),
                                primaryCode: m.code,
                                branchPill: m.category,
                                title: m.name,
                                trailingValue:
                                    '\$${m.unitCostPerM2.toStringAsFixed(2)}',
                                statusBadge: StatusBadge(
                                  label: m.stockUnitType,
                                  tone: _unitTone(m.stockUnitType),
                                ),
                                progressLeft: 'Thickness: ${m.thicknessMm} mm',
                                progressRight: m.valuationMethod,
                              );
                            },
                          ),
              ),
            ],
          ),
          detail: _selected == null
              ? const SizedBox.shrink()
              : _buildInspector(context, cubit, _selected!),
        );
      },
    );
  }

  Widget _buildInspector(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialDto m,
  ) {
    final type = context.type;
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
                      m.name,
                      style: type.sans18.copyWith(
                        color: AppPalette.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${m.code} • ${m.category}',
                      style: type.mono12.copyWith(
                        color: AppPalette.primaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: m.stockUnitType,
                tone: _unitTone(m.stockUnitType),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _specCard(context, 'Unit Cost / m²', '\$${m.unitCostPerM2.toStringAsFixed(2)}'),
              _specCard(context, 'Thickness', '${m.thicknessMm} mm'),
              _specCard(context, 'Default Length', '${m.defaultLengthMm} mm'),
              _specCard(context, 'Valuation', m.valuationMethod),
            ],
          ),
          const Spacer(),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              NeonButton(
                label: 'Edit Physics & Cost',
                icon: Icons.edit_outlined,
                variant: NeonButtonVariant.ghost,
                onPressed: () => _showEditMaterialModal(context, cubit, m),
              ),
              NeonButton(
                label: 'Delete Material',
                icon: Icons.delete_outline,
                variant: NeonButtonVariant.danger,
                onPressed: () async {
                  final ok = await ObsidianConfirmModal.show(
                    context,
                    title: 'Delete Material?',
                    message: 'Remove ${m.code} (${m.name}) from catalog?',
                    confirmLabel: 'Delete',
                    isDanger: true,
                  );
                  if (ok) await cubit.deleteMaterial(m.id);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _specCard(BuildContext context, String label, String value) {
    final type = context.type;
    return Container(
      width: 170,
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
            label.toUpperCase(),
            style: type.mono10.copyWith(color: AppPalette.outline),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: type.mono12Bold.copyWith(
              color: AppPalette.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCreateMaterialModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
  ) async {
    final codeCtrl = TextEditingController(text: 'GL-6MM-CLR');
    final nameCtrl = TextEditingController();
    final catCtrl = TextEditingController(text: 'GLASS');
    final thickCtrl = TextEditingController(text: '6.0');
    final lenCtrl = TextEditingController(text: '3210');
    final profileHeightCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '24.50');
    final kerfCtrl = TextEditingController(text: '0.0');
    final bMinCtrl = TextEditingController(text: '15.0');
    String unitType = 'SHEET_2D';
    String valuationMethod = 'WEIGHTED_AVG';
    bool isDirectional = false;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: 'Register Multi-Type Material',
          subtitle: 'Define physical cutting constraints & WAC valuation',
          icon: Icons.layers_outlined,
          endpointTag: 'POST /api/materials',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Register Material',
          onPrimary: () async {
            final ok = await cubit.createMaterial(
              CreateMaterialReq(
                code: codeCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                category: catCtrl.text.trim(),
                stockUnitType: unitType,
                thicknessMm: double.tryParse(thickCtrl.text) ?? 0,
                defaultLengthMm: lenCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(lenCtrl.text),
                profileHeightMm: profileHeightCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(profileHeightCtrl.text),
                unitCostPerM2: double.tryParse(costCtrl.text) ?? 0,
                valuationMethod: valuationMethod,
                defaultKerfMm: kerfCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(kerfCtrl.text),
                defaultBMinMm: bMinCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(bMinCtrl.text),
                isDirectional: isDirectional,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(labelText: 'SKU Code'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: unitType,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration:
                          const InputDecoration(labelText: 'Stock Unit Type'),
                      items: _unitTypes
                          .map((u) => DropdownMenuItem(
                                value: u,
                                child: Text(u, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => unitType = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Material Name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: catCtrl,
                      decoration: const InputDecoration(labelText: 'Category'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Unit Cost / m²'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: valuationMethod,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration:
                          const InputDecoration(labelText: 'Valuation Method'),
                      items: const ['WEIGHTED_AVG', 'FIFO', 'STANDARD']
                          .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text(m, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => valuationMethod = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: thickCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Thickness (mm)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: lenCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Default Length (mm)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: profileHeightCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Profile Height (mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: kerfCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Default Kerf (mm)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: bMinCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                          labelText: 'Default b_min (mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Directional Coating (Lock 90° Rotation)'),
                value: isDirectional,
                onChanged: (v) => setState(() => isDirectional = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showEditMaterialModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialDto m,
  ) async {
    final nameCtrl = TextEditingController(text: m.name);
    final costCtrl =
        TextEditingController(text: m.unitCostPerM2.toStringAsFixed(2));
    final kerfCtrl = TextEditingController();
    final bMinCtrl = TextEditingController();
    bool isDirectional = false;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: 'Edit Material',
          subtitle: m.code,
          icon: Icons.edit_outlined,
          endpointTag: 'PUT /api/materials/${m.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Changes',
          onPrimary: () async {
            final ok = await cubit.updateMaterial(
              m.id,
              UpdateMaterialReq(
                name: nameCtrl.text.trim().isEmpty
                    ? null
                    : nameCtrl.text.trim(),
                unitCostPerM2: double.tryParse(costCtrl.text),
                defaultKerfMm: kerfCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(kerfCtrl.text),
                defaultBMinMm: bMinCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(bMinCtrl.text),
                isDirectional: isDirectional,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Material Name'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: costCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Unit Cost / m²'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: kerfCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default Kerf (mm)',
                        hintText: 'Leave blank to keep',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: bMinCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Default b_min (mm)',
                        hintText: 'Leave blank to keep',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Directional Coating (Lock 90° Rotation)'),
                value: isDirectional,
                onChanged: (v) => setState(() => isDirectional = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
