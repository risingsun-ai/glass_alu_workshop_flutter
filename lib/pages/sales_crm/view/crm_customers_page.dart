import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';

/// Screen 2.4: CRM Customers & Credit Governance (`/sales/customers`).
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

class _CrmCustomersView extends StatefulWidget {
  const _CrmCustomersView();

  @override
  State<_CrmCustomersView> createState() => _CrmCustomersViewState();
}

class _CrmCustomersViewState extends State<_CrmCustomersView> {
  CustomerDto? _selected;

  StatusTone _tierTone(String tier) {
    switch (tier.toUpperCase()) {
      case 'VIP':
      case 'ENTERPRISE':
        return StatusTone.available;
      case 'CONTRACTOR':
      case 'WHOLESALE':
        return StatusTone.cyan;
      default:
        return StatusTone.warning;
    }
  }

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
        final items = state.items;
        if (_selected == null && items.isNotEmpty) {
          _selected = items.first;
        }
        final totalBalance =
            items.fold<double>(0, (s, c) => s + c.currentBalance);
        final totalCredit =
            items.fold<double>(0, (s, c) => s + c.creditLimit);

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SALES CRM / CUSTOMER DIRECTORY',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    l10n.navSalesCustomers,
                    style: type.sans18.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              NeonButton(
                label: 'New Customer',
                icon: Icons.person_add_alt_1,
                variant: NeonButtonVariant.primary,
                dense: true,
                onPressed: () => _showCustomerModal(context, cubit),
              ),
            ],
          ),
          kpiStrip: ObsidianKpiStrip(
            cards: [
              MetricCard(
                label: 'Active Accounts',
                value: '${items.length}',
                icon: Icons.groups_outlined,
                tone: StatusTone.cyan,
              ),
              MetricCard(
                label: 'Total AR Balance',
                value: '\$${totalBalance.toStringAsFixed(0)}',
                icon: Icons.account_balance_wallet_outlined,
                tone: totalBalance > 0 ? StatusTone.warning : StatusTone.available,
              ),
              MetricCard(
                label: 'Credit Exposure Cap',
                value: '\$${totalCredit.toStringAsFixed(0)}',
                icon: Icons.credit_score_outlined,
                tone: StatusTone.available,
              ),
            ],
          ),
          master: state.isLoading && items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final c = items[i];
                    return ObsidianSelectableCard(
                      title: c.name,
                      subtitle: c.code,
                      badge: StatusBadge(
                        label: c.customerTier,
                        tone: _tierTone(c.customerTier),
                      ),
                      trailingPrimary:
                          '\$${c.currentBalance.toStringAsFixed(2)}',
                      trailingSecondary:
                          'Limit \$${c.creditLimit.toStringAsFixed(0)}',
                      footerLeft: 'Terms: ${c.paymentTermsDays}d',
                      footerRight: c.isActive ? 'ACTIVE' : 'INACTIVE',
                      accentColor: c.currentBalance > c.creditLimit
                          ? AppPalette.statusOccupied
                          : AppPalette.primaryContainer,
                      selected: _selected?.id == c.id,
                      onTap: () => setState(() => _selected = c),
                    );
                  },
                ),
          detail: _selected == null
              ? const GlassPanel(
                  child: Center(child: Text('Select a customer')),
                )
              : GlassPanel(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selected!.name,
                                style: type.sans18.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${_selected!.code} • Tier ${_selected!.customerTier}',
                                style: type.mono11.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            children: [
                              NeonButton(
                                label: 'Edit',
                                icon: Icons.edit_outlined,
                                dense: true,
                                onPressed: () => _showCustomerModal(
                                  context,
                                  cubit,
                                  existing: _selected,
                                ),
                              ),
                              NeonButton(
                                label: 'Delete',
                                icon: Icons.delete_outline,
                                variant: NeonButtonVariant.danger,
                                dense: true,
                                onPressed: () async {
                                  final ok =
                                      await cubit.deleteCustomer(_selected!.id);
                                  if (ok && mounted) {
                                    setState(() => _selected = null);
                                  }
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          MetricCard(
                            label: 'Current Balance',
                            value:
                                '\$${_selected!.currentBalance.toStringAsFixed(2)}',
                            tone: _selected!.currentBalance >
                                    _selected!.creditLimit
                                ? StatusTone.occupied
                                : StatusTone.warning,
                          ),
                          MetricCard(
                            label: 'Credit Limit',
                            value:
                                '\$${_selected!.creditLimit.toStringAsFixed(2)}',
                            tone: StatusTone.cyan,
                          ),
                          MetricCard(
                            label: 'Payment Terms',
                            value: '${_selected!.paymentTermsDays} days',
                            tone: StatusTone.available,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Future<void> _showCustomerModal(
    BuildContext context,
    CrmCustomersCubit cubit, {
    CustomerDto? existing,
  }) async {
    final codeCtrl = TextEditingController(
      text: existing?.code ??
          'CUST-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
    );
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final creditCtrl = TextEditingController(
      text: (existing?.creditLimit ?? 50000).toStringAsFixed(0),
    );
    final termsCtrl = TextEditingController(
      text: '${existing?.paymentTermsDays ?? 30}',
    );
    var tier = existing?.customerTier ?? 'CONTRACTOR';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: Text(existing == null ? 'New Customer' : 'Edit Customer'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: codeCtrl,
                  decoration: const InputDecoration(labelText: 'Customer Code'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Customer Name'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: tier,
                  decoration: const InputDecoration(labelText: 'Customer Tier'),
                  items: const [
                    DropdownMenuItem(value: 'RETAIL', child: Text('RETAIL')),
                    DropdownMenuItem(
                      value: 'CONTRACTOR',
                      child: Text('CONTRACTOR'),
                    ),
                    DropdownMenuItem(
                      value: 'WHOLESALE',
                      child: Text('WHOLESALE'),
                    ),
                    DropdownMenuItem(value: 'VIP', child: Text('VIP')),
                  ],
                  onChanged: (v) => setState(() => tier = v ?? tier),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: creditCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Credit Limit'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: termsCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Payment Terms (Days)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (ok == true) {
      final payload = {
        'code': codeCtrl.text.trim(),
        'name': nameCtrl.text.trim(),
        'customer_tier': tier,
        'credit_limit': double.tryParse(creditCtrl.text) ?? 0,
        'payment_terms_days': int.tryParse(termsCtrl.text) ?? 30,
      };
      final saved = existing == null
          ? await cubit.createCustomer(payload)
          : await cubit.updateCustomer(existing.id, payload);
      if (saved != null && mounted) {
        setState(() => _selected = saved);
      }
    }
  }
}
