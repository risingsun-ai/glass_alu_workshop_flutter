import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 2.5: Sales Branch Configuration & Dynamic Pricing Rules (`/sales/settings`).
/// Supports full CRUD for `/api/sales/config` and `/api/sales/pricing-rules`.
class SalesSettingsPage extends StatelessWidget {
  const SalesSettingsPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SalesSettingsCubit(client)..load(),
      child: const _SalesSettingsView(),
    );
  }
}

class _SalesSettingsView extends StatefulWidget {
  const _SalesSettingsView();

  @override
  State<_SalesSettingsView> createState() => _SalesSettingsViewState();
}

class _SalesSettingsViewState extends State<_SalesSettingsView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;
    final cubit = context.read<SalesSettingsCubit>();
    final isPhone = context.isPhone;

    return BlocConsumer<SalesSettingsCubit, SalesSettingsState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
          cubit.clearFeedback();
        }
      },
      builder: (context, state) {
        final avgMarkup = state.configs.isEmpty
            ? 0.0
            : state.configs.fold<double>(
                  0.0,
                  (s, c) =>
                      s + ((c['default_markup_pct'] as num?)?.toDouble() ?? 0),
                ) /
                state.configs.length;
        final avgMinFloor = state.configs.isEmpty
            ? 0.0
            : state.configs.fold<double>(
                  0.0,
                  (s, c) =>
                      s +
                      ((c['min_gross_margin_pct'] as num?)?.toDouble() ?? 0),
                ) /
                state.configs.length;
        final activeRulesCount =
            state.pricingRules.where((r) => r['is_active'] != false).length;

        return Padding(
          padding: EdgeInsets.all(isPhone ? 12 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb: 'SALES & ESTIMATING / BRANCH CONFIG & PRICING RULES',
                title: l10n.salesGovernanceTitle,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'ROLE::SUPERVISOR+',
                    color: AppPalette.secondary,
                  ),
                  ObsidianRbacPill(
                    label: '/api/sales/config & /pricing-rules',
                    color: AppPalette.primaryContainer,
                  ),
                ],
                tabs: [
                  ObsidianTabItem(
                    label: l10n.salesBranchConfigsTab,
                    count: state.configs.length,
                    icon: Icons.store_outlined,
                  ),
                  ObsidianTabItem(
                    label: l10n.salesPricingRulesTab,
                    count: state.pricingRules.length,
                    icon: Icons.tune_outlined,
                  ),
                ],
                selectedTabIndex: _tab,
                onTabChanged: (v) => setState(() => _tab = v),
                actions: [
                  NeonButton(
                    label: l10n.salesSyncLedger,
                    icon: Icons.refresh,
                    dense: true,
                    onPressed: () => cubit.load(),
                  ),
                  NeonButton(
                    label: _tab == 0 ? l10n.salesSaveBranchPolicy : l10n.salesRules,
                    icon: Icons.add,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _tab == 0
                        ? _showUpsertConfigModal(context, cubit, state)
                        : _showPricingRuleModal(context, cubit),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ObsidianKpiStrip(
                tiles: [
                  ObsidianKpiTile(
                    eyebrow: l10n.salesBranchConfigsTab,
                    value: '${state.configs.length}/${state.branches.length}',
                    badge: 'ONLINE',
                    accentColor: AppPalette.primaryContainer,
                    subtitle: l10n.salesRegionalPolicyNodes,
                  ),
                  ObsidianKpiTile(
                    eyebrow: l10n.salesDefaultMarkupPct,
                    value: '${avgMarkup.toStringAsFixed(1)}%',
                    badge: 'BASELINE',
                    accentColor: AppPalette.statusAvailable,
                    subtitle: l10n.salesAcrossConfiguredHubs,
                  ),
                  ObsidianKpiTile(
                    eyebrow: l10n.salesMinMarginFloorPct,
                    value: '${avgMinFloor.toStringAsFixed(1)}%',
                    badge: 'ENFORCED',
                    accentColor: AppPalette.statusWarning,
                    valueColor: AppPalette.statusWarning,
                    subtitle: l10n.salesApprovalLockoutThreshold,
                  ),
                  ObsidianKpiTile(
                    eyebrow: l10n.salesPricingRulesTab,
                    value: '$activeRulesCount',
                    badge: 'ENGINE',
                    accentColor: AppPalette.secondary,
                    subtitle: l10n.salesTotalRulesCount(state.pricingRules.length),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: state.isLoading &&
                        state.configs.isEmpty &&
                        state.pricingRules.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppPalette.primaryContainer,
                        ),
                      )
                    : _tab == 0
                        ? state.configs.isEmpty
                            ? ObsidianSectionCard(
                                child: Center(
                                  child: Text(
                                    'No branch sales configs yet. Click "Add / Upsert Config".',
                                    style: type.mono11.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: state.configs.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (_, i) {
                                  final c = state.configs[i];
                                  final branchId =
                                      c['branch_id']?.toString() ?? '';
                                  final cfgBranchName =
                                      c['branch_name']?.toString() ?? '';
                                  final branchName = cfgBranchName.isNotEmpty
                                      ? cfgBranchName
                                      : state.branches
                                              .where((b) => b.id == branchId)
                                              .firstOrNull
                                              ?.name ??
                                          branchId;
                                  return ObsidianSectionCard(
                                    padding: const EdgeInsets.all(16),
                                    child: Wrap(
                                      spacing: 16,
                                      runSpacing: 12,
                                      alignment: WrapAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  branchName,
                                                  style: type.sans15.copyWith(
                                                    color: AppPalette.onSurface,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                StatusBadge(
                                                  label: c['default_currency']
                                                          ?.toString() ??
                                                      'USD',
                                                  tone: StatusTone.cyan,
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Markup: ${c['default_markup_pct'] ?? 0}% • Tax: ${c['default_tax_rate_pct'] ?? 0}% • Min Floor: ${c['min_gross_margin_pct'] ?? 0}% • TTL: ${c['quote_validity_days'] ?? 30}d',
                                              style: type.mono11.copyWith(
                                                color:
                                                    AppPalette.onSurfaceVariant,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Negative Stock: ${c['allow_negative_stock'] == true ? 'ALLOWED' : 'BLOCKED'} • Auto-Spawn Cutting Jobs: ${c['auto_spawn_cutting_jobs'] != false ? 'ON' : 'OFF'}',
                                              style: type.mono9.copyWith(
                                                color: AppPalette.outline,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            NeonButton(
                                              label: l10n.salesEditAction,
                                              icon: Icons.edit_outlined,
                                              dense: true,
                                              onPressed: () =>
                                                  _showUpsertConfigModal(
                                                context,
                                                cubit,
                                                state,
                                                existing: c,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            IconButton(
                                              tooltip: l10n.salesDeleteConfigTooltip,
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: AppPalette.statusOccupied,
                                              ),
                                              onPressed: () async {
                                                final ok =
                                                    await ObsidianConfirmModal.show(
                                                  context,
                                                  title: l10n.salesDeleteConfigTooltip,
                                                  message:
                                                      'Remove sales configuration for $branchName?',
                                                  confirmLabel: l10n.salesDeleteAction,
                                                  isDanger: true,
                                                );
                                                if (ok == true) {
                                                  await cubit
                                                      .deleteConfig(branchId);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                        : state.pricingRules.isEmpty
                            ? ObsidianSectionCard(
                                child: Center(
                                  child: Text(
                                    'No pricing rules configured.',
                                    style: type.mono11.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                itemCount: state.pricingRules.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (_, i) {
                                  final r = state.pricingRules[i];
                                  final active = r['is_active'] != false;
                                  return Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: AppPalette.glassFill,
                                      borderRadius: radii.defaultBorder,
                                      border: Border.all(
                                        color: AppPalette.glassStroke,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Wrap(
                                                spacing: 8,
                                                crossAxisAlignment:
                                                    WrapCrossAlignment.center,
                                                children: [
                                                  Text(
                                                    r['code']?.toString() ?? '',
                                                    style: type.mono11Bold
                                                        .copyWith(
                                                      color: AppPalette
                                                          .primaryContainer,
                                                    ),
                                                  ),
                                                  Text(
                                                    r['name']?.toString() ??
                                                        'Rule',
                                                    style: type.sans14.copyWith(
                                                      color:
                                                          AppPalette.onSurface,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                  StatusBadge(
                                                    label: active
                                                        ? 'ACTIVE'
                                                        : 'INACTIVE',
                                                    tone: active
                                                        ? StatusTone.available
                                                        : StatusTone.occupied,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Type: ${r['rule_type'] ?? ''} • Tier: ${r['customer_tier'] ?? 'ALL'} • Adj: ${r['adjustment_pct'] ?? 0}% • Flat Fee: \$${r['flat_fee_per_unit'] ?? 0} • Priority: ${r['priority'] ?? 0}',
                                                style: type.mono10.copyWith(
                                                  color: AppPalette
                                                      .onSurfaceVariant,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: l10n.salesEditRuleTooltip,
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            color: AppPalette.primaryContainer,
                                          ),
                                          onPressed: () =>
                                              _showPricingRuleModal(
                                            context,
                                            cubit,
                                            existing: r,
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: l10n.salesDeleteRuleTooltip,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            color: AppPalette.statusOccupied,
                                          ),
                                          onPressed: () async {
                                            final ok =
                                                await ObsidianConfirmModal.show(
                                              context,
                                              title: l10n.salesDeactivateRuleTitle,
                                              message:
                                                  'Deactivate ${r['name']} (${r['code']})?',
                                              confirmLabel: l10n.salesDeactivate,
                                              isDanger: true,
                                            );
                                            if (ok == true) {
                                              await cubit.deletePricingRule(
                                                r['id']?.toString() ?? '',
                                              );
                                            }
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

  Future<void> _showUpsertConfigModal(
    BuildContext context,
    SalesSettingsCubit cubit,
    SalesSettingsState state, {
    Map<String, dynamic>? existing,
  }) async {
    var branchId = existing?['branch_id']?.toString() ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    final taxCtrl = TextEditingController(
      text: '${existing?['default_tax_rate_pct'] ?? 15}',
    );
    final markupCtrl = TextEditingController(
      text: '${existing?['default_markup_pct'] ?? 25}',
    );
    final minMarginCtrl = TextEditingController(
      text: '${existing?['min_gross_margin_pct'] ?? 20}',
    );
    final validityCtrl = TextEditingController(
      text: '${existing?['quote_validity_days'] ?? 30}',
    );
    final currencyCtrl = TextEditingController(
      text: existing?['default_currency']?.toString() ?? 'USD',
    );
    var allowNegativeStock = existing?['allow_negative_stock'] == true;
    var autoSpawnCuttingJobs = existing?['auto_spawn_cutting_jobs'] != false;

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final modalL10n = AppLocalizations.of(ctx);
          return ObsidianModal(
            title: existing == null
                ? modalL10n.salesSaveBranchPolicy
                : '${modalL10n.salesEditAction} — ${modalL10n.salesBranchConfigsTab}',
            subtitle: modalL10n.salesBranchPolicySubtitle,
            endpointTag: 'POST /api/sales/config',
            roleTag: 'ROLE::SUPERVISOR+',
            icon: Icons.store_outlined,
            primaryLabel: modalL10n.salesSaveBranchPolicy,
            onPrimary: () => Navigator.pop(ctx, true),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ObsidianModalSection(
                  number: '01',
                  title: modalL10n.salesBranchCurrencyScope,
                  tag: 'FACILITY NODE',
                  icon: Icons.location_city_outlined,
                  child: Column(
                    children: [
                    if (state.branches.isNotEmpty)
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: branchId,
                        dropdownColor: AppPalette.surfaceContainerLow,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesBranchFieldLabel,
                        ),
                        items: state.branches
                            .map(
                              (b) => DropdownMenuItem(
                                value: b.id,
                                child: Text(b.name),
                              ),
                            )
                            .toList(),
                        onChanged: existing != null
                            ? null
                            : (v) => setState(() => branchId = v),
                      ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: currencyCtrl,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesDefaultCurrencyLabel,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: validityCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesQuoteValidityDays,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '02',
                title: modalL10n.salesMarkupTaxFloorSection,
                tag: 'PRICING ENGINE',
                icon: Icons.percent,
                accentColor: AppPalette.secondary,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: markupCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesDefaultMarkupPct,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: taxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesDefaultTaxPct,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: minMarginCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesMinMarginFloorPct,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '03',
                title: modalL10n.salesAutomationGuardrailsSection,
                tag: 'EXECUTION FLAGS',
                icon: Icons.settings_suggest_outlined,
                child: Column(
                  children: [
                    SwitchListTile(
                      value: allowNegativeStock,
                      contentPadding: EdgeInsets.zero,
                      title: Text(modalL10n.salesAllowNegativeStock),
                      activeThumbColor: AppPalette.primaryContainer,
                      onChanged: (v) =>
                          setState(() => allowNegativeStock = v),
                    ),
                    SwitchListTile(
                      value: autoSpawnCuttingJobs,
                      contentPadding: EdgeInsets.zero,
                      title: Text(modalL10n.salesAutoSpawnCnc),
                      activeThumbColor: AppPalette.primaryContainer,
                      onChanged: (v) =>
                          setState(() => autoSpawnCuttingJobs = v),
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

    if (ok == true && branchId != null) {
      await cubit.upsertConfig({
        'branch_id': branchId,
        'default_tax_rate_pct': double.tryParse(taxCtrl.text) ?? 15,
        'default_markup_pct': double.tryParse(markupCtrl.text) ?? 25,
        'min_gross_margin_pct': double.tryParse(minMarginCtrl.text) ?? 20,
        'quote_validity_days': int.tryParse(validityCtrl.text) ?? 30,
        'default_currency': currencyCtrl.text.trim().isEmpty
            ? 'USD'
            : currencyCtrl.text.trim(),
        'allow_negative_stock': allowNegativeStock,
        'auto_spawn_cutting_jobs': autoSpawnCuttingJobs,
      });
    }
  }

  Future<void> _showPricingRuleModal(
    BuildContext context,
    SalesSettingsCubit cubit, {
    Map<String, dynamic>? existing,
  }) async {
    final codeCtrl = TextEditingController(
      text: existing?['code']?.toString() ??
          'PR-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
    );
    final nameCtrl = TextEditingController(
      text: existing?['name']?.toString() ?? '',
    );
    final adjCtrl = TextEditingController(
      text: '${existing?['adjustment_pct'] ?? -5}',
    );
    final flatCtrl = TextEditingController(
      text: '${existing?['flat_fee_per_unit'] ?? 0}',
    );
    final priorityCtrl = TextEditingController(
      text: '${existing?['priority'] ?? 10}',
    );
    var ruleType = existing?['rule_type']?.toString() ?? 'TIER_DISCOUNT';
    var tier = existing?['customer_tier']?.toString() ?? 'CONTRACTOR';
    var isActive = existing?['is_active'] != false;

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final modalL10n = AppLocalizations.of(ctx);
          return ObsidianModal(
          title: existing == null
              ? modalL10n.salesPricingRulesTab
              : '${modalL10n.salesEditAction} — ${modalL10n.salesPricingRulesTab}',
          subtitle: modalL10n.salesPricingHeuristicsSubtitle,
          endpointTag: existing == null
              ? 'POST /api/sales/pricing-rules'
              : 'PUT /api/sales/pricing-rules/${existing['id']}',
          roleTag: 'ROLE::SUPERVISOR+',
          icon: Icons.tune_outlined,
          primaryLabel:
              existing == null ? modalL10n.salesRules : modalL10n.salesSaveBranchPolicy,
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianModalSection(
                number: '01',
                title: modalL10n.salesRuleIdentityScope,
                tag: 'RULE METADATA',
                icon: Icons.label_outline,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: codeCtrl,
                            enabled: existing == null,
                            decoration:
                                InputDecoration(labelText: modalL10n.salesRuleCode),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: nameCtrl,
                            decoration:
                                InputDecoration(labelText: modalL10n.salesRuleName),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: ruleType,
                            dropdownColor: AppPalette.surfaceContainerLow,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesRuleType,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'TIER_DISCOUNT',
                                child: Text('TIER_DISCOUNT'),
                              ),
                              DropdownMenuItem(
                                value: 'VOLUME_BREAK',
                                child: Text('VOLUME_BREAK'),
                              ),
                              DropdownMenuItem(
                                value: 'MATERIAL_SURCHARGE',
                                child: Text('MATERIAL_SURCHARGE'),
                              ),
                            ],
                            onChanged: existing != null
                                ? null
                                : (v) =>
                                    setState(() => ruleType = v ?? ruleType),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            isExpanded: true,
                            initialValue: tier,
                            dropdownColor: AppPalette.surfaceContainerLow,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesCustomerTier,
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'RETAIL', child: Text('RETAIL')),
                              DropdownMenuItem(
                                  value: 'CONTRACTOR',
                                  child: Text('CONTRACTOR')),
                              DropdownMenuItem(
                                  value: 'WHOLESALE', child: Text('WHOLESALE')),
                              DropdownMenuItem(
                                  value: 'VIP', child: Text('VIP')),
                            ],
                            onChanged: existing != null
                                ? null
                                : (v) => setState(() => tier = v ?? tier),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              ObsidianModalSection(
                number: '02',
                title: modalL10n.salesAdjustmentPrioritySection,
                tag: 'EVALUATION WEIGHT',
                icon: Icons.calculate_outlined,
                accentColor: AppPalette.secondary,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: adjCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesAdjustmentPct,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: flatCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesFlatFeeUnit,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: priorityCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: modalL10n.salesPriority,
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
                        title: Text(modalL10n.salesRuleActive),
                        activeThumbColor: AppPalette.primaryContainer,
                        onChanged: (v) => setState(() => isActive = v),
                      ),
                    ],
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
      if (existing == null) {
        await cubit.createPricingRule({
          'code': codeCtrl.text.trim(),
          'name': nameCtrl.text.trim(),
          'rule_type': ruleType,
          'customer_tier': tier,
          'adjustment_pct': double.tryParse(adjCtrl.text) ?? 0,
          'flat_fee_per_unit': double.tryParse(flatCtrl.text) ?? 0,
          'priority': int.tryParse(priorityCtrl.text) ?? 10,
        });
      } else {
        await cubit.updatePricingRule(existing['id']?.toString() ?? '', {
          'name': nameCtrl.text.trim(),
          'adjustment_pct': double.tryParse(adjCtrl.text) ?? 0,
          'flat_fee_per_unit': double.tryParse(flatCtrl.text) ?? 0,
          'priority': int.tryParse(priorityCtrl.text) ?? 10,
          'is_active': isActive,
        });
      }
    }
  }
}
