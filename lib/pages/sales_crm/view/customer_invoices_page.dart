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

/// Screen 2.3: Customer Invoices & Multi-Tender Payment Sheet (`/sales/invoices`).
class CustomerInvoicesPage extends StatelessWidget {
  const CustomerInvoicesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => CustomerInvoicesCubit(client, branchId: branchId)..load(),
      child: const _CustomerInvoicesView(),
    );
  }
}

class _CustomerInvoicesView extends StatelessWidget {
  const _CustomerInvoicesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<CustomerInvoicesCubit>();

    return BlocConsumer<CustomerInvoicesCubit,
        PaginatedState<CustomerInvoiceDto>>(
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
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.navSalesInvoices,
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
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ObsidianDataTable<CustomerInvoiceDto>(
                  items: state.items,
                  isLoading: state.isLoading,
                  emptyMessage: l10n.emptyListMessage,
                  meta: state.meta,
                  onPageChanged: (p) => cubit.load(page: p),
                  columns: const [
                    DataColumn(label: Text('INVOICE #')),
                    DataColumn(label: Text('STATUS')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('BALANCE DUE')),
                    DataColumn(label: Text('ACTIONS')),
                  ],
                  rowBuilder: (inv) => [
                    DataCell(Text(inv.invoiceNumber)),
                    DataCell(
                      StatusBadge(
                        label: inv.status,
                        tone: inv.status == 'PAID'
                            ? StatusTone.available
                            : StatusTone.warning,
                      ),
                    ),
                    DataCell(Text('\$${inv.totalAmount.toStringAsFixed(2)}')),
                    DataCell(Text('\$${inv.balanceDue.toStringAsFixed(2)}')),
                    DataCell(
                      inv.balanceDue > 0
                          ? NeonButton(
                              label: l10n.actionPay,
                              dense: true,
                              variant: NeonButtonVariant.primary,
                              onPressed: () =>
                                  _showPaymentSheet(context, cubit, inv),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                  mobileCardBuilder: (ctx, inv) => GlassPanel(
                    type: GlassPanelType.flat,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              inv.invoiceNumber,
                              style: type.mono12Bold
                                  .copyWith(color: AppPalette.primaryContainer),
                            ),
                            Text(
                              'Due: \$${inv.balanceDue.toStringAsFixed(2)}',
                              style: type.mono10
                                  .copyWith(color: AppPalette.outline),
                            ),
                          ],
                        ),
                        if (inv.balanceDue > 0)
                          NeonButton(
                            label: l10n.actionPay,
                            dense: true,
                            onPressed: () =>
                                _showPaymentSheet(context, cubit, inv),
                          )
                        else
                          StatusBadge(
                            label: inv.status,
                            tone: StatusTone.available,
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

  Future<void> _showPaymentSheet(
    BuildContext context,
    CustomerInvoicesCubit cubit,
    CustomerInvoiceDto inv,
  ) async {
    final amtCtrl = TextEditingController(
      text: inv.balanceDue.toStringAsFixed(2),
    );
    final refCtrl = TextEditingController();
    var method = 'BANK_TRANSFER';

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
              'Record Payment — ${inv.invoiceNumber}',
              style: context.type.sans14Bold
                  .copyWith(color: AppPalette.primaryContainer),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: method,
              dropdownColor: AppPalette.chromeCard,
              items: const [
                DropdownMenuItem(value: 'CASH', child: Text('CASH')),
                DropdownMenuItem(value: 'CARD', child: Text('CARD')),
                DropdownMenuItem(
                  value: 'BANK_TRANSFER',
                  child: Text('BANK_TRANSFER'),
                ),
                DropdownMenuItem(
                  value: 'MOBILE_MONEY',
                  child: Text('MOBILE_MONEY'),
                ),
                DropdownMenuItem(
                  value: 'CREDIT_ACCOUNT',
                  child: Text('CREDIT_ACCOUNT'),
                ),
              ],
              onChanged: (v) {
                if (v != null) method = v;
              },
            ),
            const SizedBox(height: 8),
            TextField(
              controller: amtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: refCtrl,
              decoration: const InputDecoration(labelText: 'Reference No'),
            ),
            const SizedBox(height: 14),
            NeonButton(
              label: 'Submit Payment',
              variant: NeonButtonVariant.primary,
              expanded: true,
              onPressed: () async {
                Navigator.of(ctx).pop();
                final msg = await cubit.recordPayment(
                  inv.id,
                  paymentNumber:
                      'PAY-${DateTime.now().millisecondsSinceEpoch % 100000}',
                  paymentMethod: method,
                  amount: double.tryParse(amtCtrl.text) ?? inv.balanceDue,
                  referenceNo: refCtrl.text.trim(),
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
