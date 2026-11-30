import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/cubit/reports_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 7.2: Inventory Valuation & Ledger Movement Audit (`/reports/inventory`).
class InventoryAuditPage extends StatelessWidget {
  const InventoryAuditPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => InventoryAuditCubit(client)..load(branchId: branchId),
      child: const _InventoryAuditView(),
    );
  }
}

class _InventoryAuditView extends StatelessWidget {
  const _InventoryAuditView();

  @override
  Widget build(BuildContext context) {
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
        final v = state.valuation;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Inventory Valuation & Ledger Audit',
                style: type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              if (state.isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.primaryContainer,
                  ),
                )
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Total Inventory Value',
                        value: _num(v['total_inventory_value']),
                        unit: 'USD',
                        tone: StatusTone.cyan,
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'Virgin Stock Value',
                        value: _num(v['total_virgin_value']),
                        unit: 'USD',
                        tone: StatusTone.neutral,
                      ),
                    ),
                    SizedBox(
                      width: 220,
                      child: MetricCard(
                        label: 'QR Remnant Value',
                        value: _num(v['total_remnant_value']),
                        unit: 'USD',
                        tone: StatusTone.available,
                        valueColor: AppPalette.statusAvailable,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  static String _num(dynamic v) {
    if (v is num) return v.toStringAsFixed(2);
    return '0.00';
  }
}
