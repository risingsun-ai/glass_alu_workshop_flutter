import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/cubit/inventory_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:go_router/go_router.dart';

/// Screen 5.2: Par/Reorder Governance & Replenishment Alerts (`/inventory/reorder`).
class ReorderGovernancePage extends StatelessWidget {
  const ReorderGovernancePage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;
    return BlocProvider(
      create: (_) => ReorderGovernanceCubit(client)..load(branchId: branchId),
      child: const _ReorderGovernanceView(),
    );
  }
}

class _ReorderGovernanceView extends StatelessWidget {
  const _ReorderGovernanceView();

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final cubit = context.read<ReorderGovernanceCubit>();

    return BlocConsumer<ReorderGovernanceCubit, ReorderState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.error,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Par & Reorder Alerts',
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  NeonButton(
                    label: 'Refresh',
                    icon: Icons.refresh,
                    dense: true,
                    onPressed: () => cubit.load(),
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
                    itemCount: state.alerts.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final a = state.alerts[i];
                      return GlassPanel(
                        type: GlassPanelType.flat,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${a.materialCode} — ${a.materialName}',
                                    style: type.mono12Bold
                                        .copyWith(color: AppPalette.statusWarning),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Avail: ${a.availableQty} / Reorder: ${a.reorderPointQty} • Rec Order: ${a.recommendedOrderQty}',
                                    style: type.mono10
                                        .copyWith(color: AppPalette.outline),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const StatusBadge(
                                  label: 'LOW',
                                  tone: StatusTone.warning,
                                ),
                                const SizedBox(width: 8),
                                NeonButton(
                                  label: 'Create PO',
                                  variant: NeonButtonVariant.primary,
                                  dense: true,
                                  onPressed: () => context.go('/procurement'),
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
          ),
        );
      },
    );
  }
}
