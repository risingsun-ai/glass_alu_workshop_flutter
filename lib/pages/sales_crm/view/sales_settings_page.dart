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
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_confirm_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_filter_bar.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_master_detail.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_modal.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';

/// Screen 2.5: Sales Branch Configuration & Dynamic Pricing Rules (`/sales/settings`).
/// Master-Detail governance cockpit for `/api/sales/config` and `/api/sales/pricing-rules`.
class SalesSettingsPage extends StatelessWidget {
  const SalesSettingsPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => SalesSettingsCubit(client)..load()),
        BlocProvider(create: (_) => SalesBranchConfigListCubit(client)..load()),
        BlocProvider(create: (_) => PricingRulesListCubit(client)..load()),
        BlocProvider(create: (_) => PriceVersionsListCubit(client)..load()),
      ],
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
  String? _selectedConfigBranchId;
  String? _selectedRuleId;
  String? _selectedPriceVersionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settingsCubit = context.read<SalesSettingsCubit>();
    final configListCubit = context.read<SalesBranchConfigListCubit>();
    final ruleListCubit = context.read<PricingRulesListCubit>();
    final pvListCubit = context.read<PriceVersionsListCubit>();

    return BlocConsumer<SalesSettingsCubit, SalesSettingsState>(
      listener: (context, settingsState) {
        if (settingsState.feedbackMessage != null) {
          AppSnack.show(
            context,
            settingsState.feedbackMessage!,
            settingsState.feedbackSeverity ?? AppSnackSeverity.info,
          );
          settingsCubit.clearFeedback();
        }
      },
      builder: (context, settingsState) {
        return BlocBuilder<SalesBranchConfigListCubit,
            PaginatedState<SalesBranchConfigDto>>(
          builder: (context, configState) {
            return BlocBuilder<PricingRulesListCubit,
                PaginatedState<PricingRuleDto>>(
              builder: (context, ruleState) {
                return BlocBuilder<PriceVersionsListCubit,
                    PaginatedState<SalesPriceVersionDto>>(
                  builder: (context, pvState) {
                final configs = configState.items;
                final rules = ruleState.items;
                final priceVersions = pvState.items;

                if (_selectedConfigBranchId == null && configs.isNotEmpty) {
                  _selectedConfigBranchId = configs.first.branchId;
                } else if (_selectedConfigBranchId != null &&
                    configs.isNotEmpty &&
                    !configs.any((c) => c.branchId == _selectedConfigBranchId)) {
                  _selectedConfigBranchId = configs.first.branchId;
                }

                if (_selectedRuleId == null && rules.isNotEmpty) {
                  _selectedRuleId = rules.first.id;
                } else if (_selectedRuleId != null &&
                    rules.isNotEmpty &&
                    !rules.any((r) => r.id == _selectedRuleId)) {
                  _selectedRuleId = rules.first.id;
                }

                if (_selectedPriceVersionId == null &&
                    priceVersions.isNotEmpty) {
                  _selectedPriceVersionId = priceVersions.first.id;
                } else if (_selectedPriceVersionId != null &&
                    priceVersions.isNotEmpty &&
                    !priceVersions
                        .any((p) => p.id == _selectedPriceVersionId)) {
                  _selectedPriceVersionId = priceVersions.first.id;
                }

                final selectedConfig = configs
                    .where((c) => c.branchId == _selectedConfigBranchId)
                    .firstOrNull;
                final selectedRule =
                    rules.where((r) => r.id == _selectedRuleId).firstOrNull;
                final selectedPv = priceVersions
                    .where((p) => p.id == _selectedPriceVersionId)
                    .firstOrNull;

                final avgMarkup = configs.isEmpty
                    ? 0.0
                    : configs.fold<double>(
                          0.0,
                          (s, c) => s + c.defaultMarkupPct,
                        ) /
                        configs.length;
                final avgMinFloor = configs.isEmpty
                    ? 0.0
                    : configs.fold<double>(
                          0.0,
                          (s, c) => s + c.minGrossMarginPct,
                        ) /
                        configs.length;
                final activeRulesCount =
                    rules.where((r) => r.isActive).length;

                return ObsidianMasterDetail(
                  hasSelection: _tab == 0
                      ? selectedConfig != null
                      : (_tab == 1
                          ? selectedRule != null
                          : selectedPv != null),
                  onBackToMaster: () => setState(() {
                    if (_tab == 0) {
                      _selectedConfigBranchId = null;
                    } else if (_tab == 1) {
                      _selectedRuleId = null;
                    } else {
                      _selectedPriceVersionId = null;
                    }
                  }),
                  masterWidth: 430,
                  header: ObsidianPageHeader(
                    breadcrumb:
                        'SALES & ESTIMATING / BRANCH CONFIG & PRICING RULES',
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
                        count: configState.meta?.total ?? configs.length,
                        icon: Icons.store_outlined,
                      ),
                      ObsidianTabItem(
                        label: l10n.salesPricingRulesTab,
                        count: ruleState.meta?.total ?? rules.length,
                        icon: Icons.tune_outlined,
                      ),
                      ObsidianTabItem(
                        label: 'Price Versions',
                        count: pvState.meta?.total ?? priceVersions.length,
                        icon: Icons.sell_outlined,
                      ),
                    ],
                    selectedTabIndex: _tab,
                    onTabChanged: (v) => setState(() => _tab = v),
                    actions: [
                      NeonButton(
                        label: l10n.salesSyncLedger,
                        icon: Icons.refresh,
                        dense: true,
                        onPressed: () {
                          settingsCubit.load();
                          configListCubit.load();
                          ruleListCubit.load();
                          pvListCubit.load();
                        },
                      ),
                      NeonButton(
                        label: _tab == 0
                            ? l10n.salesSaveBranchPolicy
                            : (_tab == 1 ? l10n.salesRules : 'New Price Version'),
                        icon: Icons.add,
                        variant: NeonButtonVariant.primary,
                        dense: true,
                        onPressed: () => _tab == 0
                            ? _showUpsertConfigModal(
                                context,
                                settingsCubit,
                                configListCubit,
                                settingsState,
                              )
                            : (_tab == 1
                                ? _showPricingRuleModal(
                                    context,
                                    settingsCubit,
                                    ruleListCubit,
                                  )
                                : _showPriceVersionModal(
                                    context,
                                    settingsCubit,
                                    pvListCubit,
                                    settingsState,
                                  )),
                      ),
                    ],
                  ),
                  kpiStrip: ObsidianKpiStrip(
                    tiles: [
                      ObsidianKpiTile(
                        eyebrow: l10n.salesBranchConfigsTab,
                        value:
                            '${configState.meta?.total ?? configs.length}/${settingsState.branches.length}',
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
                        subtitle: l10n.salesTotalRulesCount(
                          ruleState.meta?.total ?? rules.length,
                        ),
                      ),
                    ],
                  ),
                  master: _tab == 0
                      ? _buildConfigMaster(
                          context,
                          settingsState,
                          configState,
                          configListCubit,
                        )
                      : (_tab == 1
                          ? _buildRulesMaster(
                              context,
                              ruleState,
                              ruleListCubit,
                            )
                          : _buildPriceVersionsMaster(
                              context,
                              pvState,
                              pvListCubit,
                            )),
                  detail: _tab == 0
                      ? _buildConfigDetail(
                          context,
                          selectedConfig,
                          settingsState,
                          settingsCubit,
                          configListCubit,
                        )
                      : (_tab == 1
                          ? _buildRuleDetail(
                              context,
                              selectedRule,
                              settingsCubit,
                              ruleListCubit,
                            )
                          : _buildPriceVersionDetail(
                              context,
                              selectedPv,
                              settingsState,
                              settingsCubit,
                              pvListCubit,
                            )),
                );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildConfigMaster(
    BuildContext context,
    SalesSettingsState settingsState,
    PaginatedState<SalesBranchConfigDto> configState,
    SalesBranchConfigListCubit configListCubit,
  ) {
    final type = context.type;
    final items = configState.items;
    final meta = configState.meta;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: 'Search branch config...',
          onSearchChanged: configListCubit.setSearch,
          onRefresh: () => configListCubit.load(),
          filterChips: [
            _compactSortDropdown(
              context,
              value:
                  '${configState.query.sortBy ?? 'updated_at'}:${configState.query.sortOrder ?? 'desc'}',
              items: const [
                DropdownMenuItem(
                  value: 'updated_at:desc',
                  child: Text('Sort: Recently Updated'),
                ),
                DropdownMenuItem(
                  value: 'default_markup_pct:desc',
                  child: Text('Markup: High → Low'),
                ),
                DropdownMenuItem(
                  value: 'min_gross_margin_pct:desc',
                  child: Text('Min Floor: High → Low'),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                final parts = v.split(':');
                configListCubit.setSort(parts[0], parts[1]);
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: configState.isLoading && items.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.primaryContainer,
                  ),
                )
              : items.isEmpty
                  ? GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No branch sales configs match your filter.',
                          textAlign: TextAlign.center,
                          style: type.mono11.copyWith(color: AppPalette.outline),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final c = items[i];
                        final branchName = c.branchName.isNotEmpty
                            ? c.branchName
                            : settingsState.branches
                                    .where((b) => b.id == c.branchId)
                                    .firstOrNull
                                    ?.name ??
                                c.branchId;
                        final selected = _selectedConfigBranchId == c.branchId;

                        return _HoverableGovernanceCard(
                          selected: selected,
                          accentColor: AppPalette.primaryContainer,
                          onTap: () => setState(
                              () => _selectedConfigBranchId = c.branchId),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      branchName,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.sans14.copyWith(
                                        color: selected
                                            ? AppPalette.primaryContainer
                                            : AppPalette.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  StatusBadge(
                                    label: c.defaultCurrency,
                                    tone: StatusTone.cyan,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Markup ${c.defaultMarkupPct.toStringAsFixed(1)}% • Tax ${c.defaultTaxRatePct.toStringAsFixed(1)}%',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    'Floor ${c.minGrossMarginPct.toStringAsFixed(1)}%',
                                    style: type.mono10Bold.copyWith(
                                      color: AppPalette.statusWarning,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
        const SizedBox(height: 8),
        _buildPaginationFooter(
          context,
          page: meta?.page ?? configState.query.page ?? 1,
          totalPages: meta?.totalPages ?? 1,
          total: meta?.total ?? items.length,
          onPage: (p) => configListCubit.load(page: p),
        ),
      ],
    );
  }

  Widget _buildRulesMaster(
    BuildContext context,
    PaginatedState<PricingRuleDto> ruleState,
    PricingRulesListCubit ruleListCubit,
  ) {
    final type = context.type;
    final items = ruleState.items;
    final meta = ruleState.meta;
    final activeType = ruleState.filters['rule_type'] as String?;
    final activeTier = ruleState.filters['customer_tier'] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: 'Search pricing rule code or name...',
          onSearchChanged: ruleListCubit.setSearch,
          onRefresh: () => ruleListCubit.load(),
          filterChips: [
            for (final rt in const [
              null,
              'TIER_DISCOUNT',
              'CATEGORY_MARKUP',
              'EDGEWORK_SURCHARGE',
              'TEMPERING_FEE',
              'VOLUME_REBATE',
            ])
              ChipBadge(
                label: rt == null ? 'ALL TYPES' : rt.replaceAll('_', ' '),
                tone: StatusTone.cyan,
                selected: activeType == rt,
                onTap: () => ruleListCubit.setFilter('rule_type', rt),
              ),
            _compactSortDropdown(
              context,
              value: activeTier,
              hint: 'All Tiers',
              items: const [
                DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All Tiers'),
                ),
                DropdownMenuItem(value: 'RETAIL', child: Text('RETAIL')),
                DropdownMenuItem(
                    value: 'CONTRACTOR', child: Text('CONTRACTOR')),
                DropdownMenuItem(value: 'TRADE', child: Text('TRADE')),
                DropdownMenuItem(value: 'CORPORATE', child: Text('CORPORATE')),
              ],
              onChanged: (v) => ruleListCubit.setFilter('customer_tier', v),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ruleState.isLoading && items.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.primaryContainer,
                  ),
                )
              : items.isEmpty
                  ? GlassPanel(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No pricing rules match your filter.',
                          textAlign: TextAlign.center,
                          style: type.mono11.copyWith(color: AppPalette.outline),
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final r = items[i];
                        final selected = _selectedRuleId == r.id;
                        final accent = r.isActive
                            ? AppPalette.statusAvailable
                            : AppPalette.statusOccupied;
                        final adjLabel = r.adjustmentPct != 0
                            ? '${r.adjustmentPct > 0 ? '+' : ''}${r.adjustmentPct.toStringAsFixed(1)}%'
                            : '${r.flatFeePerUnit >= 0 ? '+' : ''}\$${r.flatFeePerUnit.toStringAsFixed(2)}/u';

                        return _HoverableGovernanceCard(
                          selected: selected,
                          accentColor: accent,
                          onTap: () => setState(() => _selectedRuleId = r.id),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      r.code,
                                      overflow: TextOverflow.ellipsis,
                                      style: type.mono12Bold.copyWith(
                                        color: selected
                                            ? AppPalette.primaryContainer
                                            : AppPalette.onSurface,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppPalette.a(
                                          AppPalette.secondary, 0.14),
                                      borderRadius:
                                          context.radii.defaultBorder,
                                    ),
                                    child: Text(
                                      adjLabel,
                                      style: type.mono10Bold.copyWith(
                                        color: AppPalette.secondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  StatusBadge(
                                    label: r.isActive ? 'ACTIVE' : 'PAUSED',
                                    tone: r.isActive
                                        ? StatusTone.available
                                        : StatusTone.occupied,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                r.name,
                                overflow: TextOverflow.ellipsis,
                                style: type.sans13.copyWith(
                                  color: AppPalette.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      '${r.ruleType} • ${r.customerTier ?? 'ALL TIERS'}',
                                      overflow: TextOverflow.ellipsis,
                                      style: type.mono10.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    'P${r.priority}',
                                    style: type.mono10.copyWith(
                                      color: AppPalette.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
        const SizedBox(height: 8),
        _buildPaginationFooter(
          context,
          page: meta?.page ?? ruleState.query.page ?? 1,
          totalPages: meta?.totalPages ?? 1,
          total: meta?.total ?? items.length,
          onPage: (p) => ruleListCubit.load(page: p),
        ),
      ],
    );
  }

  Widget _buildConfigDetail(
    BuildContext context,
    SalesBranchConfigDto? config,
    SalesSettingsState settingsState,
    SalesSettingsCubit settingsCubit,
    SalesBranchConfigListCubit configListCubit,
  ) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    if (config == null) {
      return GlassPanel(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Text(
            'Select a branch configuration to inspect policies & margin floors.',
            style: type.mono11.copyWith(color: AppPalette.outline),
          ),
        ),
      );
    }

    final branchName = config.branchName.isNotEmpty
        ? config.branchName
        : settingsState.branches
                .where((b) => b.id == config.branchId)
                .firstOrNull
                ?.name ??
            config.branchId;

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                          label: config.defaultCurrency,
                          tone: StatusTone.cyan,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'BRANCH POLICY NODE',
                          style: type.mono10.copyWith(
                            color: AppPalette.primaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      branchName,
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Branch ID: ${config.branchId}',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    NeonButton(
                      label: l10n.salesEditAction,
                      icon: Icons.edit_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showUpsertConfigModal(
                        context,
                        settingsCubit,
                        configListCubit,
                        settingsState,
                        existing: config.toJson(),
                      ),
                    ),
                    NeonButton(
                      label: l10n.salesDeleteAction,
                      icon: Icons.delete_outline,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: () async {
                        final ok = await ObsidianConfirmModal.show(
                          context,
                          title: l10n.salesDeleteConfigTooltip,
                          message:
                              'Remove sales configuration for $branchName?',
                          confirmLabel: l10n.salesDeleteAction,
                          isDanger: true,
                        );
                        if (ok == true) {
                          await settingsCubit.deleteConfig(config.branchId);
                          await configListCubit.load();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                MetricCard(
                  label: l10n.salesDefaultMarkupPct,
                  value: '${config.defaultMarkupPct.toStringAsFixed(2)}%',
                  tone: StatusTone.available,
                ),
                MetricCard(
                  label: l10n.salesDefaultTaxPct,
                  value: '${config.defaultTaxRatePct.toStringAsFixed(2)}%',
                  tone: StatusTone.cyan,
                ),
                MetricCard(
                  label: l10n.salesMinMarginFloorPct,
                  value: '${config.minGrossMarginPct.toStringAsFixed(2)}%',
                  tone: StatusTone.warning,
                ),
                MetricCard(
                  label: l10n.salesQuoteValidityDays,
                  value: '${config.quoteValidityDays} days',
                  tone: StatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLow,
                borderRadius: context.radii.lgBorder,
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'OPERATIONAL GUARDRAILS & AUTOMATION',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _detailKvRow(
                    type,
                    'Negative Stock Dispatch',
                    config.allowNegativeStock ? 'ALLOWED' : 'BLOCKED',
                    valueColor: config.allowNegativeStock
                        ? AppPalette.statusWarning
                        : AppPalette.statusAvailable,
                  ),
                  _detailKvRow(
                    type,
                    'Auto-Spawn 2D Cutting Jobs',
                    config.autoSpawnCuttingJobs ? 'ENABLED' : 'MANUAL',
                    valueColor: config.autoSpawnCuttingJobs
                        ? AppPalette.statusAvailable
                        : AppPalette.outline,
                  ),
                  _detailKvRow(
                    type,
                    'Last Updated',
                    config.updatedAt.isNotEmpty
                        ? config.updatedAt.split('T').first
                        : '-',
                  ),
                ],
              ),
            ),
            if (config.customPoliciesJson != null &&
                config.customPoliciesJson!.trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLow,
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CUSTOM POLICIES JSON',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      config.customPoliciesJson!,
                      style: type.mono11.copyWith(color: AppPalette.onSurface),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRuleDetail(
    BuildContext context,
    PricingRuleDto? rule,
    SalesSettingsCubit settingsCubit,
    PricingRulesListCubit ruleListCubit,
  ) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    if (rule == null) {
      return GlassPanel(
        padding: const EdgeInsets.all(28),
        child: Center(
          child: Text(
            'Select a pricing rule to inspect thresholds, scope, and priority.',
            style: type.mono11.copyWith(color: AppPalette.outline),
          ),
        ),
      );
    }

    return GlassPanel(
      padding: const EdgeInsets.all(18),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                          label: rule.isActive ? 'ACTIVE' : 'PAUSED',
                          tone: rule.isActive
                              ? StatusTone.available
                              : StatusTone.occupied,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${rule.code} • PRIORITY ${rule.priority}',
                          style: type.mono10.copyWith(
                            color: AppPalette.primaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rule.name,
                      style: type.mono16BoldTight.copyWith(
                        color: AppPalette.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${rule.ruleType} • Tier: ${rule.customerTier ?? 'ALL TIERS'}',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    NeonButton(
                      label: l10n.salesEditAction,
                      icon: Icons.edit_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: () => _showPricingRuleModal(
                        context,
                        settingsCubit,
                        ruleListCubit,
                        existing: rule.toJson(),
                      ),
                    ),
                    NeonButton(
                      label: l10n.salesDeleteAction,
                      icon: Icons.delete_outline,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: () async {
                        final ok = await ObsidianConfirmModal.show(
                          context,
                          title: l10n.salesDeleteRuleTooltip,
                          message: 'Delete pricing rule ${rule.name}?',
                          confirmLabel: l10n.salesDeleteAction,
                          isDanger: true,
                        );
                        if (ok == true) {
                          await settingsCubit.deletePricingRule(rule.id);
                          await ruleListCubit.load();
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                MetricCard(
                  label: l10n.salesAdjustmentPct,
                  value:
                      '${rule.adjustmentPct > 0 ? '+' : ''}${rule.adjustmentPct.toStringAsFixed(2)}%',
                  tone: rule.adjustmentPct < 0
                      ? StatusTone.warning
                      : StatusTone.available,
                ),
                MetricCard(
                  label: 'Flat Fee / Unit',
                  value: '\$${rule.flatFeePerUnit.toStringAsFixed(2)}',
                  tone: StatusTone.cyan,
                ),
                MetricCard(
                  label: l10n.salesCustomerTier,
                  value: rule.customerTier ?? 'ALL',
                  tone: StatusTone.neutral,
                ),
                MetricCard(
                  label: l10n.salesPriority,
                  value: '#${rule.priority}',
                  tone: StatusTone.neutral,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLow,
                borderRadius: context.radii.lgBorder,
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ELIGIBILITY & EVALUATION THRESHOLDS',
                    style: type.mono10.copyWith(
                      color: AppPalette.primaryContainer,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _detailKvRow(type, 'Rule Type', rule.ruleType),
                  _detailKvRow(
                    type,
                    'Material Category',
                    rule.materialCategory ?? 'All Material Categories',
                  ),
                  _detailKvRow(
                    type,
                    'Minimum Area',
                    rule.minAreaM2 > 0
                        ? '${rule.minAreaM2.toStringAsFixed(2)} m²'
                        : 'No minimum',
                  ),
                  _detailKvRow(
                    type,
                    'Minimum Order Total',
                    rule.minOrderAmount > 0
                        ? '\$${rule.minOrderAmount.toStringAsFixed(2)}'
                        : 'No minimum',
                  ),
                  _detailKvRow(
                    type,
                    'Created',
                    rule.createdAt.isNotEmpty
                        ? rule.createdAt.split('T').first
                        : '-',
                  ),
                ],
              ),
            ),
            if (rule.metadataJson.isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.surfaceContainerLow,
                  borderRadius: context.radii.lgBorder,
                  border: Border.all(color: AppPalette.glassStroke),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'METADATA',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rule.metadataJson.toString(),
                      style: type.mono11.copyWith(color: AppPalette.onSurface),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailKvRow(
    AppTypography type,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
          ),
          Text(
            value,
            style: type.mono11Bold.copyWith(
              color: valueColor ?? AppPalette.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactSortDropdown(
    BuildContext context, {
    required String? value,
    String? hint,
    required List<DropdownMenuItem<String?>> items,
    required ValueChanged<String?> onChanged,
  }) {
    final type = context.type;
    final hasValue = value != null && value.isNotEmpty;
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: hasValue
            ? AppPalette.a(AppPalette.primaryContainer, 0.14)
            : AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasValue ? AppPalette.primaryContainer : AppPalette.glassStroke,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: items.any((i) => i.value == value) ? value : null,
          dropdownColor: AppPalette.surfaceContainer,
          icon: const Icon(Icons.keyboard_arrow_down, size: 16),
          style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          hint: hint != null ? Text(hint, style: type.mono10) : null,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildPaginationFooter(
    BuildContext context, {
    required int page,
    required int totalPages,
    required int total,
    required ValueChanged<int> onPage,
  }) {
    final type = context.type;
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'PAGE $page OF $totalPages • $total TOTAL',
            style: type.mono10.copyWith(color: AppPalette.onSurfaceVariant),
          ),
          Row(
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: page > 1 ? () => onPage(page - 1) : null,
                icon: const Icon(Icons.chevron_left, size: 18),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: page < totalPages ? () => onPage(page + 1) : null,
                icon: const Icon(Icons.chevron_right, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _showUpsertConfigModal(
    BuildContext context,
    SalesSettingsCubit cubit,
    SalesBranchConfigListCubit configListCubit,
    SalesSettingsState state, {
    Map<String, dynamic>? existing,
  }) async {
    var branchId = existing?['branch_id']?.toString() ??
        (state.branches.isNotEmpty ? state.branches.first.id : null);
    final markupCtrl = TextEditingController(
      text: '${existing?['default_markup_pct'] ?? 35}',
    );
    final taxCtrl = TextEditingController(
      text: '${existing?['default_tax_rate_pct'] ?? 15}',
    );
    final floorCtrl = TextEditingController(
      text: '${existing?['min_gross_margin_pct'] ?? 20}',
    );
    final validCtrl = TextEditingController(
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
        builder: (ctx, setModalState) {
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
                              : (v) => setModalState(() => branchId = v),
                        ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: currencyCtrl,
                        decoration: InputDecoration(
                          labelText: modalL10n.salesDefaultCurrencyLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ObsidianModalSection(
                  number: '02',
                  title: 'Margin & Tax Guardrails',
                  tag: 'GOVERNANCE',
                  icon: Icons.gpp_good_outlined,
                  accentColor: AppPalette.statusWarning,
                  child: Column(
                    children: [
                      Row(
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
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: floorCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: modalL10n.salesMinMarginFloorPct,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: validCtrl,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: modalL10n.salesQuoteValidityDays,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        value: allowNegativeStock,
                        contentPadding: EdgeInsets.zero,
                        title: Text(modalL10n.salesAllowNegativeStock),
                        activeThumbColor: AppPalette.primaryContainer,
                        onChanged: (v) =>
                            setModalState(() => allowNegativeStock = v),
                      ),
                      SwitchListTile(
                        value: autoSpawnCuttingJobs,
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-Spawn 2D Cutting Jobs'),
                        activeThumbColor: AppPalette.primaryContainer,
                        onChanged: (v) =>
                            setModalState(() => autoSpawnCuttingJobs = v),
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
        'default_currency': currencyCtrl.text.trim(),
        'default_markup_pct': double.tryParse(markupCtrl.text) ?? 35,
        'default_tax_rate_pct': double.tryParse(taxCtrl.text) ?? 15,
        'min_gross_margin_pct': double.tryParse(floorCtrl.text) ?? 20,
        'quote_validity_days': int.tryParse(validCtrl.text) ?? 30,
        'allow_negative_stock': allowNegativeStock,
        'auto_spawn_cutting_jobs': autoSpawnCuttingJobs,
      });
      await configListCubit.load();
    }
  }

  Future<void> _showPricingRuleModal(
    BuildContext context,
    SalesSettingsCubit cubit,
    PricingRulesListCubit ruleListCubit, {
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
    const baseRuleTypes = [
      'TIER_DISCOUNT',
      'CATEGORY_MARKUP',
      'EDGEWORK_SURCHARGE',
      'TEMPERING_FEE',
      'VOLUME_REBATE',
    ];
    final ruleTypeOptions = [
      ...baseRuleTypes,
      if (!baseRuleTypes.contains(ruleType)) ruleType,
    ];
    const baseTiers = [
      'RETAIL',
      'CONTRACTOR',
      'TRADE',
      'CORPORATE',
    ];
    final tierOptions = [
      ...baseTiers,
      if (!baseTiers.contains(tier)) tier,
    ];
    var isActive = existing?['is_active'] != false;

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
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
            primaryLabel: existing == null
                ? modalL10n.salesRules
                : modalL10n.salesSaveBranchPolicy,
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
                              decoration: InputDecoration(
                                labelText: modalL10n.salesRuleCode,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: nameCtrl,
                              decoration: InputDecoration(
                                labelText: modalL10n.salesRuleName,
                              ),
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
                              items: ruleTypeOptions
                                  .map(
                                    (rt) => DropdownMenuItem(
                                      value: rt,
                                      child: Text(rt),
                                    ),
                                  )
                                  .toList(),
                              onChanged: existing != null
                                  ? null
                                  : (v) => setModalState(
                                        () => ruleType = v ?? ruleType,
                                      ),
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
                              items: tierOptions
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(t),
                                    ),
                                  )
                                  .toList(),
                              onChanged: existing != null
                                  ? null
                                  : (v) => setModalState(() => tier = v ?? tier),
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
                              decoration: const InputDecoration(
                                labelText: 'Flat Fee / Unit',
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
                          onChanged: (v) => setModalState(() => isActive = v),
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
      await ruleListCubit.load();
    }
  }

  Widget _buildPriceVersionsMaster(
    BuildContext context,
    PaginatedState<SalesPriceVersionDto> pvState,
    PriceVersionsListCubit pvListCubit,
  ) {
    final type = context.type;
    final items = pvState.items;
    final activeStatus = pvState.filters['status'] as String?;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ObsidianFilterBar(
          searchHint: 'Filter by SKU or material...',
          onSearchChanged: pvListCubit.setSearch,
          onRefresh: () => pvListCubit.load(),
          filterChips: [
            for (final st in const [null, 'ACTIVE', 'TESTING', 'DRAFT', 'ARCHIVED'])
              ChipBadge(
                label: st ?? 'ALL',
                tone: st == 'ACTIVE'
                    ? StatusTone.available
                    : (st == 'TESTING'
                        ? StatusTone.warning
                        : StatusTone.cyan),
                selected: activeStatus == st,
                onTap: () => pvListCubit.setFilter('status', st),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: pvState.isLoading && items.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Text(
                        'No price versions match the active filter.',
                        style: type.sans13.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, idx) {
                        final pv = items[idx];
                        final selected = _selectedPriceVersionId == pv.id;
                        final accent = pv.status == 'ACTIVE'
                            ? AppPalette.statusAvailable
                            : (pv.status == 'TESTING'
                                ? AppPalette.statusWarning
                                : AppPalette.primaryContainer);
                        return _HoverableGovernanceCard(
                          selected: selected,
                          accentColor: accent,
                          onTap: () =>
                              setState(() => _selectedPriceVersionId = pv.id),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'v${pv.versionNumber} • ${pv.catalogSku ?? pv.materialCode ?? 'GLOBAL'}',
                                    style: type.mono12Bold.copyWith(
                                      color: AppPalette.primary,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: pv.status,
                                    tone: pv.status == 'ACTIVE'
                                        ? StatusTone.available
                                        : (pv.status == 'TESTING'
                                            ? StatusTone.warning
                                            : StatusTone.cyan),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    pv.branchName ?? 'All Branches',
                                    style: type.sans12.copyWith(
                                      color: AppPalette.onSurfaceVariant,
                                    ),
                                  ),
                                  Text(
                                    '\$${pv.unitSellPrice.toStringAsFixed(2)}',
                                    style: type.mono12Bold.copyWith(
                                      color: AppPalette.statusAvailable,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildPriceVersionDetail(
    BuildContext context,
    SalesPriceVersionDto? pv,
    SalesSettingsState settingsState,
    SalesSettingsCubit settingsCubit,
    PriceVersionsListCubit pvListCubit,
  ) {
    final type = context.type;
    if (pv == null) {
      return const GlassPanel(
        padding: EdgeInsets.all(24),
        child: Center(child: Text('Select a price version to inspect.')),
      );
    }
    return GlassPanel(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Price Version v${pv.versionNumber}',
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${pv.catalogSku ?? pv.materialCode ?? 'All SKUs'} • ${pv.branchName ?? 'All Branches'}',
                        style: type.mono11.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(
                  label: pv.status,
                  tone: pv.status == 'ACTIVE'
                      ? StatusTone.available
                      : (pv.status == 'TESTING'
                          ? StatusTone.warning
                          : StatusTone.cyan),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ObsidianKpiTile(
                  eyebrow: 'UNIT SELL PRICE',
                  value: '\$${pv.unitSellPrice.toStringAsFixed(2)}',
                  accentColor: AppPalette.statusAvailable,
                ),
                ObsidianKpiTile(
                  eyebrow: 'MIN MARGIN %',
                  value: pv.minMarginPct != null
                      ? '${pv.minMarginPct!.toStringAsFixed(1)}%'
                      : 'Branch Default',
                  accentColor: AppPalette.statusWarning,
                ),
                ObsidianKpiTile(
                  eyebrow: 'COST BASIS SNAPSHOT',
                  value: '\$${pv.costBasisSnapshot.toStringAsFixed(2)}',
                  accentColor: AppPalette.primaryContainer,
                ),
              ],
            ),
            if (pv.changeReason != null && pv.changeReason!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Change Reason: ${pv.changeReason}',
                style: type.sans12.copyWith(color: AppPalette.onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (pv.status == 'DRAFT')
                  NeonButton(
                    label: 'Edit Draft',
                    icon: Icons.edit_outlined,
                    dense: true,
                    onPressed: () => _showPriceVersionModal(
                      context,
                      settingsCubit,
                      pvListCubit,
                      settingsState,
                      existing: pv,
                    ),
                  ),
                if (pv.status == 'DRAFT')
                  NeonButton(
                    label: 'Move to Testing',
                    icon: Icons.science_outlined,
                    dense: true,
                    onPressed: () async {
                      await settingsCubit.transitionPriceVersion(
                        pv.id,
                        const TransitionPriceVersionReq(targetStatus: 'TESTING'),
                      );
                      await pvListCubit.load();
                    },
                  ),
                if (pv.status == 'DRAFT' || pv.status == 'TESTING')
                  NeonButton(
                    label: 'Activate',
                    icon: Icons.check_circle_outline,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () async {
                      await settingsCubit.transitionPriceVersion(
                        pv.id,
                        const TransitionPriceVersionReq(targetStatus: 'ACTIVE'),
                      );
                      await pvListCubit.load();
                    },
                  ),
                if (pv.status == 'ACTIVE' || pv.status == 'TESTING')
                  NeonButton(
                    label: 'Archive',
                    icon: Icons.archive_outlined,
                    variant: NeonButtonVariant.ghost,
                    dense: true,
                    onPressed: () async {
                      await settingsCubit.transitionPriceVersion(
                        pv.id,
                        const TransitionPriceVersionReq(targetStatus: 'ARCHIVED'),
                      );
                      await pvListCubit.load();
                    },
                  ),
                if (pv.status == 'DRAFT')
                  NeonButton(
                    label: 'Delete Draft',
                    icon: Icons.delete_outline,
                    variant: NeonButtonVariant.danger,
                    dense: true,
                    onPressed: () async {
                      await settingsCubit.deletePriceVersion(pv.id);
                      await pvListCubit.load();
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPriceVersionModal(
    BuildContext context,
    SalesSettingsCubit settingsCubit,
    PriceVersionsListCubit pvListCubit,
    SalesSettingsState settingsState, {
    SalesPriceVersionDto? existing,
  }) async {
    String? branchId = existing?.branchId;
    String? materialId = existing?.materialId;
    String? catalogItemId = existing?.catalogItemId;
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.unitSellPrice.toStringAsFixed(2) : '',
    );
    final marginCtrl = TextEditingController(
      text: existing?.minMarginPct?.toStringAsFixed(1) ?? '',
    );
    final reasonCtrl = TextEditingController(text: existing?.changeReason ?? '');

    final ok = await showObsidianModal<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => ObsidianModal(
          title: existing == null
              ? 'Create Draft Price Version'
              : 'Edit Price Version v${existing.versionNumber}',
          subtitle: 'GOVERNED SALES PRICE SCHEDULE',
          icon: Icons.sell_outlined,
          endpointTag: existing == null
              ? 'POST /api/sales/price-versions'
              : 'PUT /api/sales/price-versions/${existing.id}',
          roleTag: 'SUPERVISOR+',
          primaryLabel: existing == null ? 'Create Draft' : 'Save Changes',
          onPrimary: () => Navigator.pop(ctx, true),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (existing == null) ...[
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: branchId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration:
                      const InputDecoration(labelText: 'Branch (Optional)'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('All Branches'),
                    ),
                    ...settingsState.branches.map(
                      (b) => DropdownMenuItem<String?>(
                        value: b.id,
                        child: Text('${b.code} — ${b.name}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => branchId = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: materialId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration:
                      const InputDecoration(labelText: 'Material (Optional)'),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None / Catalog SKU only'),
                    ),
                    ...settingsState.materials.map(
                      (m) => DropdownMenuItem<String?>(
                        value: m.id,
                        child: Text('${m.code} — ${m.name}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => materialId = v),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String?>(
                  isExpanded: true,
                  initialValue: catalogItemId,
                  dropdownColor: AppPalette.surfaceContainer,
                  decoration: const InputDecoration(
                    labelText: 'Catalog Item (Optional)',
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('None'),
                    ),
                    ...settingsState.catalogItems.map(
                      (c) => DropdownMenuItem<String?>(
                        value: c.id,
                        child: Text('${c.sku} — ${c.name}'),
                      ),
                    ),
                  ],
                  onChanged: (v) => setModalState(() => catalogItemId = v),
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Unit Sell Price *',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: marginCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Min Margin % (Optional)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: reasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'Change Reason (Optional)',
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
      if (price <= 0) return;
      final margin = double.tryParse(marginCtrl.text.trim());
      final reason = reasonCtrl.text.trim().isEmpty
          ? null
          : reasonCtrl.text.trim();
      if (existing == null) {
        await settingsCubit.createPriceVersion(
          CreatePriceVersionReq(
            branchId: branchId,
            materialId: materialId,
            catalogItemId: catalogItemId,
            unitSellPrice: price,
            minMarginPct: margin,
            changeReason: reason,
          ),
        );
      } else {
        await settingsCubit.updatePriceVersion(
          existing.id,
          UpdatePriceVersionReq(
            unitSellPrice: price,
            minMarginPct: margin,
            changeReason: reason,
          ),
        );
      }
      await pvListCubit.load();
    }
  }
}

class _HoverableGovernanceCard extends StatefulWidget {
  const _HoverableGovernanceCard({
    required this.selected,
    required this.accentColor,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;
  final Widget child;

  @override
  State<_HoverableGovernanceCard> createState() =>
      _HoverableGovernanceCardState();
}

class _HoverableGovernanceCardState extends State<_HoverableGovernanceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.selected || _hovered;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: widget.selected
                ? AppPalette.surfaceContainerHigh
                : (_hovered
                    ? AppPalette.surfaceContainerLow
                    : AppPalette.surfaceContainer),
            borderRadius: context.radii.lgBorder,
            border: Border.all(
              color: widget.selected
                  ? AppPalette.a(widget.accentColor, 0.75)
                  : (_hovered
                      ? AppPalette.a(widget.accentColor, 0.4)
                      : AppPalette.glassStroke),
              width: widget.selected ? 1.4 : 1.0,
            ),
            boxShadow: active
                ? AppShadows.glow(
                    widget.accentColor,
                    widget.selected ? 14 : 8,
                    opacity: widget.selected ? 0.18 : 0.08,
                  )
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
