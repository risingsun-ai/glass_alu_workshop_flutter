import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/branch_management_cubit.dart';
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

/// Multi-Branch Topology & Stock Isolation Setup (`/inventory/branches`).
/// Implements Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI cards +
/// `aeaddbeaa67a4d54a76aa720de60f516` filter bar & high-density matrix table.
class BranchManagementPage extends StatelessWidget {
  const BranchManagementPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => BranchManagementCubit(client)..load(),
      child: const _BranchManagementView(),
    );
  }
}

class _BranchManagementView extends StatefulWidget {
  const _BranchManagementView();

  @override
  State<_BranchManagementView> createState() => _BranchManagementViewState();
}

class _BranchManagementViewState extends State<_BranchManagementView> {
  String _statusFilter = 'ALL'; // ALL, ACTIVE, INACTIVE
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cubit = context.read<BranchManagementCubit>();
    final globalBranchCubit = context.read<BranchContextCubit>();

    return BlocConsumer<BranchManagementCubit, BranchManagementState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
          cubit.clearFeedback();
          globalBranchCubit.loadBranches();
        }
      },
      builder: (context, state) {
        final total = state.branches.length;
        final activeCount = state.branches.where((b) => b.isActive).length;
        final inactiveCount = total - activeCount;

        final q = _search.trim().toLowerCase();
        final items = state.branches.where((b) {
          if (_statusFilter == 'ACTIVE' && !b.isActive) return false;
          if (_statusFilter == 'INACTIVE' && b.isActive) return false;
          if (q.isEmpty) return true;
          return b.code.toLowerCase().contains(q) ||
              b.name.toLowerCase().contains(q) ||
              (b.address?.toLowerCase().contains(q) ?? false);
        }).toList();

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const InventorySubnavBar(currentRoute: '/inventory/branches'),
              const SizedBox(height: 10),
              ObsidianPageHeader(
                breadcrumb: 'INVENTORY & CATALOG / MULTI-BRANCH ISOLATION',
                title: 'Branch Topology',
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'BRANCH-SCOPED LEDGER',
                    color: AppPalette.primaryContainer,
                  ),
                ],
                actions: [
                  NeonButton(
                    label: 'Create Branch',
                    icon: Icons.add_business_outlined,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _showCreateBranchModal(context, cubit),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Stitch `02cbf83160e74e41a0139998c9b7a99f` KPI Metric Cards
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).invTotalFacilityNodes,
                    value: '$total',
                    unit: 'BRANCHES',
                    progress: total > 0 ? 1.0 : 0.0,
                    icon: Icons.hub_outlined,
                    accentColor: AppPalette.primary,
                    footerLeft: 'Fabrication plants & showrooms',
                    footerRight: 'ISOLATED',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).invActiveNodes,
                    value: '$activeCount',
                    unit: 'ONLINE',
                    progress: total > 0 ? activeCount / total : 0.0,
                    icon: Icons.check_circle_outline,
                    accentColor: AppPalette.statusAvailable,
                    footerLeft: 'Accepting stock, POs & GRNs',
                    footerRight: 'SYNCED',
                  ),
                  VitreousKpiItem(
                    label: AppLocalizations.of(context).invDeactivatedNodes,
                    value: '$inactiveCount',
                    unit: 'ARCHIVED',
                    progress: total > 0 ? inactiveCount / total : 0.0,
                    icon: Icons.block,
                    accentColor: inactiveCount > 0
                        ? AppPalette.statusOccupied
                        : AppPalette.secondaryFixed,
                    footerLeft: 'Immutable ledger preserved',
                    footerRight: inactiveCount > 0 ? 'LOCKED' : '0 ARCHIVED',
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Stitch `aeaddbeaa67a4d54a76aa720de60f516` Filter Bar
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
                              'NODE STATUS:',
                              style: type.mono11Bold.copyWith(
                                color: AppPalette.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        ChipBadge(
                          label: 'ALL ($total)',
                          tone: StatusTone.cyan,
                          selected: _statusFilter == 'ALL',
                          onTap: () => setState(() => _statusFilter = 'ALL'),
                        ),
                        ChipBadge(
                          label: 'ACTIVE ($activeCount)',
                          tone: StatusTone.available,
                          selected: _statusFilter == 'ACTIVE',
                          onTap: () => setState(() => _statusFilter = 'ACTIVE'),
                        ),
                        ChipBadge(
                          label: 'INACTIVE ($inactiveCount)',
                          tone: StatusTone.occupied,
                          selected: _statusFilter == 'INACTIVE',
                          onTap: () =>
                              setState(() => _statusFilter = 'INACTIVE'),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 260,
                          child: TextField(
                            onChanged: (v) => setState(() => _search = v),
                            style: type.sans12.copyWith(
                              color: AppPalette.onSurface,
                            ),
                            decoration: InputDecoration(
                              hintText:
                            AppLocalizations.of(context).invSearchBranchHint,
                              prefixIcon: const Icon(Icons.search, size: 17),
                              filled: true,
                              fillColor: AppPalette.surfaceContainerLowest,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip:
                          AppLocalizations.of(context).invRefreshBranches,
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
                                'No branches match the active filter.',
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
                                      dataRowMinHeight: 66,
                                      dataRowMaxHeight: 78,
                                      horizontalMargin: 16,
                                      columnSpacing: 24,
                                      columns: [
                                        DataColumn(
                                          label: Text(
                                            'BRANCH CODE & NAME',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'FACILITY ADDRESS',
                                            style: type.mono10Bold.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                        DataColumn(
                                          label: Text(
                                            'ISOLATION STATUS',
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
                                      rows: items.map((b) {
                                        final accent = b.isActive
                                            ? AppPalette.statusAvailable
                                            : AppPalette.statusOccupied;
                                        return DataRow(
                                          cells: [
                                            DataCell(
                                              Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Container(
                                                    width: 4,
                                                    height: 38,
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
                                                      Text(
                                                        b.code,
                                                        style: type.mono12Bold
                                                            .copyWith(
                                                          color: AppPalette
                                                              .primary,
                                                        ),
                                                      ),
                                                      Text(
                                                        b.name,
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
                                              Text(
                                                b.address != null &&
                                                        b.address!.isNotEmpty
                                                    ? b.address!
                                                    : 'No street address logged',
                                                style: type.sans12.copyWith(
                                                  color: AppPalette
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              StatusBadge(
                                                label: b.isActive
                                                    ? 'ACTIVE'
                                                    : 'INACTIVE',
                                                tone: b.isActive
                                                    ? StatusTone.available
                                                    : StatusTone.occupied,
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
                                                        _showEditBranchModal(
                                                            context, cubit, b),
                                                  ),
                                                  if (b.isActive) ...[
                                                    const SizedBox(width: 6),
                                                    IconButton(
                                                      tooltip:
                                                          'Deactivate Branch',
                                                      icon: const Icon(
                                                        Icons.block,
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
                                                              'Deactivate Branch?',
                                                          message:
                                                              'Deactivate ${b.code} (${b.name})? Existing ledger entries remain immutable.',
                                                          confirmLabel:
                                                              'Deactivate',
                                                          isDanger: true,
                                                        );
                                                        if (ok) {
                                                          await cubit
                                                              .deactivateBranch(
                                                                  b.id);
                                                        }
                                                      },
                                                    ),
                                                  ],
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

  Future<void> _showCreateBranchModal(
    BuildContext context,
    BranchManagementCubit cubit,
  ) async {
    final codeCtrl = TextEditingController(text: 'BR-WEST');
    final nameCtrl = TextEditingController();
    final addrCtrl = TextEditingController();

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => ObsidianModal(
        title: 'Create Branch',
        subtitle: 'Add a fabrication plant or retail glazing showroom',
        icon: Icons.add_business_outlined,
        endpointTag: 'POST /api/branches',
        roleTag: 'SUPERVISOR+',
        primaryLabel: 'Create Branch',
        onPrimary: () async {
          final ok = await cubit.createBranch(
            CreateBranchReq(
              code: codeCtrl.text.trim(),
              name: nameCtrl.text.trim(),
              address:
                  addrCtrl.text.trim().isEmpty ? null : addrCtrl.text.trim(),
            ),
          );
          if (ok && ctx.mounted) Navigator.of(ctx).pop();
        },
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: codeCtrl,
              decoration:
                  const InputDecoration(labelText: 'Branch Code (e.g. HQ-MAIN)'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Branch Name'),
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: addrCtrl,
              decoration: const InputDecoration(labelText: 'Address (Optional)'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditBranchModal(
    BuildContext context,
    BranchManagementCubit cubit,
    BranchDto branch,
  ) async {
    final nameCtrl = TextEditingController(text: branch.name);
    final addrCtrl = TextEditingController(text: branch.address ?? '');
    bool isActive = branch.isActive;

    await showObsidianModal<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: 'Edit Branch',
          subtitle: branch.code,
          icon: Icons.edit_outlined,
          endpointTag: 'PUT /api/branches/${branch.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: 'Save Branch',
          onPrimary: () async {
            final ok = await cubit.updateBranch(
              branch.id,
              UpdateBranchReq(
                name: nameCtrl.text.trim(),
                address:
                    addrCtrl.text.trim().isEmpty ? null : addrCtrl.text.trim(),
                isActive: isActive,
              ),
            );
            if (ok && ctx.mounted) Navigator.of(ctx).pop();
          },
          body: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(ctx).invBranchName,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: addrCtrl,
                decoration: const InputDecoration(labelText: 'Address'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Active Branch'),
                value: isActive,
                onChanged: (v) => setState(() => isActive = v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
