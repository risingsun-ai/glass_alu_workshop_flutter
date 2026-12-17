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

/// Multi-Type Material, Catalog Item & UoM Conversions (`/inventory/materials`).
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
  static const _unitTypes = [
    'SHEET2D',
    'PROFILE1D',
    'PIECE_UNIT',
    'LINEAR_M',
    'ROLL_M2',
  ];

  static const _materialCategories = [
    'FLOAT_GLASS',
    'LAMINATED_GLASS',
    'TEMPERED_GLASS',
    'ACP',
    'ALUMINUM_SHEET',
    'ALUMINUM_PROFILE',
    'HARDWARE_ACCESSORY',
    'SEALANT_CONSUMABLE',
  ];

  String _activeTab = 'MATERIALS'; // 'MATERIALS' | 'CATALOG_ITEMS' | 'UOM'

  Color _unitAccent(String unitType) {
    switch (unitType) {
      case 'SHEET2D':
        return AppPalette.primaryContainer;
      case 'PROFILE1D':
        return AppPalette.secondary;
      case 'PIECE_UNIT':
        return AppPalette.statusWarning;
      default:
        return AppPalette.statusAvailable;
    }
  }

  StatusTone _unitTone(String unitType) {
    switch (unitType) {
      case 'SHEET2D':
        return StatusTone.cyan;
      case 'PROFILE1D':
        return StatusTone.available;
      case 'PIECE_UNIT':
        return StatusTone.warning;
      default:
        return StatusTone.occupied;
    }
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cubit = context.read<MaterialCatalogCubit>();
    final l10n = AppLocalizations.of(context);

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
        final catalogItems = state.filteredCatalogItems;
        final total = state.materials.length;
        final sheetsCount =
            state.materials.where((m) => m.stockUnitType == 'SHEET2D').length;
        final profilesCount =
            state.materials.where((m) => m.stockUnitType == 'PROFILE1D').length;
        final hardwareCount = state.materials
            .where((m) => m.stockUnitType == 'PIECE_UNIT')
            .length;

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InventorySubnavBar(currentRoute: '/inventory/materials'),
              const SizedBox(height: 10),
              ObsidianPageHeader(
                breadcrumb:
                    'INVENTORY & CATALOG / MATERIALS, CATALOG SKUS & UOM CONVERSIONS',
                title: l10n.invTabMaterialCatalog,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'WEIGHTED_AVG / FIFO',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                actions: [
                  ChipBadge(
                    label: 'Materials (${state.materials.length})',
                    tone: StatusTone.cyan,
                    selected: _activeTab == 'MATERIALS',
                    onTap: () => setState(() => _activeTab = 'MATERIALS'),
                  ),
                  ChipBadge(
                    label: 'Catalog SKUs (${state.catalogItems.length})',
                    tone: StatusTone.available,
                    selected: _activeTab == 'CATALOG_ITEMS',
                    onTap: () => setState(() => _activeTab = 'CATALOG_ITEMS'),
                  ),
                  ChipBadge(
                    label: 'UoM Rules (${state.uomConversions.length})',
                    tone: StatusTone.warning,
                    selected: _activeTab == 'UOM',
                    onTap: () => setState(() => _activeTab = 'UOM'),
                  ),
                  if (_activeTab == 'MATERIALS')
                    NeonButton(
                      label: l10n.invRegisterMaterial,
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showCreateMaterialModal(context, cubit),
                    )
                  else if (_activeTab == 'CATALOG_ITEMS')
                    NeonButton(
                      label: 'New Catalog SKU',
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () =>
                          _showCreateCatalogItemModal(context, cubit, state),
                    )
                  else ...[
                    NeonButton(
                      label: 'Convert Preview',
                      icon: Icons.calculate_outlined,
                      variant: NeonButtonVariant.ghost,
                      dense: true,
                      onPressed: () =>
                          _showUomPreviewModal(context, cubit, state),
                    ),
                    NeonButton(
                      label: 'Upsert UoM Rule',
                      icon: Icons.add,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () =>
                          _showUpsertUomModal(context, cubit, state),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: l10n.invTotalCatalogSkus,
                    value: '${state.catalogItems.length}',
                    unit: 'SKUS',
                    progress: total > 0 ? 1.0 : 0.0,
                    icon: Icons.layers_outlined,
                    accentColor: AppPalette.primary,
                    footerLeft: '$total base materials registered',
                    footerRight: '${state.uomConversions.length} UoM RULES',
                  ),
                  VitreousKpiItem(
                    label: l10n.inv2dJumboSheets,
                    value: '$sheetsCount',
                    unit: 'SHEETS',
                    progress: total > 0 ? sheetsCount / total : 0.0,
                    icon: Icons.crop_square,
                    accentColor: AppPalette.primaryContainer,
                    footerLeft: 'Float, Low-E, Laminated & ACP',
                    footerRight: 'SHEET2D',
                  ),
                  VitreousKpiItem(
                    label: l10n.inv1dExtrusions,
                    value: '$profilesCount',
                    unit: 'PROFILES',
                    progress: total > 0 ? profilesCount / total : 0.0,
                    icon: Icons.straighten,
                    accentColor: AppPalette.secondaryFixed,
                    footerLeft: '6000mm / 6500mm Aluminum',
                    footerRight: 'PROFILE1D',
                  ),
                  VitreousKpiItem(
                    label: l10n.invHardwareConsumables,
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
                    if (_activeTab != 'UOM')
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
                                'TAXONOMY:',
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
                      )
                    else
                      Text(
                        'CROSS-UOM CONVERSION MATRIX (PURCHASE / STOCK / CUT)',
                        style: type.mono11Bold.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_activeTab != 'UOM')
                          SizedBox(
                            width: 260,
                            child: TextField(
                              onChanged: cubit.setSearchQuery,
                              style: type.sans12.copyWith(
                                color: AppPalette.onSurface,
                              ),
                              decoration: InputDecoration(
                                hintText: _activeTab == 'MATERIALS'
                                    ? l10n.invSearchMaterialHint
                                    : 'Search catalog SKU, name, material...',
                                prefixIcon: const Icon(Icons.search, size: 17),
                                filled: true,
                                fillColor: AppPalette.surfaceContainerLowest,
                                isDense: true,
                              ),
                            ),
                          ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: l10n.invRefreshCatalog,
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
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppPalette.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppPalette.glassStroke),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _activeTab == 'MATERIALS'
                      ? _buildMaterialsTable(context, type, cubit, state, items)
                      : _activeTab == 'CATALOG_ITEMS'
                          ? _buildCatalogItemsTable(
                              context,
                              type,
                              cubit,
                              state,
                              catalogItems,
                            )
                          : _buildUomTable(context, type, cubit, state),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMaterialsTable(
    BuildContext context,
    AppTypography type,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
    List<MaterialDto> items,
  ) {
    if (state.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No materials match the active taxonomy filter.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(AppPalette.surfaceContainerLowest),
              dataRowMinHeight: 68,
              dataRowMaxHeight: 80,
              horizontalMargin: 16,
              columnSpacing: 24,
              columns: [
                DataColumn(
                  label: Text(
                    'MATERIAL CODE & TITLE',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'DIMENSIONAL & PHYSICS PROFILE',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'REF COST / UOM & VALUATION',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    'ACTIONS',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
              ],
              rows: items.map((m) {
                final accent = _unitAccent(m.stockUnitType);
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
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    m.code,
                                    style: type.mono12Bold
                                        .copyWith(color: AppPalette.primary),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppPalette.surfaceContainer,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      m.stockUnitType,
                                      style:
                                          type.mono9Bold.copyWith(color: accent),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                m.name,
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Thickness: ${m.thicknessMm != null ? '${m.thicknessMm} mm' : 'N/A'} • Len: ${m.defaultLengthMm > 0 ? '${m.defaultLengthMm.toStringAsFixed(0)} mm' : 'N/A'}',
                            style: type.mono11Bold
                                .copyWith(color: AppPalette.onSurface),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${m.category} • Kerf: ${m.defaultKerfMm}mm • b_min: ${m.defaultBMinMm}mm${m.isDirectional ? ' • DIRECTIONAL' : ''}',
                            style: type.mono10
                                .copyWith(color: AppPalette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '\$${m.referenceCostPerUom.toStringAsFixed(2)} / ${m.baseUom}',
                            style: type.mono12Bold
                                .copyWith(color: AppPalette.statusAvailable),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            m.valuationMethod,
                            style: type.mono9
                                .copyWith(color: AppPalette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Edit Material',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppPalette.primaryContainer,
                            ),
                            onPressed: () =>
                                _showEditMaterialModal(context, cubit, m),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            tooltip: 'Deactivate Material',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: AppPalette.statusOccupied,
                            ),
                            onPressed: () async {
                              final ok = await ObsidianConfirmModal.show(
                                context,
                                title: 'Deactivate Material?',
                                message:
                                    'Mark ${m.code} — ${m.name} inactive in the catalog?',
                                confirmLabel: 'Deactivate',
                                isDanger: true,
                              );
                              if (ok) {
                                await cubit.deleteMaterial(m.id);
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
    );
  }

  Widget _buildCatalogItemsTable(
    BuildContext context,
    AppTypography type,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
    List<CatalogItemDto> items,
  ) {
    if (state.isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No catalog items registered.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(AppPalette.surfaceContainerLowest),
              dataRowMinHeight: 68,
              dataRowMaxHeight: 80,
              horizontalMargin: 16,
              columnSpacing: 22,
              columns: [
                DataColumn(
                  label: Text(
                    'CATALOG SKU & ITEM NAME',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'MATERIAL & DIMENSIONS',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'UOM & STANDARD COST',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  numeric: true,
                  label: Text(
                    'ACTIONS',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
              ],
              rows: items.map((c) {
                final dim = c.widthMm > 0 && c.heightMm > 0
                    ? '${c.widthMm.toStringAsFixed(0)} × ${c.heightMm.toStringAsFixed(0)} mm'
                    : (c.lengthMm > 0
                        ? '${c.lengthMm.toStringAsFixed(0)} mm'
                        : c.stockUnitType);
                return DataRow(
                  cells: [
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                c.sku,
                                style: type.mono12Bold
                                    .copyWith(color: AppPalette.primary),
                              ),
                              const SizedBox(width: 8),
                              StatusBadge(
                                label: c.isActive ? 'ACTIVE' : 'INACTIVE',
                                tone: c.isActive
                                    ? StatusTone.available
                                    : StatusTone.occupied,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            c.name,
                            style: type.sans13.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${c.materialCode} — ${c.materialName}',
                            style: type.mono11Bold
                                .copyWith(color: AppPalette.onSurface),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            dim,
                            style: type.mono10
                                .copyWith(color: AppPalette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '\$${c.standardCost.toStringAsFixed(2)}',
                            style: type.mono12Bold
                                .copyWith(color: AppPalette.statusAvailable),
                          ),
                          Text(
                            'Stock: ${c.stockUom} • Buy: ${c.purchaseUom}',
                            style: type.mono9
                                .copyWith(color: AppPalette.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Link Supplier Price',
                            icon: const Icon(
                              Icons.storefront_outlined,
                              size: 18,
                              color: AppPalette.secondary,
                            ),
                            onPressed: () => _showCatalogSupplierModal(
                              context,
                              cubit,
                              state,
                              c,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Edit Catalog Item',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: AppPalette.primaryContainer,
                            ),
                            onPressed: () =>
                                _showEditCatalogItemModal(context, cubit, c),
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
    );
  }

  Widget _buildUomTable(
    BuildContext context,
    AppTypography type,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
  ) {
    final rules = state.uomConversions;
    if (state.isLoading && rules.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (rules.isEmpty) {
      return Center(
        child: Text(
          'No UoM conversion rules configured.',
          style: type.sans13.copyWith(color: AppPalette.onSurfaceVariant),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth),
            child: DataTable(
              headingRowColor:
                  WidgetStateProperty.all(AppPalette.surfaceContainerLowest),
              columns: [
                DataColumn(
                  label: Text(
                    'MATERIAL / SKU SCOPE',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'CONVERSION RULE',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'FACTOR',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
                DataColumn(
                  label: Text(
                    'STATUS',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ),
              ],
              rows: rules
                  .map(
                    (r) => DataRow(
                      cells: [
                        DataCell(
                          Text(
                            r.catalogSku != null
                                ? '${r.materialCode} (${r.catalogSku})'
                                : r.materialCode.isNotEmpty
                                    ? r.materialCode
                                    : r.materialId,
                            style: type.mono11Bold
                                .copyWith(color: AppPalette.onSurface),
                          ),
                        ),
                        DataCell(
                          Text(
                            '${r.fromUom} → ${r.toUom}',
                            style: type.mono12Bold
                                .copyWith(color: AppPalette.primary),
                          ),
                        ),
                        DataCell(
                          Text(
                            '× ${r.conversionFactor}',
                            style: type.mono12Bold
                                .copyWith(color: AppPalette.statusAvailable),
                          ),
                        ),
                        DataCell(
                          StatusBadge(
                            label: r.isActive ? 'ACTIVE' : 'INACTIVE',
                            tone: r.isActive
                                ? StatusTone.available
                                : StatusTone.occupied,
                          ),
                        ),
                      ],
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateMaterialModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
  ) async {
    final codeCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final baseUomCtrl = TextEditingController();
    final thickCtrl = TextEditingController(text: '6.0');
    final lenCtrl = TextEditingController(text: '3210');
    final profileHeightCtrl = TextEditingController();
    final costCtrl = TextEditingController(text: '25.00');
    final kerfCtrl = TextEditingController(text: '0.0');
    final bMinCtrl = TextEditingController(text: '15.0');
    String category = _materialCategories.first;
    String unitType = 'SHEET2D';
    String valuationMethod = 'WEIGHTED_AVG';
    bool isDirectional = false;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: AppLocalizations.of(ctx).invRegisterMaterial,
          subtitle:
              'Define multi-type cutting physics & cost valuation profile.',
          icon: Icons.layers_outlined,
          endpointTag: 'POST /api/materials',
          roleTag: 'SUPERVISOR+',
          primaryLabel: AppLocalizations.of(ctx).invRegisterMaterial,
          onPrimary: () async {
            if (codeCtrl.text.trim().isEmpty || nameCtrl.text.trim().isEmpty) {
              return;
            }
            final ok = await cubit.createMaterial(
              CreateMaterialReq(
                code: codeCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                category: category,
                stockUnitType: unitType,
                baseUom: baseUomCtrl.text.trim().isEmpty
                    ? null
                    : baseUomCtrl.text.trim(),
                thicknessMm: thickCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(thickCtrl.text),
                defaultLengthMm: lenCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(lenCtrl.text),
                profileHeightMm: profileHeightCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(profileHeightCtrl.text),
                referenceCostPerUom: double.tryParse(costCtrl.text) ?? 0,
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: codeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Code *',
                        hintText: 'CLR-6MM',
                      ),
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
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => unitType = v ?? unitType),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Material Name *',
                  hintText: 'Clear Float Glass 6mm',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: category,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: _materialCategories
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) =>
                          setModalState(() => category = v ?? category),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: baseUomCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Base UoM',
                        hintText: 'M2 / BAR / PIECE',
                      ),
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
                      decoration:
                          const InputDecoration(labelText: 'Default Len (mm)'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: profileHeightCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Profile Ht (mm)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reference Cost / UoM *',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: valuationMethod,
                      dropdownColor: AppPalette.surfaceContainer,
                      decoration: const InputDecoration(labelText: 'Valuation'),
                      items: const ['WEIGHTED_AVG', 'FIFO', 'STANDARD']
                          .map(
                            (v) => DropdownMenuItem(
                              value: v,
                              child: Text(v, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setModalState(
                        () => valuationMethod = v ?? valuationMethod,
                      ),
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
                        labelText: 'Default b_min (mm)',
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
                onChanged: (v) => setModalState(() => isDirectional = v),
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
    final baseUomCtrl = TextEditingController(text: m.baseUom);
    final costCtrl =
        TextEditingController(text: m.referenceCostPerUom.toStringAsFixed(2));
    final kerfCtrl = TextEditingController(
      text: m.defaultKerfMm > 0 ? m.defaultKerfMm.toStringAsFixed(1) : '',
    );
    final bMinCtrl = TextEditingController(
      text: m.defaultBMinMm > 0 ? m.defaultBMinMm.toStringAsFixed(1) : '',
    );
    final reasonCtrl = TextEditingController();
    bool isDirectional = m.isDirectional;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Edit ${m.code}',
          subtitle: '${m.category} • ${m.stockUnitType}',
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
                baseUom: baseUomCtrl.text.trim().isEmpty
                    ? null
                    : baseUomCtrl.text.trim(),
                referenceCostPerUom: double.tryParse(costCtrl.text),
                defaultKerfMm: kerfCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(kerfCtrl.text),
                defaultBMinMm: bMinCtrl.text.trim().isEmpty
                    ? null
                    : double.tryParse(bMinCtrl.text),
                isDirectional: isDirectional,
                changeReason: reasonCtrl.text.trim().isEmpty
                    ? null
                    : reasonCtrl.text.trim(),
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Material Name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: baseUomCtrl,
                      decoration: const InputDecoration(labelText: 'Base UoM'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Ref Cost / UoM'),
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
                      decoration: const InputDecoration(
                        labelText: 'Default Kerf (mm)',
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
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Change Reason (optional)',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Directional Coating (Lock 90° Rotation)'),
                value: isDirectional,
                onChanged: (v) => setModalState(() => isDirectional = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateCatalogItemModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
  ) async {
    String? materialId = state.materials.firstOrNull?.id;
    final skuCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final widthCtrl = TextEditingController();
    final heightCtrl = TextEditingController();
    final lengthCtrl = TextEditingController();
    final stockUomCtrl = TextEditingController();
    final purchaseUomCtrl = TextEditingController();
    final stdCostCtrl = TextEditingController(text: '0');

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Create Catalog Item SKU',
          subtitle: 'Bind standard sheet/bar dimensions and UoMs to a material.',
          icon: Icons.qr_code_2_outlined,
          endpointTag: 'POST /api/catalog-items',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Create Catalog Item',
          onPrimary: () async {
            if (materialId == null ||
                skuCtrl.text.trim().isEmpty ||
                nameCtrl.text.trim().isEmpty) {
              return;
            }
            final ok = await cubit.createCatalogItem(
              CreateCatalogItemReq(
                materialId: materialId!,
                sku: skuCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                widthMm: double.tryParse(widthCtrl.text.trim()),
                heightMm: double.tryParse(heightCtrl.text.trim()),
                lengthMm: double.tryParse(lengthCtrl.text.trim()),
                stockUom: stockUomCtrl.text.trim().isEmpty
                    ? null
                    : stockUomCtrl.text.trim(),
                purchaseUom: purchaseUomCtrl.text.trim().isEmpty
                    ? null
                    : purchaseUomCtrl.text.trim(),
                standardCost: double.tryParse(stdCostCtrl.text.trim()) ?? 0,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Material *'),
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
                  onChanged: (v) => setModalState(() => materialId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: skuCtrl,
                      decoration: const InputDecoration(
                        labelText: 'SKU *',
                        hintText: 'CLR6-3210-2250',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: stdCostCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Standard Cost *'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  hintText: 'Clear Float 6mm Jumbo 3210x2250',
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: widthCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Width mm'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: heightCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Height mm'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: lengthCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Length mm'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: stockUomCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Stock UoM',
                        hintText: 'SHEET / BAR',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: purchaseUomCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Purchase UoM',
                        hintText: 'CRATE / BUNDLE',
                      ),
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

  Future<void> _showEditCatalogItemModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    CatalogItemDto item,
  ) async {
    final nameCtrl = TextEditingController(text: item.name);
    final purchaseUomCtrl = TextEditingController(text: item.purchaseUom);
    final costCtrl =
        TextEditingController(text: item.standardCost.toStringAsFixed(2));
    final reasonCtrl = TextEditingController();
    bool isActive = item.isActive;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Edit ${item.sku}',
          subtitle: '${item.materialCode} — ${item.materialName}',
          icon: Icons.edit_outlined,
          endpointTag: 'PUT /api/catalog-items/${item.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Catalog Item',
          onPrimary: () async {
            final ok = await cubit.updateCatalogItem(
              item.id,
              UpdateCatalogItemReq(
                name: nameCtrl.text.trim().isEmpty
                    ? null
                    : nameCtrl.text.trim(),
                purchaseUom: purchaseUomCtrl.text.trim().isEmpty
                    ? null
                    : purchaseUomCtrl.text.trim(),
                standardCost: double.tryParse(costCtrl.text.trim()),
                isActive: isActive,
                changeReason: reasonCtrl.text.trim().isEmpty
                    ? null
                    : reasonCtrl.text.trim(),
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: purchaseUomCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Purchase UoM'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Standard Cost'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: reasonCtrl,
                decoration: const InputDecoration(labelText: 'Change Reason'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active Catalog SKU'),
                value: isActive,
                onChanged: (v) => setModalState(() => isActive = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCatalogSupplierModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
    CatalogItemDto item,
  ) async {
    String? supplierId = state.suppliers.firstOrNull?.id;
    final costCtrl =
        TextEditingController(text: item.standardCost.toStringAsFixed(2));
    final leadCtrl = TextEditingController(text: '7');
    final vendorSkuCtrl = TextEditingController();
    bool isPreferred = true;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Link Supplier Contract: ${item.sku}',
          subtitle: 'Set supplier contract price & lead time.',
          icon: Icons.storefront_outlined,
          endpointTag: 'POST /api/catalog-items/${item.id}/suppliers',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Supplier Contract',
          onPrimary: () async {
            if (supplierId == null) return;
            final ok = await cubit.upsertCatalogSupplier(
              item.id,
              UpsertCatalogSupplierReq(
                supplierId: supplierId!,
                contractUnitCost: double.tryParse(costCtrl.text.trim()) ?? 0,
                leadTimeDays: int.tryParse(leadCtrl.text.trim()),
                isPreferred: isPreferred,
                vendorSku: vendorSkuCtrl.text.trim().isEmpty
                    ? null
                    : vendorSkuCtrl.text.trim(),
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.suppliers.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: supplierId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Supplier *'),
                  items: state.suppliers
                      .map(
                        (s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(
                            '${s.code} — ${s.name}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setModalState(() => supplierId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: costCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Contract Unit Cost *',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: leadCtrl,
                      keyboardType: TextInputType.number,
                      decoration:
                          const InputDecoration(labelText: 'Lead Time (days)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: vendorSkuCtrl,
                decoration: const InputDecoration(
                  labelText: 'Vendor SKU (optional)',
                ),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Preferred Supplier'),
                value: isPreferred,
                onChanged: (v) => setModalState(() => isPreferred = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showUpsertUomModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
  ) async {
    String? materialId = state.materials.firstOrNull?.id;
    String? catalogItemId;
    final fromCtrl = TextEditingController(text: 'CRATE');
    final toCtrl = TextEditingController(text: 'SHEET');
    final factorCtrl = TextEditingController(text: '20');
    bool isActive = true;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'Upsert UoM Conversion Rule',
          subtitle: 'Define multiplication factor from_uom → to_uom.',
          icon: Icons.swap_horiz_rounded,
          endpointTag: 'POST /api/uom-conversions',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save UoM Rule',
          onPrimary: () async {
            final factor = double.tryParse(factorCtrl.text.trim()) ?? 0;
            if (materialId == null ||
                fromCtrl.text.trim().isEmpty ||
                toCtrl.text.trim().isEmpty ||
                factor <= 0) {
              return;
            }
            final ok = await cubit.upsertUomConversion(
              UpsertUomConversionReq(
                materialId: materialId!,
                catalogItemId: catalogItemId,
                fromUom: fromCtrl.text.trim().toUpperCase(),
                toUom: toCtrl.text.trim().toUpperCase(),
                conversionFactor: factor,
                isActive: isActive,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Material *'),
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
                  onChanged: (v) => setModalState(() => materialId = v),
                ),
              const SizedBox(height: 10),
              if (state.catalogItems.isNotEmpty)
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: catalogItemId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(
                    labelText: 'Optional Catalog SKU Override',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All SKUs for Material'),
                    ),
                    ...state.catalogItems.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text(
                          '${c.sku} — ${c.name}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => catalogItemId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: fromCtrl,
                      decoration: const InputDecoration(labelText: 'From UoM *'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: toCtrl,
                      decoration: const InputDecoration(labelText: 'To UoM *'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: factorCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Factor *'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rule Active'),
                value: isActive,
                onChanged: (v) => setModalState(() => isActive = v),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showUomPreviewModal(
    BuildContext context,
    MaterialCatalogCubit cubit,
    MaterialCatalogState state,
  ) async {
    String? materialId = state.materials.firstOrNull?.id;
    String? catalogItemId;
    final fromCtrl = TextEditingController(text: 'CRATE');
    final toCtrl = TextEditingController(text: 'SHEET');
    final qtyCtrl = TextEditingController(text: '2');
    ConvertUomPreviewDto? preview;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: 'UoM Conversion Calculator',
          subtitle: 'Verify backend UoM conversion output.',
          icon: Icons.calculate_outlined,
          endpointTag: 'POST /api/uom-conversions/convert',
          roleTag: 'ALL',
          primaryLabel: 'Calculate',
          onPrimary: () async {
            if (materialId == null) return;
            final res = await cubit.previewUomConversion(
              ConvertUomPreviewReq(
                materialId: materialId!,
                catalogItemId: catalogItemId,
                fromUom: fromCtrl.text.trim().toUpperCase(),
                toUom: toCtrl.text.trim().toUpperCase(),
                qty: double.tryParse(qtyCtrl.text.trim()) ?? 1,
              ),
            );
            if (res != null && ctx.mounted) {
              setModalState(() => preview = res);
            }
          },
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (state.materials.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(labelText: 'Material *'),
                  items: state.materials
                      .map(
                        (m) => DropdownMenuItem(
                          value: m.id,
                          child: Text('${m.code} — ${m.name}'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setModalState(() => materialId = v),
                ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: fromCtrl,
                      decoration: const InputDecoration(labelText: 'From UoM'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: toCtrl,
                      decoration: const InputDecoration(labelText: 'To UoM'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Qty'),
                    ),
                  ),
                ],
              ),
              if (preview != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.statusAvailable, 0.10),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppPalette.a(AppPalette.statusAvailable, 0.4),
                    ),
                  ),
                  child: Text(
                    '${preview!.inputQty} ${preview!.fromUom} = ${preview!.convertedQty} ${preview!.toUom}',
                    style: context.type.mono12Bold
                        .copyWith(color: AppPalette.statusAvailable),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
