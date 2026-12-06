import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/cubit/cutting_jobs_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:go_router/go_router.dart';

/// Screen 3.1: Cutting Jobs Queue (`/cutting/jobs`).
class CuttingJobsQueuePage extends StatelessWidget {
  const CuttingJobsQueuePage({
    super.key,
    required this.client,
    this.initialSalesOrderId,
  });
  final GlassAluApiClient client;
  final String? initialSalesOrderId;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => CuttingJobsQueueCubit(
        client,
        branchId: branchId,
        salesOrderId: initialSalesOrderId,
      )..load(),
      child: _CuttingJobsQueueView(client: client),
    );
  }
}

class _CuttingJobsQueueView extends StatelessWidget {
  const _CuttingJobsQueueView({required this.client});
  final GlassAluApiClient client;

  StatusTone _toneFor(String status) => switch (status) {
        'COMPLETED' => StatusTone.available,
        'RELEASED' => StatusTone.cyan,
        'RESERVED' => StatusTone.warning,
        'CANCELLED' => StatusTone.occupied,
        _ => StatusTone.neutral,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<CuttingJobsQueueCubit>();

    return BlocConsumer<CuttingJobsQueueCubit,
        PaginatedState<CuttingJobSummaryDto>>(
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
        final activeOrderId = state.filters['sales_order_id'] as String?;

        return Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb: 'MANUFACTURING / CNC CUTTING & NESTING QUEUE',
                title: l10n.navCuttingJobs,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'ROLE::OPERATOR+',
                    color: AppPalette.secondary,
                  ),
                  ObsidianRbacPill(
                    label: 'jobs:optimize [ACTIVE]',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                actions: [
                  NeonButton(
                    label: l10n.actionCreate,
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => context.go('/cutting/jobs/new'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ObsidianFilterBar(
                searchHint: l10n.searchHint,
                onSearchChanged: cubit.setSearch,
                onRefresh: () => cubit.load(),
                filterChips: [
                  for (final s in const [
                    null,
                    'DRAFT',
                    'RESERVED',
                    'RELEASED',
                    'COMPLETED',
                    'CANCELLED',
                  ])
                    ChipBadge(
                      label: s ?? 'ALL',
                      selected: activeStatus == s,
                      onTap: () => cubit.setFilter('status', s),
                    ),
                  if (activeOrderId != null && activeOrderId.isNotEmpty)
                    ChipBadge(
                      label: 'Sales Order Filter • Clear',
                      tone: StatusTone.cyan,
                      selected: true,
                      onTap: () => cubit.setFilter('sales_order_id', null),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ObsidianDataTable<CuttingJobSummaryDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  onRowTap: (j) => context.go('/cutting/jobs/${j.id}/optimize'),
                  columns: const [
                    DataColumn(label: Text('JOB #')),
                    DataColumn(label: Text('SALES ORDER')),
                    DataColumn(label: Text('CUSTOMER')),
                    DataColumn(label: Text('MATERIAL')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('UTIL %')),
                    DataColumn(label: Text('SHEET COST')),
                  ],
                  rowBuilder: (j) => [
                    DataCell(Text(j.jobNumber)),
                    DataCell(
                      j.salesOrderId != null && j.salesOrderId!.isNotEmpty
                          ? InkWell(
                              onTap: () => context.go(
                                '/sales/orders/${j.salesOrderId}',
                              ),
                              child: Text(
                                '${j.salesOrderNumber ?? j.salesOrderId} →',
                                style: type.mono11Bold.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                            )
                          : const Text('-'),
                    ),
                    DataCell(Text(j.customerName ?? '-')),
                    DataCell(Text(j.materialCode.isNotEmpty ? j.materialCode : '-')),
                    DataCell(
                      StatusBadge(label: j.status, tone: _toneFor(j.status)),
                    ),
                    DataCell(Text('${j.overallUtilizationPct.toStringAsFixed(1)}%')),
                    DataCell(Text('\$${j.totalSheetCost.toStringAsFixed(2)}')),
                  ],
                  mobileCardBuilder: (ctx, j) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              j.jobNumber,
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            Text(
                              j.customerName ?? '-',
                              style: type.mono10
                                  .copyWith(color: AppPalette.outline),
                            ),
                            if (j.salesOrderId != null &&
                                j.salesOrderId!.isNotEmpty)
                              InkWell(
                                onTap: () => context.go(
                                  '/sales/orders/${j.salesOrderId}',
                                ),
                                child: Text(
                                  'Order: ${j.salesOrderNumber ?? j.salesOrderId} →',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.secondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        StatusBadge(label: j.status, tone: _toneFor(j.status)),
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
