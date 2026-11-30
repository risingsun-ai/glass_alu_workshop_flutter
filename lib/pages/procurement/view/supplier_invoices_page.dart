import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/procurement/cubit/procurement_cubit.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 5.4: Supplier Invoices & AP Settlement (`/procurement/invoices`).
class SupplierInvoicesPage extends StatelessWidget {
  const SupplierInvoicesPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ProcurementCubit(client)..load(branchId: branchId),
      child: const _SupplierInvoicesView(),
    );
  }
}

class _SupplierInvoicesView extends StatelessWidget {
  const _SupplierInvoicesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<ProcurementCubit>();
    final auth = context.read<AuthBloc>().state;
    final opId = auth is AuthAuthenticated ? auth.user.username : 'ADM-01';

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
              Text(
                'Supplier Invoices (AP)',
                style: type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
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
                    itemCount: state.supplierInvoices.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final inv = state.supplierInvoices[i];
                      final id = (inv['id'] ?? '').toString();
                      final status = (inv['status'] ?? 'PENDING').toString();
                      final total =
                          (inv['total_amount'] as num?)?.toDouble() ?? 0.0;
                      final paid =
                          (inv['paid_amount'] as num?)?.toDouble() ?? 0.0;

                      return GlassPanel(
                        type: GlassPanelType.flat,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  (inv['invoice_number'] ?? id).toString(),
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                  ),
                                ),
                                Text(
                                  'Total: \$${total.toStringAsFixed(2)} • Paid: \$${paid.toStringAsFixed(2)}',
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
                                  tone: status == 'PAID'
                                      ? StatusTone.available
                                      : StatusTone.warning,
                                ),
                                if (status == 'PENDING') ...[
                                  const SizedBox(width: 8),
                                  NeonButton(
                                    label: l10n.actionApprove,
                                    dense: true,
                                    onPressed: () =>
                                        cubit.approveSupplierInvoice(id),
                                  ),
                                ] else if (status == 'APPROVED' &&
                                    total > paid) ...[
                                  const SizedBox(width: 8),
                                  NeonButton(
                                    label: l10n.actionPay,
                                    variant: NeonButtonVariant.primary,
                                    dense: true,
                                    onPressed: () => cubit.paySupplierInvoice(
                                      id,
                                      operatorId: opId,
                                      amount: total - paid,
                                    ),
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
}
