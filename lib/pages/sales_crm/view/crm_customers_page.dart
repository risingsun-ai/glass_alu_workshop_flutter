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
import 'package:go_router/go_router.dart';

/// Screen 2.4: CRM Customers & Credit Governance (`/sales/customers` & `/sales/customers/:id`).
/// Supports full CRUD (`/api/sales/customers`) and Customer 360° traceability.
class CrmCustomersPage extends StatelessWidget {
  const CrmCustomersPage({
    super.key,
    required this.client,
    this.initialCustomerId,
  });
  final GlassAluApiClient client;
  final String? initialCustomerId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CrmCustomersCubit(client)..load(),
      child: _CrmCustomersView(initialCustomerId: initialCustomerId),
    );
  }
}

class _CrmCustomersView extends StatefulWidget {
  const _CrmCustomersView({this.initialCustomerId});
  final String? initialCustomerId;

  @override
  State<_CrmCustomersView> createState() => _CrmCustomersViewState();
}

class _CrmCustomersViewState extends State<_CrmCustomersView> {
  CustomerDto? _selected;
  Customer360Data? _customer360;
  bool _loading360 = false;
  bool _initialHandled = false;
  String _search = '';
  String _tierFilter = 'ALL';
  bool? _activeFilter;

  @override
  void initState() {
    super.initState();
    if (widget.initialCustomerId != null &&
        widget.initialCustomerId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _loadCustomerById(
          context.read<CrmCustomersCubit>(),
          widget.initialCustomerId!,
        );
      });
    }
  }

  Future<void> _loadCustomerById(
    CrmCustomersCubit cubit,
    String customerId,
  ) async {
    final c = await cubit.getCustomerById(customerId);
    if (!mounted || c == null) return;
    await _selectCustomer(cubit, c);
  }

  Future<void> _selectCustomer(
    CrmCustomersCubit cubit,
    CustomerDto c,
  ) async {
    setState(() {
      _selected = c;
      _loading360 = true;
      _customer360 = null;
    });
    final data = await cubit.loadCustomer360(c.id);
    if (!mounted || _selected?.id != c.id) return;
    setState(() {
      _customer360 = data;
      _loading360 = false;
    });
  }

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

        if (!_initialHandled && filtered.isNotEmpty) {
          _initialHandled = true;
          CustomerDto? target;
          if (widget.initialCustomerId != null) {
            target = state.items
                .where((c) => c.id == widget.initialCustomerId)
                .firstOrNull;
          }
          if (target != null || widget.initialCustomerId == null) {
            final resolved = target ?? filtered.first;
            _selected ??= resolved;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _selectCustomer(cubit, resolved);
            });
          }
        } else if (_selected != null) {
          final updated = state.items
              .where((c) => c.id == _selected!.id)
              .firstOrNull;
          if (updated != null) {
            _selected = updated;
          }
        }
        final pagination = state.meta;
        final currentPage = pagination?.page ?? state.query.page ?? 1;
        final totalPages = pagination?.totalPages ?? 1;
        final totalEntries = pagination?.total ?? state.items.length;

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
                label: l10n.salesSyncLedger,
                icon: Icons.refresh,
                dense: true,
                onPressed: () => cubit.load(),
              ),
              NeonButton(
                label: l10n.salesNewCustomer,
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
                subtitle: l10n.salesCustomersActiveCount(
                  state.items.where((c) => c.isActive).length,
                ),
                accentColor: AppPalette.primaryContainer,
              ),
              ObsidianKpiTile(
                eyebrow: 'Total Credit Exposure',
                value: '\$${totalCredit.toStringAsFixed(0)}',
                badge: '${(utilization * 100).toStringAsFixed(0)}% USED',
                subtitle: l10n.salesFacilityAggregateCap,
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
                subtitle: l10n.salesContractTradeAccounts,
              ),
            ],
          ),
          master: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianFilterBar(
                searchHint: l10n.salesFilterCustomerHint,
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
                      onTap: () {
                        setState(() => _tierFilter = t);
                        cubit.setFilter(
                          'customer_tier',
                          t == 'ALL' ? null : t,
                        );
                      },
                    ),
                  ChipBadge(
                    label: _activeFilter == null
                        ? 'STATUS: ALL'
                        : (_activeFilter! ? 'ACTIVE ONLY' : 'INACTIVE ONLY'),
                    tone: _activeFilter == false
                        ? StatusTone.occupied
                        : StatusTone.available,
                    selected: _activeFilter != null,
                    onTap: () {
                      final next = _activeFilter == null
                          ? true
                          : (_activeFilter! ? false : null);
                      setState(() => _activeFilter = next);
                      cubit.setFilter('is_active', next);
                    },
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
                                onTap: () => _selectCustomer(cubit, c),
                              );
                            },
                          ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLowest,
                  borderRadius: radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'PAGE $currentPage OF $totalPages • $totalEntries TOTAL',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: currentPage > 1
                              ? () => cubit.load(page: currentPage - 1)
                              : null,
                          icon: const Icon(Icons.chevron_left, size: 18),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: currentPage < totalPages
                              ? () => cubit.load(page: currentPage + 1)
                              : null,
                          icon: const Icon(Icons.chevron_right, size: 18),
                        ),
                      ],
                    ),
                  ],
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
                                  label: l10n.salesEditDossier,
                                  icon: Icons.edit_outlined,
                                  dense: true,
                                  onPressed: () => _showCustomerModal(
                                    context,
                                    cubit,
                                    existing: _selected,
                                  ),
                                ),
                                NeonButton(
                                  label: l10n.salesDeactivate,
                                  icon: Icons.block_outlined,
                                  variant: NeonButtonVariant.danger,
                                  dense: true,
                                  onPressed: () async {
                                    final confirm =
                                        await ObsidianConfirmModal.show(
                                      context,
                                      title: l10n.salesDeactivateCustomerTitle,
                                      message:
                                          'Deactivate ${_selected!.name} (${_selected!.code})? Active quotes/orders remain intact.',
                                      confirmLabel: l10n.salesDeactivate,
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
                              subtitle: l10n.salesAuthorizedCeiling,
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
                              subtitle: l10n.salesOpenReceivables,
                            ),
                            ObsidianKpiTile(
                              eyebrow: 'Available Credit',
                              value:
                                  '\$${(_selected!.creditLimit - _selected!.currentBalance).clamp(0, double.infinity).toStringAsFixed(2)}',
                              valueColor: AppPalette.statusAvailable,
                              accentColor: AppPalette.statusAvailable,
                              subtitle: l10n.salesHeadroomRemaining,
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
                        if (_selected!.contactPerson != null ||
                            _selected!.phone != null ||
                            _selected!.email != null ||
                            _selected!.taxId != null ||
                            _selected!.billingAddress != null ||
                            _selected!.shippingAddress != null) ...[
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
                                  'CONTACT & BILLING DOSSIER',
                                  style: type.mono9Bold.copyWith(
                                    color: AppPalette.outline,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 18,
                                  runSpacing: 8,
                                  children: [
                                    if (_selected!.contactPerson != null &&
                                        _selected!.contactPerson!.isNotEmpty)
                                      Text(
                                        'Contact: ${_selected!.contactPerson}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                      ),
                                    if (_selected!.phone != null &&
                                        _selected!.phone!.isNotEmpty)
                                      Text(
                                        'Phone: ${_selected!.phone}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                      ),
                                    if (_selected!.email != null &&
                                        _selected!.email!.isNotEmpty)
                                      Text(
                                        'Email: ${_selected!.email}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                      ),
                                    if (_selected!.taxId != null &&
                                        _selected!.taxId!.isNotEmpty)
                                      Text(
                                        'Tax ID: ${_selected!.taxId}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurface,
                                        ),
                                      ),
                                    if (_selected!.billingAddress != null &&
                                        _selected!.billingAddress!.isNotEmpty)
                                      Text(
                                        'Billing: ${_selected!.billingAddress}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                    if (_selected!.shippingAddress != null &&
                                        _selected!.shippingAddress!.isNotEmpty)
                                      Text(
                                        'Shipping: ${_selected!.shippingAddress}',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.onSurfaceVariant,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _Customer360Section(
                          customer: _selected!,
                          data: _customer360,
                          isLoading: _loading360,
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
    final contactCtrl =
        TextEditingController(text: existing?.contactPerson ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final taxIdCtrl = TextEditingController(text: existing?.taxId ?? '');
    final billingCtrl =
        TextEditingController(text: existing?.billingAddress ?? '');
    final shippingCtrl =
        TextEditingController(text: existing?.shippingAddress ?? '');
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
        builder: (ctx, setState) {
          final modalL10n = AppLocalizations.of(ctx);
          return ObsidianModal(
            title: existing == null
                ? modalL10n.salesNewCustomer
                : '${modalL10n.salesEditDossier} // ${existing.code}',
            subtitle: modalL10n.salesCrmModalSubtitle,
            endpointTag: existing == null
                ? 'POST /api/sales/customers'
                : 'PUT /api/sales/customers/${existing.id}',
            roleTag: 'ROLE::ESTIMATOR+',
            icon: existing == null
                ? Icons.person_add_alt_1
                : Icons.edit_note_outlined,
            primaryLabel: existing == null
                ? modalL10n.salesNewCustomer
                : modalL10n.salesEditDossier,
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
                ObsidianModalSection(
                  number: '01',
                  title: modalL10n.salesAccountIdentityTier,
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
                              decoration: InputDecoration(
                                labelText: modalL10n.salesCustomerCode,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: nameCtrl,
                              decoration: InputDecoration(
                                labelText: modalL10n.salesLegalCompanyName,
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
                      decoration: InputDecoration(
                        labelText: modalL10n.salesCommercialTier,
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
                  title: modalL10n.salesCreditGovernanceTerms,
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
                              decoration: InputDecoration(
                                labelText: modalL10n.salesCreditLimitUsd,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: termsCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: modalL10n.salesPaymentTermsDays,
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
                          title: Text(modalL10n.salesAccountActive),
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
                  title: modalL10n.salesPrimaryContactOptional,
                  tag: 'COMMUNICATIONS',
                  icon: Icons.contact_phone_outlined,
                  child: Column(
                    children: [
                      TextField(
                        controller: contactCtrl,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesContactPerson,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: phoneCtrl,
                              decoration:
                                  InputDecoration(labelText: modalL10n.salesPhone),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: emailCtrl,
                              decoration:
                                  InputDecoration(labelText: modalL10n.salesEmail),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: taxIdCtrl,
                        decoration: const InputDecoration(labelText: 'Tax ID'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: billingCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Billing Address'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: shippingCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Shipping Address'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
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
        if (taxIdCtrl.text.trim().isNotEmpty) 'tax_id': taxIdCtrl.text.trim(),
        if (billingCtrl.text.trim().isNotEmpty)
          'billing_address': billingCtrl.text.trim(),
        if (shippingCtrl.text.trim().isNotEmpty)
          'shipping_address': shippingCtrl.text.trim(),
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

class _Customer360Section extends StatelessWidget {
  const _Customer360Section({
    required this.customer,
    required this.data,
    required this.isLoading,
  });

  final CustomerDto customer;
  final Customer360Data? data;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;
    final aging = data?.arAging;
    final summary = data?.summary;
    final quotes = data?.quotes ?? const <SalesQuoteSummaryDto>[];
    final orders = data?.orders ?? const <SalesOrderSummaryDto>[];
    final invoices = data?.invoices ?? const <CustomerInvoiceDto>[];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLow,
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'CUSTOMER 360° // SALES & AR EXPOSURE',
                style: type.mono10.copyWith(
                  color: AppPalette.primaryContainer,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              NeonButton(
                label: 'New Quote',
                icon: Icons.add_circle_outline,
                dense: true,
                variant: NeonButtonVariant.primary,
                onPressed: () =>
                    context.go('/sales/quotes/new?customer_id=${customer.id}'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isLoading)
            const LinearProgressIndicator(minHeight: 2)
          else ...[
            if (summary != null || aging != null) ...[
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  if (summary != null) ...[
                    _miniStat(
                      context,
                      'GROSS REVENUE',
                      '\$${summary.grossRevenue.toStringAsFixed(2)}',
                      AppPalette.statusAvailable,
                    ),
                    _miniStat(
                      context,
                      'CONVERSION',
                      '${summary.quoteConversionRatePct.toStringAsFixed(0)}% (${summary.quotesConverted}/${summary.quotesCreated})',
                      AppPalette.secondary,
                    ),
                  ],
                  if (aging != null) ...[
                    _miniStat(
                      context,
                      'AR OUTSTANDING',
                      '\$${aging.totalOutstanding.toStringAsFixed(2)}',
                      aging.totalOutstanding > 0
                          ? AppPalette.statusWarning
                          : AppPalette.statusAvailable,
                    ),
                    _miniStat(
                      context,
                      'OVERDUE (31d+)',
                      '\$${(aging.days31To60Overdue + aging.days60PlusOverdue).toStringAsFixed(2)}',
                      (aging.days31To60Overdue + aging.days60PlusOverdue) > 0
                          ? AppPalette.statusOccupied
                          : AppPalette.outline,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
            ],
            _relationGroup(
              context,
              title: 'RECENT QUOTES (${quotes.length})',
              viewAllRoute: '/sales/quotes?customer_id=${customer.id}',
              emptyText: 'No quotes for this customer.',
              chips: [
                for (final q in quotes)
                  _linkChip(
                    context,
                    label: '${q.quoteNumber} • ${q.status}',
                    sub: '\$${q.totalAmount.toStringAsFixed(2)}',
                    color: AppPalette.primaryContainer,
                    onTap: () => context.go('/sales/quotes/${q.id}'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _relationGroup(
              context,
              title: 'RECENT SALES ORDERS (${orders.length})',
              viewAllRoute: '/sales/orders?customer_id=${customer.id}',
              emptyText: 'No sales orders for this customer.',
              chips: [
                for (final o in orders)
                  _linkChip(
                    context,
                    label: '${o.orderNumber} • ${o.status}',
                    sub: '\$${o.totalAmount.toStringAsFixed(2)}',
                    color: AppPalette.secondary,
                    onTap: () => context.go('/sales/orders/${o.id}'),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            _relationGroup(
              context,
              title: 'RECENT CUSTOMER INVOICES (${invoices.length})',
              viewAllRoute: '/sales/invoices?customer_id=${customer.id}',
              emptyText: 'No invoices issued for this customer.',
              chips: [
                for (final inv in invoices)
                  _linkChip(
                    context,
                    label: '${inv.invoiceNumber} • ${inv.status}',
                    sub: 'Bal \$${inv.balanceDue.toStringAsFixed(2)}',
                    color: inv.balanceDue > 0
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                    onTap: () => context.go('/sales/invoices/${inv.id}'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniStat(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final type = context.type;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: context.radii.defaultBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: type.mono9.copyWith(color: AppPalette.outline)),
          const SizedBox(height: 2),
          Text(
            value,
            style: type.mono11Bold.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _relationGroup(
    BuildContext context, {
    required String title,
    required String viewAllRoute,
    required String emptyText,
    required List<Widget> chips,
  }) {
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: type.mono10.copyWith(
                color: AppPalette.outline,
                fontWeight: FontWeight.w700,
              ),
            ),
            TextButton(
              onPressed: () => context.go(viewAllRoute),
              child: const Text('View All →'),
            ),
          ],
        ),
        if (chips.isEmpty)
          Text(
            emptyText,
            style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chips,
          ),
      ],
    );
  }

  Widget _linkChip(
    BuildContext context, {
    required String label,
    required String sub,
    required Color color,
    required VoidCallback onTap,
  }) {
    final type = context.type;
    return InkWell(
      onTap: onTap,
      borderRadius: context.radii.defaultBorder,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppPalette.surfaceContainerLowest,
          borderRadius: context.radii.defaultBorder,
          border: Border.all(color: AppPalette.a(color, 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: type.mono10.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              sub,
              style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
