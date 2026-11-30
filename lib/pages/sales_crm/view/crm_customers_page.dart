import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_data_table.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';

/// Screen 2.4: CRM Customers (`/sales/customers`).
class CrmCustomersPage extends StatelessWidget {
  const CrmCustomersPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CrmCustomersCubit(client)..load(),
      child: const _CrmCustomersView(),
    );
  }
}

class _CrmCustomersView extends StatelessWidget {
  const _CrmCustomersView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<CrmCustomersCubit>();

    return BlocConsumer<CrmCustomersCubit, PaginatedState<CustomerDto>>(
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
        final activeTier = state.filters['tier'] as String?;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'CRM Customers',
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
                  for (final t in const [
                    null,
                    'RETAIL',
                    'CONTRACTOR',
                    'TRADE',
                    'CORPORATE',
                  ])
                    ChipBadge(
                      label: t ?? 'ALL',
                      selected: activeTier == t,
                      onTap: () => cubit.setFilter('tier', t),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ObsidianDataTable<CustomerDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  columns: const [
                    DataColumn(label: Text('NAME')),
                    DataColumn(label: Text('TIER')),
                    DataColumn(label: Text('BALANCE')),
                    DataColumn(label: Text('CREDIT LIMIT')),
                  ],
                  rowBuilder: (c) => [
                    DataCell(Text(c.name)),
                    DataCell(StatusBadge(label: c.customerTier)),
                    DataCell(Text('\$${c.currentBalance.toStringAsFixed(2)}')),
                    DataCell(Text('\$${c.creditLimit.toStringAsFixed(2)}')),
                  ],
                  mobileCardBuilder: (ctx, c) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.name,
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            Text(
                              'Bal: \$${c.currentBalance.toStringAsFixed(2)}',
                              style: type.mono10
                                  .copyWith(color: AppPalette.outline),
                            ),
                          ],
                        ),
                        StatusBadge(label: c.customerTier),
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
