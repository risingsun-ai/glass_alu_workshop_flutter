import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/branch_management_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/inventory_subnav_bar.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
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

class _BranchManagementView extends StatelessWidget {
  const _BranchManagementView();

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
        final activeCount = state.branches.where((b) => b.isActive).length;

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
              VitreousKpiGrid(
                items: [
                  VitreousKpiItem(
                    label: 'Total Branches',
                    value: '${state.branches.length}',
                    icon: Icons.hub_outlined,
                    accentColor: AppPalette.primaryContainer,
                    footerLeft: 'Configured facility nodes',
                    footerRight: 'ISOLATED',
                  ),
                  VitreousKpiItem(
                    label: 'Active Plants & Showrooms',
                    value: '$activeCount',
                    icon: Icons.check_circle_outline,
                    accentColor: AppPalette.statusAvailable,
                    footerLeft: 'Accepting stock & POs',
                    footerRight: 'ONLINE',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading && state.branches.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        itemCount: state.branches.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, idx) {
                          final b = state.branches[idx];
                          return GlassPanel(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                StatusBadge(
                                  label: b.code,
                                  tone: b.isActive
                                      ? StatusTone.available
                                      : StatusTone.occupied,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        b.name,
                                        style: type.sans14.copyWith(
                                          color: AppPalette.onSurface,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      if (b.address != null &&
                                          b.address!.isNotEmpty)
                                        Text(
                                          b.address!,
                                          style: type.mono11.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: b.isActive ? 'ACTIVE' : 'INACTIVE',
                                  tone: b.isActive
                                      ? StatusTone.available
                                      : StatusTone.occupied,
                                ),
                                const SizedBox(width: 10),
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppPalette.primaryContainer,
                                    size: 18,
                                  ),
                                  onPressed: () =>
                                      _showEditBranchModal(context, cubit, b),
                                ),
                                if (b.isActive)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.block,
                                      color: AppPalette.statusOccupied,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      final ok = await ObsidianConfirmModal.show(
                                        context,
                                        title: 'Deactivate Branch?',
                                        message:
                                            'Deactivate ${b.code} (${b.name})? Existing ledger entries remain immutable.',
                                        confirmLabel: 'Deactivate',
                                        isDanger: true,
                                      );
                                      if (ok) await cubit.deactivateBranch(b.id);
                                    },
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
              address: addrCtrl.text.trim().isEmpty ? null : addrCtrl.text.trim(),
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
                decoration: const InputDecoration(labelText: 'Branch Name'),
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
