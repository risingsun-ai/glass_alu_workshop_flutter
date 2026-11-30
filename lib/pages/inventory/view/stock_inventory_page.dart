import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.1: Unified Stock & QR Remnant Inventory (`/inventory/stock`).
class StockInventoryPage extends StatelessWidget {
  const StockInventoryPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => StockInventoryCubit(client, branchId: branchId)..load(),
      child: const _StockInventoryView(),
    );
  }
}

class _StockInventoryView extends StatelessWidget {
  const _StockInventoryView();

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
        final isRemnant = state.filters['is_remnant'] as bool?;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.navInventoryStock,
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  NeonButton(
                    label: 'Reorder Alerts',
                    icon: Icons.notifications_active_outlined,
                    onPressed: () => context.go('/inventory/reorder'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ObsidianFilterBar(
                searchHint: l10n.searchHint,
                onSearchChanged: cubit.setSearch,
                onRefresh: () => cubit.load(),
                filterChips: [
                  ChipBadge(
                    label: 'ALL',
                    selected: isRemnant == null,
                    onTap: () => cubit.setFilter('is_remnant', null),
                  ),
                  ChipBadge(
                    label: 'VIRGIN',
                    selected: isRemnant == false,
                    onTap: () => cubit.setFilter('is_remnant', false),
                  ),
                  ChipBadge(
                    label: 'QR REMNANTS',
                    tone: StatusTone.available,
                    selected: isRemnant == true,
                    onTap: () => cubit.setFilter('is_remnant', true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ObsidianDataTable<StockItemDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  columns: const [
                    DataColumn(label: Text('SKU / QR')),
                    DataColumn(label: Text('DIMS (mm)')),
                    DataColumn(label: Text('ON HAND / RES')),
                    DataColumn(label: Text('WAC')),
                    DataColumn(label: Text('RACK')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rowBuilder: (s) => [
                    DataCell(Text(s.skuOrQr)),
                    DataCell(Text('${s.widthMm}×${s.heightMm}')),
                    DataCell(Text('${s.quantityOnHand} / ${s.quantityReserved}')),
                    DataCell(Text('\$${s.weightedAvgCost.toStringAsFixed(2)}')),
                    DataCell(Text(s.rackLocation ?? '-')),
                    DataCell(
                      NeonButton(
                        label: l10n.actionTransfer,
                        dense: true,
                        onPressed: () => _showTransferSheet(context, cubit, s),
                      ),
                    ),
                  ],
                  mobileCardBuilder: (ctx, s) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.skuOrQr,
                                style: type.mono12Bold
                                    .copyWith(color: AppPalette.primaryContainer),
                              ),
                              Text(
                                '${s.widthMm}×${s.heightMm}mm • Qty ${s.availableQty} avail',
                                style: type.mono10
                                    .copyWith(color: AppPalette.outline),
                              ),
                            ],
                          ),
                        ),
                        NeonButton(
                          label: l10n.actionTransfer,
                          dense: true,
                          onPressed: () =>
                              _showTransferSheet(context, cubit, s),
                        ),
                      ],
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

  Future<void> _showTransferSheet(
    BuildContext context,
    StockInventoryCubit cubit,
    StockItemDto item,
  ) async {
    final branches = context.read<BranchContextCubit>().state.branches;
    final auth = context.read<AuthBloc>().state;
    final opId = auth is AuthAuthenticated ? auth.user.username : 'SUP-01';
    final destBranches =
        branches.where((b) => b.id != item.branchId).toList();
    if (destBranches.isEmpty) {
      AppSnack.warning(context, 'No destination branch available.');
      return;
    }
    var toBranchId = destBranches.first.id;
    final qtyCtrl = TextEditingController(text: '1');

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Transfer ${item.skuOrQr} (Avail: ${item.availableQty})',
              style: context.type.sans14Bold
                  .copyWith(color: AppPalette.primaryContainer),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: toBranchId,
              dropdownColor: AppPalette.chromeCard,
              items: [
                for (final b in destBranches)
                  DropdownMenuItem(value: b.id, child: Text(b.name)),
              ],
              onChanged: (v) {
                if (v != null) toBranchId = v;
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: 14),
            NeonButton(
              label: 'Confirm Transfer',
              variant: NeonButtonVariant.primary,
              expanded: true,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final msg = await cubit.transferStock(
                  fromBranchId: item.branchId,
                  toBranchId: toBranchId,
                  stockItemId: item.id,
                  quantity: int.tryParse(qtyCtrl.text) ?? 1,
                  operatorId: opId,
                );
                if (msg != null && context.mounted) {
                  AppSnack.success(context, msg);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
