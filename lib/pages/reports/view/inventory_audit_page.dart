import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_page_header.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Screen 7.2: Stock Valuation & Movement Audit (`/reports/inventory`).
class InventoryAuditPage extends StatelessWidget {
  const InventoryAuditPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InventoryAuditCubit(client)..load(),
      child: const _InventoryAuditView(),
    );
  }
}

class _InventoryAuditView extends StatefulWidget {
  const _InventoryAuditView();

  @override
  State<_InventoryAuditView> createState() => _InventoryAuditViewState();
}

class _InventoryAuditViewState extends State<_InventoryAuditView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<InventoryAuditCubit>();

    return BlocConsumer<InventoryAuditCubit, InventoryAuditState>(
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
        final val = state.valuation;
        final breakdown =
            (val['breakdown'] as List?)?.whereType<Map<String, dynamic>>().toList() ??
                const <Map<String, dynamic>>[];
        final movs = (state.movements['movements'] as List?)
                ?.whereType<Map<String, dynamic>>()
                .toList() ??
            const <Map<String, dynamic>>[];

        final totalVal =
            ((val['total_inventory_value'] ?? 0) as num).toDouble();
        final virginVal = ((val['total_virgin_value'] ?? 0) as num).toDouble();
        final remVal = ((val['total_remnant_value'] ?? 0) as num).toDouble();

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ObsidianPageHeader(
                breadcrumb: 'REPORTS & ANALYTICS / WAC VALUATION & LEDGER',
                title: l10n.navReportsInventory,
                rbacPills: const [
                  ObsidianRbacPill(
                    label: 'ROLE::SUPERVISOR+',
                    color: AppPalette.secondary,
                  ),
                  ObsidianRbacPill(
                    label: 'inventory:audit [GRANTED]',
                    color: AppPalette.statusAvailable,
                  ),
                ],
                tabs: [
                  ObsidianTabItem(
                    label: l10n.repWacValuationTab,
                    count: breakdown.length,
                    icon: Icons.account_balance_outlined,
                  ),
                  ObsidianTabItem(
                    label: l10n.repMovementAuditTab,
                    count: movs.length,
                    icon: Icons.swap_vert,
                  ),
                ],
                selectedTabIndex: _tab,
                onTabChanged: (v) => setState(() => _tab = v),
                actions: [
                  NeonButton(
                    label: l10n.salesRefresh,
                    icon: Icons.refresh,
                    dense: true,
                    onPressed: () => cubit.load(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ObsidianKpiStrip(
                tiles: [
                  ObsidianKpiTile(
                    eyebrow: 'Total Inventory Value',
                    value: '\$${totalVal.toStringAsFixed(0)}',
                    badge: 'WAC',
                    accentColor: AppPalette.primaryContainer,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'Virgin Sheets / Bars',
                    value: '\$${virginVal.toStringAsFixed(0)}',
                    badge: 'FULL STOCK',
                    accentColor: AppPalette.statusAvailable,
                    progress: totalVal > 0 ? virginVal / totalVal : 0,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'QR Remnants Salvage',
                    value: '\$${remVal.toStringAsFixed(0)}',
                    badge: 'OFFCUTS',
                    accentColor: AppPalette.statusWarning,
                    progress: totalVal > 0 ? remVal / totalVal : 0,
                  ),
                  ObsidianKpiTile(
                    eyebrow: 'Ledger Movements',
                    value: '${movs.length}',
                    badge: '${state.movements['period'] ?? 'MONTHLY'}',
                    accentColor: AppPalette.secondary,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: state.isLoading && val.isEmpty && state.movements.isEmpty
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppPalette.primaryContainer,
                        ),
                      )
                    : ObsidianSectionCard(
                        title: _tab == 0
                            ? 'Material Valuation Breakdown'
                            : 'Inventory Movement & Salvage Ledger',
                        child: Expanded(
                          child: _tab == 0
                              ? breakdown.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No per-material valuation breakdown available.',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.outline,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      itemCount: breakdown.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(
                                        height: 1,
                                        color: AppPalette.glassStroke,
                                      ),
                                      itemBuilder: (_, i) {
                                        final m = breakdown[i];
                                        final avgCost =
                                            ((m['weighted_avg_unit_cost'] ?? 0)
                                                    as num)
                                                .toDouble();
                                        final totVal =
                                            ((m['total_valuation_value'] ?? 0)
                                                    as num)
                                                .toDouble();
                                        return ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          leading: StatusBadge(
                                            label:
                                                '${m['branch_code'] ?? 'BR'}',
                                            tone: StatusTone.cyan,
                                          ),
                                          title: Text(
                                            '${m['material_name'] ?? m['material_code'] ?? 'Material'}',
                                            style: type.sans13.copyWith(
                                              color: AppPalette.onSurface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Virgin: ${m['virgin_qty'] ?? 0} • Remnant: ${m['remnant_qty'] ?? 0} • Avail: ${m['available_qty'] ?? 0} • WAC: \$${avgCost.toStringAsFixed(2)}',
                                            style: type.mono10.copyWith(
                                              color: AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                          trailing: Text(
                                            '\$${totVal.toStringAsFixed(2)}',
                                            style: type.mono12Bold.copyWith(
                                              color:
                                                  AppPalette.primaryContainer,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                              : movs.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No inventory movements recorded in this period.',
                                        style: type.mono11.copyWith(
                                          color: AppPalette.outline,
                                        ),
                                      ),
                                    )
                                  : ListView.separated(
                                      itemCount: movs.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(
                                        height: 1,
                                        color: AppPalette.glassStroke,
                                      ),
                                      itemBuilder: (_, i) {
                                        final mv = movs[i];
                                        final qty =
                                            ((mv['net_quantity_delta'] ?? 0)
                                                    as num)
                                                .toInt();
                                        final valDelta =
                                            ((mv['net_value_delta'] ?? 0)
                                                    as num)
                                                .toDouble();
                                        return ListTile(
                                          dense: true,
                                          contentPadding: EdgeInsets.zero,
                                          leading: StatusBadge(
                                            label: mv['event_type']
                                                    ?.toString() ??
                                                'MOVE',
                                            tone: qty >= 0
                                                ? StatusTone.available
                                                : StatusTone.warning,
                                          ),
                                          title: Text(
                                            '${mv['material_code'] ?? ''} • ${mv['branch_code'] ?? ''}',
                                            style: type.sans12.copyWith(
                                              color: AppPalette.onSurface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          subtitle: Text(
                                            'Events: ${mv['event_count'] ?? 0} • Value Δ: \$${valDelta.toStringAsFixed(2)}',
                                            style: type.mono10.copyWith(
                                              color: AppPalette.onSurfaceVariant,
                                            ),
                                          ),
                                          trailing: Text(
                                            qty >= 0 ? '+$qty' : '$qty',
                                            style: type.mono12Bold.copyWith(
                                              color: qty >= 0
                                                  ? AppPalette.statusAvailable
                                                  : AppPalette.statusWarning,
                                            ),
                                          ),
                                        );
                                      },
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
