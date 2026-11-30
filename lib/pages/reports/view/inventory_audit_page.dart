import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/obsidian_kpi_strip.dart';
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
        final materials = (val['by_material'] as List?) ??
            (val['items'] as List?) ??
            const [];
        final movs = (state.movements['movements'] as List?) ??
            (state.movements['items'] as List?) ??
            const [];

        final totalVal = ((val['total_valuation'] ??
                val['total_value'] ??
                0) as num)
            .toDouble();
        final fullVal =
            ((val['full_sheet_valuation'] ?? 0) as num).toDouble();
        final remVal = ((val['remnant_valuation'] ?? 0) as num).toDouble();

        return Padding(
          padding: EdgeInsets.all(context.isPhone ? 12 : 16),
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
                        'FINANCIAL AUDIT / WAC VALUATION & LEDGER',
                        style: type.mono10.copyWith(
                          color: AppPalette.primaryContainer,
                          letterSpacing: 1.0,
                        ),
                      ),
                      Text(
                        l10n.navReportsInventory,
                        style: type.sans18.copyWith(
                          color: AppPalette.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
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
                          SegmentedItem(value: 0, label: 'WAC Valuation'),
                          SegmentedItem(value: 1, label: 'Movement Audit'),
                        ],
                      ),
                      NeonButton(
                        label: 'Refresh',
                        icon: Icons.refresh,
                        dense: true,
                        onPressed: () => cubit.load(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ObsidianKpiStrip(
                cards: [
                  MetricCard(
                    label: 'Total Inventory Value',
                    value: '\$${totalVal.toStringAsFixed(0)}',
                    icon: Icons.account_balance_outlined,
                    tone: StatusTone.cyan,
                  ),
                  MetricCard(
                    label: 'Full Sheets / Bars',
                    value: '\$${fullVal.toStringAsFixed(0)}',
                    icon: Icons.inventory_2_outlined,
                    tone: StatusTone.available,
                  ),
                  MetricCard(
                    label: 'QR Remnants Value',
                    value: '\$${remVal.toStringAsFixed(0)}',
                    icon: Icons.qr_code_2,
                    tone: StatusTone.warning,
                  ),
                  MetricCard(
                    label: 'Ledger Movements',
                    value: '${movs.length}',
                    icon: Icons.swap_vert,
                    tone: StatusTone.cyan,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: state.isLoading && val.isEmpty && state.movements.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : GlassPanel(
                        padding: const EdgeInsets.all(14),
                        child: _tab == 0
                            ? materials.isEmpty
                                ? Center(
                                    child: Text(
                                      'No per-material valuation breakdown available.',
                                      style: type.sans12.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: materials.length,
                                    separatorBuilder: (_, __) => const Divider(
                                      height: 1,
                                      color: AppPalette.glassStroke,
                                    ),
                                    itemBuilder: (_, i) {
                                      final m =
                                          materials[i] as Map<String, dynamic>;
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        title: Text(
                                          '${m['material_name'] ?? m['material_code'] ?? 'Material'}',
                                          style: type.sans13.copyWith(
                                            color: AppPalette.onSurface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Qty: ${m['total_qty'] ?? m['quantity'] ?? 0} • Avg WAC: \$${((m['weighted_avg_cost'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                        trailing: Text(
                                          '\$${((m['total_value'] ?? m['valuation'] ?? 0) as num).toDouble().toStringAsFixed(2)}',
                                          style: type.mono12.copyWith(
                                            color: AppPalette.primaryContainer,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      );
                                    },
                                  )
                            : movs.isEmpty
                                ? Center(
                                    child: Text(
                                      'No inventory movements recorded in this period.',
                                      style: type.sans12.copyWith(
                                        color: AppPalette.onSurfaceVariant,
                                      ),
                                    ),
                                  )
                                : ListView.separated(
                                    itemCount: movs.length,
                                    separatorBuilder: (_, __) => const Divider(
                                      height: 1,
                                      color: AppPalette.glassStroke,
                                    ),
                                    itemBuilder: (_, i) {
                                      final mv =
                                          movs[i] as Map<String, dynamic>;
                                      final qty =
                                          ((mv['quantity_delta'] ??
                                                  mv['quantity'] ??
                                                  0) as num)
                                              .toInt();
                                      return ListTile(
                                        dense: true,
                                        contentPadding: EdgeInsets.zero,
                                        leading: StatusBadge(
                                          label: mv['movement_type']
                                                  ?.toString() ??
                                              'MOVE',
                                          tone: qty >= 0
                                              ? StatusTone.available
                                              : StatusTone.warning,
                                        ),
                                        title: Text(
                                          '${mv['sku_or_qr'] ?? mv['material_name'] ?? mv['stock_item_id'] ?? ''}',
                                          style: type.sans12.copyWith(
                                            color: AppPalette.onSurface,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${mv['reference_type'] ?? ''} ${mv['reference_id'] ?? ''} • ${mv['created_at'] ?? ''}',
                                          style: type.mono10.copyWith(
                                            color: AppPalette.onSurfaceVariant,
                                          ),
                                        ),
                                        trailing: Text(
                                          qty >= 0 ? '+$qty' : '$qty',
                                          style: type.mono12.copyWith(
                                            color: qty >= 0
                                                ? AppPalette.statusAvailable
                                                : AppPalette.statusWarning,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      );
                                    },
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
