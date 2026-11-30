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

/// Screen 2.1: Sales Quotes List (`/sales/quotes`).
class SalesQuotesPage extends StatelessWidget {
  const SalesQuotesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => SalesQuotesCubit(client, branchId: branchId)..load(),
      child: const _SalesQuotesView(),
    );
  }
}

class _SalesQuotesView extends StatelessWidget {
  const _SalesQuotesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<SalesQuotesCubit>();

    return BlocConsumer<SalesQuotesCubit, PaginatedState<SalesQuoteDto>>(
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.navSalesQuotes,
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  NeonButton(
                    label: 'Customers',
                    icon: Icons.people_outline,
                    onPressed: () => context.go('/sales/customers'),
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
                    'SENT',
                    'ACCEPTED',
                    'CONVERTED',
                    'REJECTED',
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
                child: ObsidianDataTable<SalesQuoteDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  columns: const [
                    DataColumn(label: Text('QUOTE #')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('MARGIN %')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rowBuilder: (q) => [
                    DataCell(Text(q.quoteNumber)),
                    DataCell(
                      StatusBadge(
                        label: q.status,
                        tone: q.status == 'CONVERTED'
                            ? StatusTone.available
                            : StatusTone.cyan,
                      ),
                    ),
                    DataCell(Text('\$${q.totalAmount.toStringAsFixed(2)}')),
                    DataCell(Text('${q.estimatedMarginPct.toStringAsFixed(1)}%')),
                    DataCell(
                      q.status != 'CONVERTED'
                          ? NeonButton(
                              label: l10n.actionConvertOrder,
                              dense: true,
                              variant: NeonButtonVariant.primary,
                              onPressed: () async {
                                final order = await cubit.convertQuote(
                                  q.id,
                                  orderNumber:
                                      'SO-${DateTime.now().millisecondsSinceEpoch % 100000}',
                                );
                                if (order != null && context.mounted) {
                                  AppSnack.success(
                                    context,
                                    'Order ${order.orderNumber} created.',
                                  );
                                  context.go('/sales/orders');
                                }
                              },
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                  mobileCardBuilder: (ctx, q) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q.quoteNumber,
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            Text(
                              '\$${q.totalAmount.toStringAsFixed(2)} • ${q.estimatedMarginPct.toStringAsFixed(1)}% margin',
                              style: type.mono10
                                  .copyWith(color: AppPalette.outline),
                            ),
                          ],
                        ),
                        StatusBadge(label: q.status),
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
