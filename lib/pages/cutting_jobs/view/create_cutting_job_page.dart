import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/cutting_jobs/cubit/cutting_jobs_cubit.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:go_router/go_router.dart';

/// Screen 3.1b: Manual Cutting Job Creator (`/cutting/jobs/new`).
class CreateCuttingJobPage extends StatelessWidget {
  const CreateCuttingJobPage({super.key, required this.client});
  final GlassAluApiClient client;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreateCuttingJobCubit(client)..loadMaterials(),
      child: const _CreateCuttingJobView(),
    );
  }
}

class _CreateCuttingJobView extends StatefulWidget {
  const _CreateCuttingJobView();

  @override
  State<_CreateCuttingJobView> createState() => _CreateCuttingJobViewState();
}

class _CreateCuttingJobViewState extends State<_CreateCuttingJobView> {
  final _jobNumCtrl = TextEditingController(
    text: 'JOB-${DateTime.now().millisecondsSinceEpoch % 100000}',
  );
  final _custCtrl = TextEditingController();
  final _partCodeCtrl = TextEditingController(text: 'PANE-A1');
  final _wCtrl = TextEditingController(text: '1180');
  final _hCtrl = TextEditingController(text: '1480');
  final _qtyCtrl = TextEditingController(text: '4');
  String? _materialId;
  final List<PartInputDto> _parts = [];

  @override
  void dispose() {
    _jobNumCtrl.dispose();
    _custCtrl.dispose();
    _partCodeCtrl.dispose();
    _wCtrl.dispose();
    _hCtrl.dispose();
    _qtyCtrl.dispose();
    super.dispose();
  }

  void _addPart() {
    final w = double.tryParse(_wCtrl.text) ?? 0;
    final h = double.tryParse(_hCtrl.text) ?? 0;
    final q = int.tryParse(_qtyCtrl.text) ?? 1;
    if (w <= 0 || h <= 0 || _partCodeCtrl.text.trim().isEmpty) return;
    setState(() {
      _parts.add(
        PartInputDto(
          partCode: _partCodeCtrl.text.trim(),
          widthMm: w,
          heightMm: h,
          quantity: q,
          rotatable: true,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final cubit = context.read<CreateCuttingJobCubit>();
    final branchId = context.watch<BranchContextCubit>().state.activeBranchId;

    return BlocConsumer<CreateCuttingJobCubit, CreateCuttingJobState>(
      listener: (context, state) {
        if (state.feedbackMessage != null) {
          AppSnack.show(
            context,
            state.feedbackMessage!,
            state.feedbackSeverity ?? AppSnackSeverity.info,
          );
        }
        if (state.createdJobId != null && state.createdJobId!.isNotEmpty) {
          context.go('/cutting/jobs/${state.createdJobId}/optimize');
        }
      },
      builder: (context, state) {
        final mats = state.materials;
        _materialId ??= mats.isNotEmpty ? mats.first.id : null;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'New Cutting Job',
                style: type.sans16.copyWith(
                  color: AppPalette.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              GlassPanel(
                type: GlassPanelType.flat,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _jobNumCtrl,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).cutJobNumber,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _custCtrl,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).cutCustomerName,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (mats.isNotEmpty)
                      DropdownButtonFormField<String>(
                        initialValue: _materialId,
                        isExpanded: true,
                        dropdownColor: AppPalette.chromeCard,
                        items: [
                          for (final m in mats)
                            DropdownMenuItem(
                              value: m.id,
                              child: Text('${m.code} — ${m.name}'),
                            ),
                        ],
                        onChanged: (v) => setState(() => _materialId = v),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              GlassPanel(
                type: GlassPanelType.flat,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        SizedBox(
                          width: 140,
                          child: TextField(
                            controller: _partCodeCtrl,
                            decoration:
                                const InputDecoration(labelText: 'Part Code'),
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _wCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Width (mm)'),
                          ),
                        ),
                        SizedBox(
                          width: 110,
                          child: TextField(
                            controller: _hCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Height (mm)'),
                          ),
                        ),
                        SizedBox(
                          width: 80,
                          child: TextField(
                            controller: _qtyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).procQty,
                      ),
                          ),
                        ),
                        NeonButton(
                          label: AppLocalizations.of(context).cutAddPart,
                          icon: Icons.add,
                          onPressed: _addPart,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final p in _parts)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          '${p.partCode} • ${p.widthMm}×${p.heightMm}mm × ${p.quantity}',
                          style: type.mono11
                              .copyWith(color: AppPalette.primaryContainer),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              NeonButton(
                label: l10n.actionCreate,
                icon: Icons.play_arrow,
                variant: NeonButtonVariant.primary,
                expanded: true,
                onPressed: state.isSubmitting ||
                        _materialId == null ||
                        _parts.isEmpty
                    ? null
                    : () => cubit.createJob(
                          CreateJobRequest(
                            jobNumber: _jobNumCtrl.text.trim(),
                            customerName: _custCtrl.text.trim().isEmpty
                                ? null
                                : _custCtrl.text.trim(),
                            materialId: _materialId!,
                            branchId: branchId,
                            parts: _parts,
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
