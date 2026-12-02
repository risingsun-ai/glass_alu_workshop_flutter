import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_selectable_card.dart';

/// Screen 2.4: CRM Customers & Credit Governance (`/sales/customers`).
/// Supports full CRUD (`/api/sales/customers`) with Stitch-aligned Master-Detail & Modal.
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
  String _search = '';
  String _tierFilter = 'ALL';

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
    final radii = context.radii;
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
        final filtered = state.items.where((c) {
          if (_tierFilter != 'ALL' &&
              c.customerTier.toUpperCase() != _tierFilter) {
            return false;
          }
          if (_search.isNotEmpty) {
            final q = _search.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                c.code.toLowerCase().contains(q);
          }
          return true;
        }).toList();

        if (_selected == null && filtered.isNotEmpty) {
          _selected = filtered.first;
        } else if (_selected != null) {
          _selected = state.items
                  .where((c) => c.id == _selected!.id)
                  .firstOrNull ??
              (filtered.isNotEmpty ? filtered.first : null);
        }

        final totalBalance =
            state.items.fold<double>(0, (s, c) => s + c.currentBalance);
        final totalCredit =
            state.items.fold<double>(0, (s, c) => s + c.creditLimit);
        final vipWholesaleCount = state.items
            .where((c) =>
                c.customerTier.toUpperCase() == 'VIP' ||
                c.customerTier.toUpperCase() == 'WHOLESALE')
            .length;
        final utilization = totalCredit > 0 ? totalBalance / totalCredit : 0.0;

        return ObsidianMasterDetail(
          hasSelection: _selected != null,
          onBackToMaster: () => setState(() => _selected = null),
          header: ObsidianPageHeader(
            breadcrumb: 'SALES & ESTIMATING / CRM CUSTOMERS',
            title: l10n.navSalesCustomers,
            rbacPills: const [
              ObsidianRbacPill(
                label: 'ROLE::SALES_LEAD',
                color: AppPalette.secondary,
              ),
              ObsidianRbacPill(
                label: 'CRM.Write | Credit.Authorize [GRANTED]',
                color: AppPalette.statusAvailable,
              ),
            ],
            actions: [
              NeonButton(
                label: 'Sync Ledger',
                icon: Icons.refresh,
                dense: true,
                onPressed: () => cubit.load(),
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
            tiles: [
              ObsidianKpiTile(
                eyebrow: 'Total Active Accounts',
                value: '${state.items.length}',
                badge: 'DIRECTORY',
                subtitle: 'Active: ${state.items.where((c) => c.isActive).length}',
                accentColor: AppPalette.primaryContainer,
              ),
              ObsidianKpiTile(
                eyebrow: 'Total Credit Exposure',
                value: '\$${totalCredit.toStringAsFixed(0)}',
                badge: '${(utilization * 100).toStringAsFixed(0)}% USED',
                subtitle: 'Facility Aggregate Cap',
                accentColor: AppPalette.statusAvailable,
                progress: utilization.clamp(0.0, 1.0),
              ),
              ObsidianKpiTile(
                eyebrow: 'Open A/R Balance',
                value: '\$${totalBalance.toStringAsFixed(0)}',
                badge: totalBalance > 0 ? 'RECEIVABLE' : 'CLEAR',
                valueColor: totalBalance > 0
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                accentColor: totalBalance > 0
                    ? AppPalette.statusWarning
                    : AppPalette.statusAvailable,
                subtitle:
                    'Headroom: \$${(totalCredit - totalBalance).clamp(0, double.infinity).toStringAsFixed(0)}',
              ),
              ObsidianKpiTile(
                eyebrow: 'VIP / Wholesale Tiers',
                value: '$vipWholesaleCount',
                badge: 'PRIORITY',
                accentColor: AppPalette.secondary,
                subtitle: 'Contract & Trade Accounts',
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianFilterBar(
                searchHint: 'Filter by customer name or code...',
                onSearchChanged: (v) => setState(() => _search = v.trim()),
                onRefresh: () => cubit.load(),
                filterChips: [
                  for (final t in const [
                    'ALL',
                    'RETAIL',
                    'TRADE',
                    'CONTRACTOR',
                    'WHOLESALE',
                    'VIP',
                  ])
                    ChipBadge(
                      label: t,
                      tone: StatusTone.cyan,
                      selected: _tierFilter == t,
                      onTap: () => setState(() => _tierFilter = t),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Expanded(
                child: state.isLoading && filtered.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppPalette.primaryContainer,
                        ),
                      )
                    : filtered.isEmpty
                        ? ObsidianSectionCard(
                            child: Center(
                              child: Text(
                                'No matching customer accounts.',
                                style: type.mono11
                                    .copyWith(color: AppPalette.outline),
                              ),
                            ),
                          )
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final c = filtered[i];
                              final overLimit =
                                  c.currentBalance > c.creditLimit;
                              return ObsidianSelectableCard(
                                title: c.code,
                                subtitle: c.name,
                                badge: StatusBadge(
                                  label: c.customerTier,
                                  tone: _tierTone(c.customerTier),
                                ),
                                trailingPrimary:
                                    '\$${c.currentBalance.toStringAsFixed(2)}',
                                trailingSecondary:
                                    'Limit \$${c.creditLimit.toStringAsFixed(0)}',
                                footerLeft: 'Terms: Net ${c.paymentTermsDays}d',
                                footerRight: c.isActive ? 'ACTIVE' : 'INACTIVE',
                                accentColor: overLimit
                                    ? AppPalette.statusOccupied
                                    : AppPalette.primaryContainer,
                                selected: _selected?.id == c.id,
                                onTap: () => setState(() => _selected = c),
                              );
                            },
                          ),
              ),
            ],
          ),
          detail: _selected == null
              ? ObsidianSectionCard(
                  child: Center(
                    child: Text(
                      'Select a customer account to inspect credit & terms.',
                      style: type.mono11.copyWith(color: AppPalette.outline),
                    ),
                  ),
                )
              : SingleChildScrollView(
                  child: ObsidianSectionCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: 12,
                          runSpacing: 10,
                          alignment: WrapAlignment.spaceBetween,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    StatusBadge(
                                      label: _selected!.isActive
                                          ? 'ACTIVE'
                                          : 'INACTIVE',
                                      tone: _selected!.isActive
                                          ? StatusTone.available
                                          : StatusTone.occupied,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _selected!.code,
                                      style: type.mono11Bold.copyWith(
                                        color: AppPalette.primaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _selected!.name,
                                  style: ObsidianNeonTextStyles.headingMedium
                                      .copyWith(color: AppPalette.onSurface),
                                ),
                                Text(
                                  'Tier: ${_selected!.customerTier} • Net ${_selected!.paymentTermsDays} Days',
                                  style: type.mono10.copyWith(
                                    color: AppPalette.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: 8,
                              children: [
                                NeonButton(
                                  label: 'Edit Dossier',
                                  icon: Icons.edit_outlined,
                                  dense: true,
                                  onPressed: () => _showCustomerModal(
                                    context,
                                    cubit,
                                    existing: _selected,
                                  ),
                                ),
                                NeonButton(
                                  label: 'Deactivate',
                                  icon: Icons.block_outlined,
                                  variant: NeonButtonVariant.danger,
                                  dense: true,
                                  onPressed: () async {
                                    final confirm =
                                        await ObsidianConfirmModal.show(
                                      context,
                                      title: 'Deactivate Customer?',
                                      message:
                                          'Deactivate ${_selected!.name} (${_selected!.code})? Active quotes/orders remain intact.',
                                      confirmLabel: 'Deactivate',
                                      isDanger: true,
                                    );
                                    if (confirm == true) {
                                      final ok = await cubit
                                          .deleteCustomer(_selected!.id);
                                      if (ok && mounted) {
                                        setState(() => _selected = null);
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ObsidianKpiStrip(
                          tiles: [
                            ObsidianKpiTile(
                              eyebrow: 'Credit Limit',
                              value:
                                  '\$${_selected!.creditLimit.toStringAsFixed(0)}',
                              accentColor: AppPalette.primaryContainer,
                              subtitle: 'Authorized Ceiling',
                            ),
                            ObsidianKpiTile(
                              eyebrow: 'Outstanding A/R',
                              value:
                                  '\$${_selected!.currentBalance.toStringAsFixed(2)}',
                              valueColor: _selected!.currentBalance >
                                      _selected!.creditLimit
                                  ? AppPalette.statusOccupied
                                  : AppPalette.statusWarning,
                              accentColor: _selected!.currentBalance >
                                      _selected!.creditLimit
                                  ? AppPalette.statusOccupied
                                  : AppPalette.statusWarning,
                              highlighted: _selected!.currentBalance >
                                  _selected!.creditLimit,
                              subtitle: 'Open Receivables',
                            ),
                            ObsidianKpiTile(
                              eyebrow: 'Available Credit',
                              value:
                                  '\$${(_selected!.creditLimit - _selected!.currentBalance).clamp(0, double.infinity).toStringAsFixed(2)}',
                              valueColor: AppPalette.statusAvailable,
                              accentColor: AppPalette.statusAvailable,
                              subtitle: 'Headroom Remaining',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppPalette.surfaceContainerLowest,
                            borderRadius: radii.defaultBorder,
                            border: Border.all(color: AppPalette.glassStroke),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CREDIT UTILIZATION TELEMETRY',
                                style: type.mono9Bold.copyWith(
                                  color: AppPalette.outline,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: radii.fullBorder,
                                child: LinearProgressIndicator(
                                  value: _selected!.creditLimit > 0
                                      ? (_selected!.currentBalance /
                                              _selected!.creditLimit)
                                          .clamp(0.0, 1.0)
                                      : 0.0,
                                  minHeight: 6,
                                  color: _selected!.currentBalance >
                                          _selected!.creditLimit
                                      ? AppPalette.statusOccupied
                                      : AppPalette.primaryContainer,
                                  backgroundColor: AppPalette.trackBg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
    final contactCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    var tier = existing?.customerTier.toUpperCase() ?? 'CONTRACTOR';
    final tierOptions = <String>[
      'RETAIL',
      'TRADE',
      'CONTRACTOR',
      'WHOLESALE',
      'VIP',
      if (!{'RETAIL', 'TRADE', 'CONTRACTOR', 'WHOLESALE', 'VIP'}.contains(tier))
        tier,
    ];
    var isActive = existing?.isActive ?? true;

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => ObsidianModal(
          title: existing == null
              ? 'Create CRM Customer Account'
              : 'Edit Customer Dossier',
          subtitle: 'SALES CRM DIRECTORY // CREDIT & TERMS GOVERNANCE',
          endpointTag: existing == null
              ? 'POST /api/sales/customers'
              : 'PUT /api/sales/customers/${existing.id}',
          roleTag: 'ROLE::ESTIMATOR+',
          icon: existing == null
              ? Icons.person_add_alt_1
              : Icons.edit_note_outlined,
          primaryLabel:
              existing == null ? 'Create Customer' : 'Save Dossier Changes',
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianModalSection(
                number: '01',
                title: 'Account Identity & Tier',
                tag: 'MASTER RECORD',
                icon: Icons.badge_outlined,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: codeCtrl,
                            enabled: existing == null,
                            decoration: const InputDecoration(
                              labelText: 'CUSTOMER CODE',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'LEGAL / COMPANY NAME',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: tier,
                      dropdownColor: AppPalette.surfaceContainerLow,
                      decoration: const InputDecoration(
                        labelText: 'COMMERCIAL TIER',
                      ),
                      items: [
                        for (final t in tierOptions)
                          DropdownMenuItem(value: t, child: Text(t)),
                      ],
                      onChanged: (v) => setState(() => tier = v ?? tier),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '02',
                title: 'Credit Governance & Payment Terms',
                tag: 'RISK CONTROL',
                icon: Icons.credit_score_outlined,
                accentColor: AppPalette.secondary,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: creditCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'CREDIT LIMIT (USD)',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: termsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'PAYMENT TERMS (DAYS)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (existing != null) ...[
                      const SizedBox(height: 10),
                      SwitchListTile(
                        value: isActive,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Account Active'),
                        activeThumbColor: AppPalette.primaryContainer,
                        onChanged: (v) => setState(() => isActive = v),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '03',
                title: 'Primary Contact (Optional)',
                tag: 'COMMUNICATIONS',
                icon: Icons.contact_phone_outlined,
                child: Column(
                  children: [
                    TextField(
                      controller: contactCtrl,
                      decoration: const InputDecoration(
                        labelText: 'CONTACT PERSON',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: phoneCtrl,
                            decoration:
                                const InputDecoration(labelText: 'PHONE'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: emailCtrl,
                            decoration:
                                const InputDecoration(labelText: 'EMAIL'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final payload = <String, dynamic>{
        'code': codeCtrl.text.trim(),
        'name': nameCtrl.text.trim(),
        'customer_tier': tier,
        'credit_limit': double.tryParse(creditCtrl.text) ?? 0,
        'payment_terms_days': int.tryParse(termsCtrl.text) ?? 30,
        if (contactCtrl.text.trim().isNotEmpty)
          'contact_person': contactCtrl.text.trim(),
        if (phoneCtrl.text.trim().isNotEmpty) 'phone': phoneCtrl.text.trim(),
        if (emailCtrl.text.trim().isNotEmpty) 'email': emailCtrl.text.trim(),
        if (existing != null) 'is_active': isActive,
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
