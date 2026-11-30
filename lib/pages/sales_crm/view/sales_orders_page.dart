import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.2: Sales Orders Hub (`/sales/orders`).
class SalesOrdersPage extends StatelessWidget {
  const SalesOrdersPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => SalesOrdersCubit(client, branchId: branchId)..load(),
      child: const _SalesOrdersView(),
    );
  }
}

class _SalesOrdersView extends StatelessWidget {
  const _SalesOrdersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<SalesOrdersCubit>();

    return BlocConsumer<SalesOrdersCubit, PaginatedState<SalesOrderDto>>(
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
        final activeStatus = state.filters['status'] as String?;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.navSalesOrders,
                style: type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ObsidianFilterBar(
                searchHint: l10n.searchHint,
                onSearchChanged: cubit.setSearch,
                onRefresh: () => cubit.load(),
                filterChips: [
                  for (final s in const [
                    null,
                    'CONFIRMED',
                    'IN_PRODUCTION',
                    'READY_FOR_DISPATCH',
                    'DELIVERED',
                    'INVOICED',
                  ])
                    ChipBadge(
                      label: s ?? 'ALL',
                      selected: activeStatus == s,
                      onTap: () => cubit.setFilter('status', s),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ObsidianDataTable<SalesOrderDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  columns: const [
                    DataColumn(label: Text('ORDER #')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rowBuilder: (o) => [
                    DataCell(Text(o.orderNumber)),
                    DataCell(
                      StatusBadge(
                        label: o.status,
                        tone: o.status == 'INVOICED'
                            ? StatusTone.available
                            : StatusTone.cyan,
                      ),
                    ),
                    DataCell(Text('\$${o.totalAmount.toStringAsFixed(2)}')),
                    DataCell(
                      o.status != 'INVOICED' && o.status != 'CANCELLED'
                          ? NeonButton(
                              label: l10n.actionIssueInvoice,
                              dense: true,
                              variant: NeonButtonVariant.primary,
                              onPressed: () async {
                                final inv = await cubit.issueInvoice(
                                  o.id,
                                  invoiceNumber:
                                      'CINV-${DateTime.now().millisecondsSinceEpoch % 100000}',
                                );
                                if (inv != null && context.mounted) {
                                  AppSnack.success(
                                    context,
                                    'Invoice ${inv.invoiceNumber} issued.',
                                  );
                                  context.go('/sales/invoices');
                                }
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                  mobileCardBuilder: (ctx, o) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.orderNumber,
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            Text(
                              '\$${o.totalAmount.toStringAsFixed(2)}',
                              style: type.mono10
                                  .copyWith(color: AppPalette.outline),
                            ),
                          ],
                        ),
                        StatusBadge(label: o.status),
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
}
