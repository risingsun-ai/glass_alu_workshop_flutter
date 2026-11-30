import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/sales_crm/cubit/sales_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:go_router/go_router.dart';

/// Screen 2.5: Sales Configuration & Pricing Rules (`/sales/settings`).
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
    final type = context.type;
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
        return Padding(
          padding: EdgeInsets.all(isPhone ? 12 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => context.go('/sales/quotes'),
                        icon: const Icon(Icons.arrow_back),
                      ),
                      const SizedBox(width: 4),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SALES GOVERNANCE / RULES & TAX',
                            style: type.mono10.copyWith(
                              color: AppPalette.primaryContainer,
                            ),
                          ),
                          Text(
                            'Sales Configuration & Pricing Rules',
                            style: type.sans18.copyWith(
                              color: AppPalette.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedControl<int>(
                        selected: _tab,
                        onChanged: (v) => setState(() => _tab = v),
                        items: const [
                          SegmentedItem(value: 0, label: 'Branch Configs'),
                          SegmentedItem(value: 1, label: 'Pricing Rules'),
                        ],
                      ),
                      NeonButton(
                        label: _tab == 0 ? 'Save Config' : 'Add Rule',
                        icon: Icons.add,
                        variant: NeonButtonVariant.primary,
                        dense: true,
                        onPressed: () => _tab == 0
                            ? _showUpsertConfigDialog(context, cubit, state)
                            : _showCreateRuleDialog(context, cubit),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading &&
                        state.configs.isEmpty &&
                        state.pricingRules.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _tab == 0
                        ? ListView.separated(
                            itemCount: state.configs.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final c = state.configs[i];
                              return GlassPanel(
                                padding: const EdgeInsets.all(14),
                                child: Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.spaceBetween,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c['branch_name']?.toString() ??
                                              c['branch_id']?.toString() ??
                                              'Branch',
                                          style: type.sans14.copyWith(
                                            color: AppPalette.onSurface,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          'Tax ${c['tax_rate_pct'] ?? 15}% • Default Markup ${c['default_markup_pct'] ?? 25}% • Min Margin ${c['min_margin_pct'] ?? 15}%',
                                          style: type.mono11.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                    StatusBadge(
                                      label: c['currency_code']?.toString() ??
                                          'ETB',
                                      tone: StatusTone.cyan,
                                    ),
                                  ],
                                ),
                              );
                            },
                          )
                        : ListView.separated(
                            itemCount: state.pricingRules.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (_, i) {
                              final r = state.pricingRules[i];
                              return GlassPanel(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r['name']?.toString() ?? 'Rule',
                                            style: type.sans14.copyWith(
                                              color: AppPalette.onSurface,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Text(
                                            'Tier: ${r['customer_tier'] ?? 'ALL'} • Discount ${r['discount_pct'] ?? 0}% • Priority ${r['priority'] ?? 1}',
                                            style: type.mono11.copyWith(
                                              color:
                                                  AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AppPalette.statusOccupied,
                                      ),
                                      onPressed: () => cubit.deletePricingRule(
                                        r['id']?.toString() ?? '',
                                      ),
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

  Future<void> _showUpsertConfigDialog(
    BuildContext context,
    SalesSettingsCubit cubit,
    SalesSettingsState state,
  ) async {
    var branchId = state.branches.isNotEmpty ? state.branches.first.id : null;
    final taxCtrl = TextEditingController(text: '15');
    final markupCtrl = TextEditingController(text: '25');
    final minMarginCtrl = TextEditingController(text: '15');

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: const Text('Upsert Branch Sales Config'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (state.branches.isNotEmpty)
                  DropdownButtonFormField<String>(
                    value: branchId,
                    decoration: const InputDecoration(labelText: 'Branch'),
                    items: state.branches
                        .map(
                          (b) => DropdownMenuItem(
                            value: b.id,
                            child: Text(b.name),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => setState(() => branchId = v),
                  ),
                const SizedBox(height: 8),
                TextField(
                  controller: taxCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tax Rate (%)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: markupCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Default Markup (%)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: minMarginCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Min Gross Margin (%)'),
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
    if (ok == true && branchId != null) {
      await cubit.upsertConfig({
        'branch_id': branchId,
        'tax_rate_pct': double.tryParse(taxCtrl.text) ?? 15,
        'default_markup_pct': double.tryParse(markupCtrl.text) ?? 25,
        'min_margin_pct': double.tryParse(minMarginCtrl.text) ?? 15,
      });
    }
  }

  Future<void> _showCreateRuleDialog(
    BuildContext context,
    SalesSettingsCubit cubit,
  ) async {
    final nameCtrl = TextEditingController();
    final discountCtrl = TextEditingController(text: '5');
    var tier = 'CONTRACTOR';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppPalette.chromePanel,
          title: const Text('New Pricing Rule'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Rule Name'),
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
                  controller: discountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Discount (%)'),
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
              child: const Text('Create Rule'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await cubit.createPricingRule({
        'name': nameCtrl.text.trim(),
        'customer_tier': tier,
        'discount_pct': double.tryParse(discountCtrl.text) ?? 0,
      });
    }
  }
}
