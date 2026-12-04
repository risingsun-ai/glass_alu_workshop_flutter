import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/material_catalog_cubit.dart';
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

/// Multi-Type Material Catalog (`/inventory/materials`).
/// Implements Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI cards +
/// `aeaddbeaa67a4d54a76aa720de60f516` taxonomy filter bar & high-density matrix table.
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

class _MaterialCatalogView extends StatelessWidget {
  const _MaterialCatalogView();

  static const _unitTypes = [
    'SHEET_2D',
    'PROFILE_1D',
    'PIECE_UNIT',
    'LINEAR_M',
    'ROLL_M2',
  ];

  Color _unitAccent(String unitType) {
    switch (unitType) {
      case 'SHEET_2D':
        return AppPalette.primaryContainer;
      case 'PROFILE_1D':
        return AppPalette.secondary;
      case 'PIECE_UNIT':
        return AppPalette.statusWarning;
      default:
        return AppPalette.statusAvailable;
    }
  }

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
        final total = state.materials.length;
        final sheetsCount =
            state.materials.where((m) => m.stockUnitType == 'SHEET_2D').length;
        final profilesCount =
            state.materials.where((m) => m.stockUnitType == 'PROFILE_1D').length;
        final hardwareCount =
            state.materials.where((m) => m.stockUnitType == 'PIECE_UNIT').length;

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InventorySubnavBar(currentRoute: '/inventory/materials'),
              const SizedBox(height: 10),
              ObsidianPageHeader(
                breadcrumb: 'INVENTORY & CATALOG / MULTI-TYPE MATERIAL PHYSICS',
                title: AppLocalizations.of(context).invTabMaterialCatalog,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'WEIGHTED_AVG VALUATION',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                actions: [
                  NeonButton(
                    label: AppLocalizations.of(context).invRegisterMaterial,
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _showCreateMaterialModal(context, cubit),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI Metric Cards
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).invTotalCatalogSkus,
                    value: '$total',
                    unit: 'SKUS',
                    progress: total > 0 ? 1.0 : 0.0,
                    icon: Icons.layers_outlined,
                    accentColor: AppPalette.primary,
                    footerLeft: 'Multi-type material physics',
                    footerRight: 'WAC ACTIVE',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).inv2dJumboSheets,
                    value: '$sheetsCount',
                    unit: 'SHEETS',
                    progress: total > 0 ? sheetsCount / total : 0.0,
                    icon: Icons.crop_square,
                    accentColor: AppPalette.primaryContainer,
                    footerLeft: 'Float, Low-E, Laminated & ACP',
                    footerRight: 'SHEET_2D',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).inv1dExtrusions,
                    value: '$profilesCount',
                    unit: 'PROFILES',
                    progress: total > 0 ? profilesCount / total : 0.0,
                    icon: Icons.straighten,
                    accentColor: AppPalette.secondaryFixed,
                    footerLeft: '6000mm / 6500mm Aluminum',
                    footerRight: 'PROFILE_1D',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).invHardwareConsumables,
                    value: '$hardwareCount',
                    unit: 'UNITS',
                    progress: total > 0 ? hardwareCount / total : 0.0,
                    icon: Icons.hardware_outlined,
                    accentColor: AppPalette.statusAvailable,
                    footerLeft: 'Silicone, spiders & gaskets',
                    footerRight: 'PIECE_UNIT',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Stitch `aeaddbeaa67a4d54a76aa720de60f516` Taxonomy Filter Bar
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.filter_alt_outlined,
                              size: 16,
                              color: AppPalette.primaryContainer,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'MATERIAL TAXONOMY:',
                              style: type.mono11Bold.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        ChipBadge(
                          label: 'ALL ($total)',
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
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            onChanged: cubit.setSearchQuery,
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurface,
                            ),
                            decoration: InputDecoration(
                              hintText:
                            AppLocalizations.of(context).invSearchMaterialHint,
                              prefixIcon: const Icon(Icons.search, size: 17),
                              filled: true,
                              fillColor: AppPalette.surfaceContainerLowest,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: AppLocalizations.of(context).invRefreshCatalog,
                          onPressed: cubit.load,
                          icon: const Icon(
                            Icons.refresh,
                            color: AppPalette.primaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Stitch `aeaddbeaa67a4d54a76aa720de60f516` High-Density Matrix Table
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: state.isLoading && items.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : items.isEmpty
                          ? Center(
                              child: Text(
                                'No materials match the active taxonomy filter.',
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurfaceVariant,
                                ),
                              ),
                            )
                          : LayoutBuilder(
                              builder: (context, box) => SingleChildScrollView(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth: box.maxWidth,
                                    ),
                                    child: DataTable(
                                      headingRowColor: WidgetStateProperty.all(
                                        AppPalette.surfaceContainerLowest,
                                      ),
                                      dataRowMinHeight: 68,
                                      dataRowMaxHeight: 80,
                                      horizontalMargin: 16,
                                      columnSpacing: 24,
                                      columns: [
                                        DataColumn(
                                          label: Text(
                                            'SKU & SPEC TITLE',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'DIMENSIONAL & PHYSICS PROFILE',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'WAC VALUATION / METHOD',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          numeric: true,
                                          label: Text(
                                            'ACTIONS',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                      rows: items.map((m) {
                                        final accent =
                                            _unitAccent(m.stockUnitType);
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 4,
                                                    height: 40,
                                                    decoration: BoxDecoration(
                                                      color: accent,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              4),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 12),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .center,
                                                    children: [
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Text(
                                                            m.code,
                                                            style: type
                                                                .mono12Bold
                                                                .copyWith(
                                                              color: AppPalette
                                                                  .primary,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 8),
                                                          Container(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              horizontal: 6,
                                                              vertical: 2,
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                              color: AppPalette
                                                                  .surfaceContainer,
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          4),
                                                            ),
                                                            child: Text(
                                                              m.stockUnitType,
                                                              style: type
                                                                  .mono9Bold
                                                                  .copyWith(
                                                                color: accent,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 3),
                                                      Text(
                                                        m.name,
                                                        style: type.sans13
                                                            .copyWith(
                                                          color: AppPalette
                                                              .onSurface,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            DataCell(
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Thickness: ${m.thicknessMm} mm • Len: ${m.defaultLengthMm > 0 ? '${m.defaultLengthMm.toStringAsFixed(0)} mm' : 'N/A'}',
                                                    style: type.mono11Bold
                                                        .copyWith(
                                                      color: AppPalette.primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    'Category: ${m.category} • Kerf: ${m.defaultKerfMm} mm • B-min: ${m.defaultBMinMm} mm${m.isDirectional ? ' • Directional' : ''}',
                                                    style: type.mono10.copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            DataCell(
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    '\$${m.unitCostPerM2.toStringAsFixed(2)} / m²',
                                                    style: type.mono12Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .statusAvailable,
                                                    ),
                                                  ),
                                                  Text(
                                                    m.valuationMethod,
                                                    style: type.mono10.copyWith(
                                                      color: AppPalette
                                                          .onSurfaceVariant,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            DataCell(
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  NeonButton(
                                                    label: AppLocalizations.of(context).salesEditAction,
                                                    icon: Icons.edit_outlined,
                                                    dense: true,
                                                    onPressed: () =>
                                                        _showEditMaterialModal(
                                                            context, cubit, m),
                                                  ),
                                                  const SizedBox(width: 6),
                                                  IconButton(
                                                    tooltip: AppLocalizations.of(context).invDeleteMaterial,
                                                    icon: const Icon(
                                                      Icons.delete_outline,
                                                      size: 18,
                                                      color: AppPalette
                                                          .statusOccupied,
                                                    ),
                                                    onPressed: () async {
                                                      final ok =
                                                          await ObsidianConfirmModal
                                                              .show(
                                                        context,
                                                        title:
                                                            'Delete Material?',
                                                        message:
                                                            'Remove ${m.code} (${m.name}) from catalog?',
                                                        confirmLabel: 'Delete',
                                                        isDanger: true,
                                                      );
                                                      if (ok) {
                                                        await cubit
                                                            .deleteMaterial(
                                                                m.id);
                                                      }
                                                    },
                                                  ),
                                                ],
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
                ),
              ),
            ],
          ),
        );
      },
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
          title: AppLocalizations.of(ctx).invRegisterMaterialTitle,
          subtitle: AppLocalizations.of(ctx).invRegisterMaterialSubtitle,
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
    final kerfCtrl = TextEditingController(
      text: m.defaultKerfMm > 0 ? m.defaultKerfMm.toStringAsFixed(1) : '',
    );
    final bMinCtrl = TextEditingController(
      text: m.defaultBMinMm > 0 ? m.defaultBMinMm.toStringAsFixed(1) : '',
    );
    bool isDirectional = m.isDirectional;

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
