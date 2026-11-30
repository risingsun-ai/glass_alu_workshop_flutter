import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.3: Procurement Hub — POs, GRN & Cash & Carry (`/procurement`).
class ProcurementHubPage extends StatelessWidget {
  const ProcurementHubPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(branchId: branchId),
      child: const _ProcurementHubView(),
    );
  }
}

class _ProcurementHubView extends StatelessWidget {
  const _ProcurementHubView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();

    return BlocConsumer<ProcurementCubit, ProcurementState>(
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
          padding: const EdgeInsets.all(16),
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
                    l10n.navProcurement,
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NeonButton(
                        label: 'AP Invoices',
                        icon: Icons.receipt_outlined,
                        onPressed: () => context.go('/procurement/invoices'),
                      ),
                      const SizedBox(width: 8),
                      NeonButton(
                        label: 'Cash & Carry',
                        icon: Icons.point_of_sale,
                        variant: NeonButtonVariant.amber,
                        onPressed: () => _showCashCarryDialog(context, cubit),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (state.isLoading)
                const Center(
                  child: CircularProgressIndicator(
                    color: AppPalette.primaryContainer,
                  ),
                )
              else
                Expanded(
                  child: ListView.separated(
                    itemCount: state.purchaseOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final po = state.purchaseOrders[i];
                      final id = (po['id'] ?? '').toString();
                      final status = (po['status'] ?? 'DRAFT').toString();
                      return GlassPanel(
                        type: GlassPanelType.flat,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (po['po_number'] ?? id).toString(),
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                                Text(
                                  'Mode: ${po['procurement_mode'] ?? 'STANDARD_PO'}',
                                  style: type.mono10
                                      .copyWith(color: AppPalette.outline),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                StatusBadge(
                                  label: status,
                                  tone: status == 'RECEIVED'
                                      ? StatusTone.available
                                      : StatusTone.cyan,
                                ),
                                if (status == 'DRAFT') ...[
                                  const SizedBox(width: 8),
                                  NeonButton(
                                    label: l10n.actionApprove,
                                    dense: true,
                                    onPressed: () => cubit.approvePo(id),
                                  ),
                                ],
                              ],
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

  Future<void> _showCashCarryDialog(
    BuildContext context,
    ProcurementCubit cubit,
  ) async {
    final refCtrl = TextEditingController(text: 'CC-2026-001');
    final qtyCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: '12.50');
    final branchId =
        context.read<BranchContextCubit>().state.activeBranchId ?? '';

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Direct Cash & Carry Tender'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: refCtrl,
              decoration: const InputDecoration(labelText: 'Cash Receipt Ref'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantity'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: costCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Unit Cost'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          NeonButton(
            label: 'Submit Cash & Carry',
            variant: NeonButtonVariant.primary,
            onPressed: () {
              Navigator.of(ctx).pop();
              cubit.processCashAndCarry({
                'branch_id': branchId,
                'cash_tender_ref': refCtrl.text.trim(),
                'quantity': int.tryParse(qtyCtrl.text) ?? 1,
                'unit_cost': double.tryParse(costCtrl.text) ?? 0.0,
              });
            },
          ),
        ],
      ),
    );
  }
}
