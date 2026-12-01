import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:go_router/go_router.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_event.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_state.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/painters.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/segmented_control.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/inspector_dock.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/viewport_overlays.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';
import 'package:glass_alu_workshop_flutter/widgets/cad_canvas_viewport.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';
import 'package:printing/printing.dart';

/// Screen 3.2: Interactive 2D Guillotine Optimization Workbench
/// (`/cutting/jobs/:job_id/optimize`), cloned 1:1 from
/// `DESIGNS/CadCanvasViewport_mine_refactored.html`.
class OptimizationPage extends StatelessWidget {
  const OptimizationPage({
    super.key,
    this.jobId,
    this.cuttingApi,
    this.pdfExports,
    this.operatorId,
  });

  final String? jobId;
  final CuttingShopfloorApiService? cuttingApi;
  final PdfExportsApiService? pdfExports;
  final String? operatorId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<WorkbenchBloc>(
      create: (_) => WorkbenchBloc(
        cuttingApi: cuttingApi,
        initialJobId: jobId,
      ),
      child: _OptimizationWorkbenchView(
        pdfExports: pdfExports,
        operatorId: operatorId ?? 'operator-default',
      ),
    );
  }
}

class _OptimizationWorkbenchView extends StatefulWidget {
  const _OptimizationWorkbenchView({
    this.pdfExports,
    required this.operatorId,
  });

  final PdfExportsApiService? pdfExports;
  final String operatorId;

  @override
  State<_OptimizationWorkbenchView> createState() =>
      _OptimizationWorkbenchViewState();
}

class _OptimizationWorkbenchViewState
    extends State<_OptimizationWorkbenchView> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openInspectorSheet(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.chromePanel,
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const SizedBox(
          height: 540,
          child: InspectorDock(),
        ),
      ),
    );
  }

  String _resolveFeedbackMessage(
    AppLocalizations l10n,
    WorkbenchFeedback feedback,
  ) {
    return switch (feedback.code) {
      'optimization_started' => l10n.snackOptimizationStarted,
      'optimization_complete' => l10n.snackOptimizationComplete,
      'datum_stored' => l10n.snackDatumStored,
      'feed_hold' => l10n.snackFeedHoldActive,
      'stock_reserved' => l10n.snackStockReserved,
      'job_released' => l10n.snackJobReleased,
      'api_error' => l10n.snackApiError(feedback.detail ?? ''),
      _ => feedback.detail ?? l10n.snackExportReady,
    };
  }

  Future<void> _showWorkbenchDialog(
    BuildContext context,
    WorkbenchDialog dialog,
  ) async {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    if (dialog == WorkbenchDialog.customKerf) {
      final controller = TextEditingController(
        text: bloc.state.activeKerfWidth.toString(),
      );
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.customKerfTitle),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: true,
            decoration: InputDecoration(hintText: l10n.customKerfHint),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.actionCancel),
            ),
            NeonButton(
              label: l10n.actionApply,
              onPressed: () {
                final v = double.tryParse(controller.text.trim());
                if (v != null && v > 0) {
                  bloc.add(KerfPresetSet(v));
                }
                Navigator.of(ctx).pop();
              },
            ),
          ],
        ),
      );
      controller.dispose();
    } else if (dialog == WorkbenchDialog.exportDxf) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.exportDxfTitle),
          content: Text(l10n.exportDxfBody, style: type.mono11),
          actions: [
            NeonButton(
              label: l10n.actionApply,
              onPressed: () {
                Navigator.of(ctx).pop();
                AppSnack.success(context, l10n.snackExportReady);
              },
            ),
          ],
        ),
      );
    } else if (dialog == WorkbenchDialog.feedHold) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.feedHoldTitle),
          content: Text(l10n.feedHoldBody, style: type.mono11),
          actions: [
            NeonButton(
              label: l10n.actionApply,
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
    }

    if (mounted) {
      bloc.add(const DialogDismissed());
    }
  }

  Future<void> _showCmmDialog(BuildContext context) async {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.colorize,
              size: 20,
              color: AppPalette.primaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.cmmDialogTitle)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _cmmRow('Stylus Diameter:', 'Ø 2.000 mm', AppPalette.onSurface, type),
            const SizedBox(height: 6),
            _cmmRow(
              'Deflection Compensation:',
              '±0.003 mm',
              AppPalette.statusAvailable,
              type,
            ),
            const SizedBox(height: 6),
            _cmmRow('Wheel Contact Angle:', '145° Float', AppPalette.onSurface, type),
            const SizedBox(height: 6),
            _cmmRow(
              'Optical OSNAP Status:',
              'CALIBRATED',
              AppPalette.primaryContainer,
              type,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              bloc.add(const CmmDialogToggled());
            },
            child: Text(l10n.actionCancel),
          ),
          NeonButton(
            label: l10n.actionStoreDatum,
            onPressed: () {
              Navigator.of(ctx).pop();
              bloc.add(const StoreDatumRequested());
            },
          ),
        ],
      ),
    );
  }

  Widget _cmmRow(String k, String v, Color vColor, AppTypography type) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: type.mono11.copyWith(color: AppPalette.outline)),
        Text(v, style: type.mono11Bold.copyWith(color: vColor)),
      ],
    );
  }

  Future<void> _printPdf(
    BuildContext context,
    Future<List<int>> Function() fetcher,
    String title,
  ) async {
    try {
      final bytes = await fetcher();
      await Printing.layoutPdf(
        name: title,
        onLayout: (_) async => Uint8List.fromList(bytes),
      );
    } catch (err) {
      if (!context.mounted) return;
      final (sev, msg, _) = ApiErrorMapper.map(err);
      AppSnack.show(context, msg, sev);
    }
  }

  Future<void> _showFloorReleaseReceiptModal(
    BuildContext context,
    WorkbenchState state,
  ) async {
    final jobId = state.jobId;
    final release = state.releaseResult ?? const <String, dynamic>{};
    final offcuts = (release['generated_offcuts'] as List?) ??
        (release['offcuts'] as List?) ??
        const [];
    final pdfApi = widget.pdfExports;
    final type = context.type;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppPalette.chromePanel,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.qr_code_2,
                  color: AppPalette.statusAvailable,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Floor Release Receipt • Job Released',
                    style: type.sans16.copyWith(
                      color: AppPalette.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (offcuts.isNotEmpty) ...[
              Text(
                'GENERATED QR OFFCUTS (${offcuts.length})',
                style: type.mono10.copyWith(
                  color: AppPalette.primaryContainer,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final o in offcuts)
                    StatusBadge(
                      label:
                          '${(o as Map)['qr_code'] ?? o['id']} (${o['width_mm'] ?? ''}×${o['height_mm'] ?? ''})',
                      tone: StatusTone.available,
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            if (pdfApi != null && jobId != null) ...[
              Text(
                'WORKSHOP PRINTABLES & LABELS',
                style: type.mono10.copyWith(
                  color: AppPalette.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  NeonButton(
                    label: 'Job Traveler PDF',
                    icon: Icons.description_outlined,
                    variant: NeonButtonVariant.primary,
                    dense: true,
                    onPressed: () => _printPdf(
                      context,
                      () => pdfApi.downloadJobTravelerPdf(jobId),
                      'job-$jobId-traveler.pdf',
                    ),
                  ),
                  NeonButton(
                    label: 'Sheet Cut-Map PDF',
                    icon: Icons.grid_on_outlined,
                    dense: true,
                    onPressed: () => _printPdf(
                      context,
                      () => pdfApi.downloadSheetCutmapPdf(
                        jobId,
                        state.activeSheetIndex + 1,
                      ),
                      'job-$jobId-sheet-${state.activeSheetIndex + 1}.pdf',
                    ),
                  ),
                  NeonButton(
                    label: 'Thermal Piece Labels (A4)',
                    icon: Icons.label_outline,
                    dense: true,
                    onPressed: () => _printPdf(
                      context,
                      () => pdfApi.downloadPieceLabelsPdf(jobId),
                      'job-$jobId-labels.pdf',
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showCancelJobDialog(
    BuildContext context,
    WorkbenchBloc bloc,
    String jobId,
  ) async {
    final reasonCtrl = TextEditingController(
      text: 'Supervisor cancelled cutting job from workbench',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.chromePanel,
        title: const Text('Cancel Cutting Job'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Cancellation Reason'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep Job'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel Job'),
          ),
        ],
      ),
    );
    if (ok == true) {
      bloc.add(
        JobCancelRequested(
          jobId: jobId,
          operatorId: widget.operatorId,
          reason: reasonCtrl.text.trim(),
        ),
      );
    }
  }

  Future<void> _showCancelConflictDialog(
    BuildContext context,
    WorkbenchBloc bloc,
    WorkbenchState state,
  ) async {
    final jobId = state.jobId;
    if (jobId == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppPalette.chromePanel,
        title: const Text('409 Conflict — Force Override Required'),
        content: Text(
          state.cancelConflictMessage ??
              'This job has active floor reservations or linked stock. Force override to cancel?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Abort'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Force Cancel Job'),
          ),
        ],
      ),
    );
    if (ok == true) {
      bloc.add(
        JobCancelRequested(
          jobId: jobId,
          operatorId: widget.operatorId,
          reason: 'Supervisor force override cancellation',
          forceOverride: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);

    return MultiBlocListener(
      listeners: [
        BlocListener<WorkbenchBloc, WorkbenchState>(
          listenWhen: (prev, curr) =>
              curr.feedback != null && curr.feedback != prev.feedback,
          listener: (context, state) {
            final fb = state.feedback;
            if (fb == null) return;
            AppSnack.show(
              context,
              _resolveFeedbackMessage(l10n, fb),
              fb.severity,
            );
            bloc.add(const FeedbackCleared());
          },
        ),
        BlocListener<WorkbenchBloc, WorkbenchState>(
          listenWhen: (prev, curr) =>
              curr.releaseResult != null &&
              curr.releaseResult != prev.releaseResult,
          listener: (context, state) =>
              _showFloorReleaseReceiptModal(context, state),
        ),
        BlocListener<WorkbenchBloc, WorkbenchState>(
          listenWhen: (prev, curr) =>
              curr.cancelConflictMessage != null &&
              curr.cancelConflictMessage != prev.cancelConflictMessage,
          listener: (context, state) =>
              _showCancelConflictDialog(context, bloc, state),
        ),
        BlocListener<WorkbenchBloc, WorkbenchState>(
          listenWhen: (prev, curr) =>
              curr.dialog != WorkbenchDialog.none && curr.dialog != prev.dialog,
          listener: (context, state) =>
              _showWorkbenchDialog(context, state.dialog),
        ),
        BlocListener<WorkbenchBloc, WorkbenchState>(
          listenWhen: (prev, curr) =>
              curr.cmmDialogOpen && !prev.cmmDialogOpen,
          listener: (context, _) => _showCmmDialog(context),
        ),
      ],
      child: CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          const SingleActivator(LogicalKeyboardKey.keyV): () =>
              bloc.add(const ToolSelected(CadTool.select)),
          const SingleActivator(LogicalKeyboardKey.keyH): () =>
              bloc.add(const ToolSelected(CadTool.pan)),
          const SingleActivator(LogicalKeyboardKey.keyM): () =>
              bloc.add(const ToolSelected(CadTool.measure)),
          const SingleActivator(LogicalKeyboardKey.keyK): () =>
              bloc.add(const KerfBandToggled()),
          const SingleActivator(LogicalKeyboardKey.keyC): () =>
              bloc.add(const GuillotineStageCycled()),
          const SingleActivator(LogicalKeyboardKey.keyF): () =>
              bloc.add(const CadViewReset()),
          const SingleActivator(LogicalKeyboardKey.keyS): () =>
              bloc.add(const SnapToggled()),
          const SingleActivator(LogicalKeyboardKey.keyO): () =>
              bloc.add(const OrthoToggled()),
          const SingleActivator(LogicalKeyboardKey.keyP): () =>
              bloc.add(const CmmDialogToggled()),
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              bloc.add(const MeasureCleared()),
          const SingleActivator(LogicalKeyboardKey.home): () =>
              bloc.add(const BedOriginReset()),
        },
        child: Focus(
          autofocus: true,
          child: ResponsiveLayout(
            builder: (context, sizeClass) {
              return Scaffold(
                key: _scaffoldKey,
                backgroundColor: AppPalette.background,
                endDrawer: sizeClass == ScreenSizeClass.tabletNarrow
                    ? const Drawer(
                        width: 320,
                        backgroundColor: AppPalette.chromePanel,
                        child: SafeArea(child: InspectorDock()),
                      )
                    : null,
                body: SafeArea(
                  child: Column(
                    children: [
                      const _TopAppBar(),
                      const _SecondarySubHeader(),
                      const _SheetSelectorBar(),
                      Expanded(
                        child: _CockpitBody(
                          sizeClass: sizeClass,
                          onOpenCompactInspector: () {
                            if (sizeClass == ScreenSizeClass.tabletNarrow) {
                              _scaffoldKey.currentState?.openEndDrawer();
                            } else {
                              _openInspectorSheet(context);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TopAppBar extends StatelessWidget {
  const _TopAppBar();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromeHeader, 0.95),
        border: const Border(bottom: BorderSide(color: AppPalette.glassStroke)),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            icon: const Icon(Icons.arrow_back, size: 18),
            color: AppPalette.primaryContainer,
            tooltip: 'Back to Cutting Jobs',
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).maybePop();
              } else {
                GoRouter.maybeOf(context)?.go('/cutting/jobs');
              }
            },
          ),
          const SizedBox(width: 6),
          // Brand Logo & Title
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: AppPalette.chromeInset,
              borderRadius: radii.lgBorder,
              border: Border.all(
                color: AppPalette.a(AppPalette.primaryContainer, 0.4),
              ),
              boxShadow: AppShadows.glow(
                AppPalette.primaryContainer,
                12,
                opacity: 0.3,
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '2D',
              style: type.mono12Bold.copyWith(color: AppPalette.primaryContainer),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text(
                    l10n.appTitle,
                    style: type.sans14Bold.copyWith(color: AppPalette.onSurface),
                  ),
                if (!context.isPhone) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppPalette.a(AppPalette.primaryContainer, 0.1),
                      borderRadius: radii.xsBorder,
                      border: Border.all(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.2),
                      ),
                    ),
                    child: Text(
                      l10n.appVersionTag,
                      style: type.mono10
                          .copyWith(color: AppPalette.a(AppPalette.primaryContainer, 0.8)),
                    ),
                  ),
                ],
                if (context.isDesktop) ...[
                  const SizedBox(width: 16),
                  NavTabButton(
                    label: l10n.navFile,
                    active: false,
                    onTap: () => bloc.add(const CadViewReset()),
                  ),
                  NavTabButton(
                    label: l10n.navEdit,
                    active: false,
                    onTap: () => bloc.add(
                      const ToolSelected(CadTool.measure),
                    ),
                  ),
                  NavTabButton(
                    label: l10n.navGeometry,
                    active: false,
                    onTap: () => bloc.add(
                      const GuillotineStageCycled(),
                    ),
                  ),
                  BlocBuilder<WorkbenchBloc, WorkbenchState>(
                    buildWhen: (p, c) =>
                        p.jobStatus != c.jobStatus || p.isApiBusy != c.isApiBusy,
                    builder: (context, s) => NavTabButton(
                      label: l10n.navOptimize,
                      active: true,
                      onTap: s.canOptimize
                          ? () => bloc.add(const OptimizationStarted())
                          : () {},
                    ),
                  ),
                  NavTabButton(
                    label: l10n.navExport,
                    active: false,
                    onTap: () => bloc.add(const ExportDxfRequested()),
                  ),
                ],
                if (!context.isPhone)
                  BlocBuilder<WorkbenchBloc, WorkbenchState>(
                    buildWhen: (p, c) =>
                        p.jobDetail != c.jobDetail ||
                        p.optimizeResult != c.optimizeResult ||
                        p.jobId != c.jobId,
                    builder: (context, s) {
                      final detail = s.jobDetail;
                      final opt = s.optimizeResult;
                      if (detail == null && opt == null) {
                        return const SizedBox.shrink();
                      }
                      final jobNum =
                          (detail?['job_number'] as String?)?.isNotEmpty == true
                              ? detail!['job_number'] as String
                              : (s.jobId ?? 'JOB');
                      final utilPct = opt?.overallUtilizationPct ??
                          (detail?['overall_utilization_pct'] as num?)
                              ?.toDouble() ??
                          0.0;
                      final cost = opt?.totalSheetCost ??
                          (detail?['total_sheet_cost'] as num?)?.toDouble() ??
                          0.0;
                      final offcutsM2 = opt?.totalReusableAreaM2 ??
                          (detail?['total_reusable_area_m2'] as num?)
                              ?.toDouble() ??
                          0.0;
                      return Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.chromeCard,
                            borderRadius: radii.lgBorder,
                            border: Border.all(
                              color: AppPalette.a(
                                AppPalette.primaryContainer,
                                0.35,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                jobNum,
                                style: type.mono11Bold.copyWith(
                                  color: AppPalette.primaryContainer,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Yield: ${utilPct.toStringAsFixed(2)}%',
                                style: type.mono10Bold.copyWith(
                                  color: AppPalette.statusAvailable,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Cost: \$${cost.toStringAsFixed(2)}',
                                style: type.mono10Bold.copyWith(
                                  color: AppPalette.statusWarning,
                                ),
                              ),
                              if (context.isDesktop) ...[
                                const SizedBox(width: 8),
                                Text(
                                  'Offcuts: ${offcutsM2.toStringAsFixed(2)} m²',
                                  style: type.mono10Bold.copyWith(
                                    color: AppPalette.primary,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            ),
          ),
          const SizedBox(width: 8),

          if (!context.isPhone) ...[
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  icon: const Icon(Icons.tune, size: 18),
                  color: AppPalette.outline,
                  onPressed: () => bloc.add(const CmmDialogToggled()),
                ),
                const Positioned(
                  right: 8,
                  top: 8,
                  child: StatusDot(tone: StatusTone.available, size: 6),
                ),
              ],
            ),
            const SizedBox(width: 6),
            NeonButton(
              label: l10n.actionExportDxf,
              icon: Icons.file_download_outlined,
              variant: NeonButtonVariant.ghost,
              onPressed: () => bloc.add(const ExportDxfRequested()),
            ),
            const SizedBox(width: 8),
          ],
          BlocBuilder<WorkbenchBloc, WorkbenchState>(
            buildWhen: (p, c) =>
                p.jobStatus != c.jobStatus || p.isApiBusy != c.isApiBusy,
            builder: (context, s) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.isJobCompleted) ...[
                  const StatusBadge(
                    label: 'COMPLETED',
                    tone: StatusTone.available,
                  ),
                  const SizedBox(width: 8),
                ],
                NeonButton(
                  label: context.isPhone
                      ? l10n.navOptimize
                      : l10n.actionRunOptimization,
                  icon: Icons.play_arrow,
                  variant: NeonButtonVariant.primary,
                  onPressed: s.canOptimize
                      ? () => bloc.add(const OptimizationStarted())
                      : null,
                ),
              ],
            ),
          ),
          BlocBuilder<WorkbenchBloc, WorkbenchState>(
            buildWhen: (p, c) =>
                p.jobId != c.jobId ||
                p.jobStatus != c.jobStatus ||
                p.optimizeResult != c.optimizeResult ||
                p.isApiBusy != c.isApiBusy,
            builder: (context, s) {
              final jid = s.jobId;
              if (jid == null || context.isPhone) {
                return const SizedBox.shrink();
              }
              final parentState = context
                  .findAncestorStateOfType<_OptimizationWorkbenchViewState>();
              final opId = parentState?.widget.operatorId ?? 'operator-default';
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (s.optimizeResult != null && s.jobStatus == 'DRAFT') ...[
                    const SizedBox(width: 6),
                    NeonButton(
                      label: 'Reserve',
                      icon: Icons.lock_outline,
                      dense: true,
                      onPressed: s.isApiBusy
                          ? null
                          : () => bloc.add(
                                JobReserveRequested(
                                  jobId: jid,
                                  operatorId: opId,
                                ),
                              ),
                    ),
                  ],
                  if (s.optimizeResult != null &&
                      (s.jobStatus == 'DRAFT' || s.jobStatus == 'RESERVED')) ...[
                    const SizedBox(width: 6),
                    NeonButton(
                      label: 'Release',
                      icon: Icons.send_outlined,
                      variant: NeonButtonVariant.primary,
                      dense: true,
                      onPressed: s.isApiBusy
                          ? null
                          : () => bloc.add(
                                JobReleaseRequested(
                                  jobId: jid,
                                  operatorId: opId,
                                ),
                              ),
                    ),
                  ],
                  if (s.jobStatus == 'RELEASED') ...[
                    const SizedBox(width: 6),
                    NeonButton(
                      label: 'Receipt & PDFs',
                      icon: Icons.qr_code_2,
                      dense: true,
                      onPressed: () =>
                          parentState?._showFloorReleaseReceiptModal(context, s),
                    ),
                  ],
                  if (s.jobStatus != 'CANCELLED') ...[
                    const SizedBox(width: 6),
                    NeonButton(
                      label: 'Cancel',
                      icon: Icons.cancel_outlined,
                      variant: NeonButtonVariant.danger,
                      dense: true,
                      onPressed: s.isApiBusy
                          ? null
                          : () => parentState?._showCancelJobDialog(
                                context,
                                bloc,
                                jid,
                              ),
                    ),
                  ],
                ],
              );
            },
          ),
          if (!context.isPhone) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.only(left: 10),
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: AppPalette.glassStroke)),
              ),
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      AppPalette.a(AppPalette.primaryContainer, 0.4),
                      AppPalette.surfaceContainerHigh,
                    ],
                  ),
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.6),
                  ),
                ),
                child: const Icon(
                  Icons.person,
                  size: 15,
                  color: AppPalette.primaryContainer,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SecondarySubHeader extends StatelessWidget {
  const _SecondarySubHeader();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromeSubheader, 0.90),
        border: const Border(bottom: BorderSide(color: AppPalette.glassStroke)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _SubNavUnderlineTab(
                    icon: Icons.layers_outlined,
                    label: l10n.subTabCadViewport,
                    active: state.activeSubNavTab == SubNavTab.cadViewport,
                    onTap: () => bloc.add(
                      const SubNavTabSelected(SubNavTab.cadViewport),
                    ),
                  ),
                  _SubNavUnderlineTab(
                    icon: Icons.splitscreen,
                    label: l10n.subTabBoundaryConditions,
                    active:
                        state.activeSubNavTab == SubNavTab.boundaryConditions,
                    onTap: () => bloc.add(
                      const SubNavTabSelected(SubNavTab.boundaryConditions),
                    ),
                  ),
                  _SubNavUnderlineTab(
                    icon: Icons.grid_4x4,
                    label: l10n.subTabTopologyMesh,
                    active: state.activeSubNavTab == SubNavTab.topologyMesh,
                    onTap: () => bloc.add(
                      const SubNavTabSelected(SubNavTab.topologyMesh),
                    ),
                  ),
                  _SubNavUnderlineTab(
                    icon: Icons.terminal,
                    label: l10n.subTabGCodeTrace,
                    active: state.activeSubNavTab == SubNavTab.gcodeTrace,
                    onTap: () => bloc.add(
                      const SubNavTabSelected(SubNavTab.gcodeTrace),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (!context.isPhone) ...[
            const SizedBox(width: 8),
            SegmentedControl<CadMode>(
              selected: state.activeCadMode,
              onChanged: (m) => bloc.add(CadModeSet(m)),
              items: [
                SegmentedItem(value: CadMode.vector, label: l10n.cadModeVector),
                SegmentedItem(value: CadMode.shaded, label: l10n.cadModeShaded),
                SegmentedItem(
                  value: CadMode.wireframe,
                  label: l10n.cadModeWireframe,
                ),
                SegmentedItem(
                  value: CadMode.thermal,
                  label: l10n.cadModeThermal,
                  icon: Icons.local_fire_department,
                ),
              ],
            ),
          ],
          if (context.isDesktop) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: AppPalette.chromeCard,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const StatusDot(
                    tone: StatusTone.available,
                    size: 6,
                    pulse: true,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    l10n.viewportMetaLabel(state.scalePercent),
                    style: type.mono11
                        .copyWith(color: AppPalette.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SheetSelectorBar extends StatelessWidget {
  const _SheetSelectorBar();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    if (state.layouts.isEmpty) return const SizedBox.shrink();
    final bloc = context.read<WorkbenchBloc>();
    final type = context.type;
    final radii = context.radii;
    final active = state.activeSheet;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromeSubheader, 0.85),
        border: const Border(bottom: BorderSide(color: AppPalette.glassStroke)),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (var i = 0; i < state.layouts.length; i++)
                    _SubNavUnderlineTab(
                      icon: Icons.layers_outlined,
                      label:
                          'SHEET: ${state.layouts[i].sheetSku} (${state.layouts[i].rawWidthMm.toStringAsFixed(0)} × ${state.layouts[i].rawHeightMm.toStringAsFixed(0)} mm)',
                      active: i == state.activeSheetIndex,
                      onTap: () => bloc.add(SheetTabSelected(i)),
                    ),
                ],
              ),
            ),
          ),
          if (active != null && !context.isPhone) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppPalette.chromeCard,
                borderRadius: radii.lgBorder,
                border: Border.all(
                  color: AppPalette.a(AppPalette.primaryContainer, 0.30),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Yield: ${active.utilizationPct.toStringAsFixed(2)}%',
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.statusAvailable,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '|',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ),
                  Text(
                    'Cuts: ${active.orderedCutLines.length}',
                    style: type.mono10Bold.copyWith(
                      color: const Color(0xFFFF4D6D),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '|',
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ),
                  Text(
                    'Offcuts: ${active.reusableOffcuts.length}',
                    style: type.mono10Bold.copyWith(
                      color: AppPalette.primaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubNavUnderlineTab extends StatelessWidget {
  const _SubNavUnderlineTab({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final fg = active ? AppPalette.primaryContainer : AppPalette.outline;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AppPalette.a(AppPalette.primaryContainer, 0.05)
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: active
                    ? AppPalette.primaryContainer
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                style: (active ? type.mono12Bold : type.mono12)
                    .copyWith(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CockpitBody extends StatelessWidget {
  const _CockpitBody({
    required this.sizeClass,
    required this.onOpenCompactInspector,
  });

  final ScreenSizeClass sizeClass;
  final VoidCallback onOpenCompactInspector;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final isCompact = sizeClass == ScreenSizeClass.phone ||
        sizeClass == ScreenSizeClass.tabletNarrow;

    if (state.isApiBusy && state.jobDetail == null && state.layouts.isEmpty) {
      return _WorkbenchLoadingView(jobId: state.jobId);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              // Primary Interactive 2D CAD Viewport
              const Positioned.fill(child: CadCanvasViewport()),

              // Floating Top Command Bar
              Positioned(
                top: 12,
                left: isCompact ? 58 : 64,
                right: 16,
                child: const ViewportTopCommandBar(),
              ),

              // Floating Layers Dropdown Menu
              if (state.layersMenuOpen)
                const Positioned(
                  top: 56,
                  right: 16,
                  child: LayersDropdownMenu(),
                ),

              // Left Floating CAD Tool Palette
              const Positioned(
                left: 16,
                top: 16,
                child: LeftCadToolPalette(),
              ),

              // Bottom-Left Origin, Scale & Mode HUD
              const Positioned(
                left: 16,
                bottom: 16,
                child: BottomLeftCoordinateHud(),
              ),

              // Bottom-Right Stress Legend & Zoom Engine
              const Positioned(
                right: 16,
                bottom: 16,
                child: BottomRightControlsHud(),
              ),

              // Collapsed Right Edge Expand Tab (Desktop collapsed or Compact)
              if (isCompact || !state.solverPanelExpanded)
                Positioned(
                  right: 0,
                  top: 180,
                  child: CollapsedInspectorTab(
                    onExpand: isCompact
                        ? onOpenCompactInspector
                        : () => bloc.add(
                              const SolverPanelToggled(expand: true),
                            ),
                  ),
                ),
            ],
          ),
        ),

        // Docked Right Inspector Panel (Desktop & Tablet Landscape)
        if (!isCompact)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            width: state.solverPanelExpanded ? 320 : 0,
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: AppPalette.glassStroke)),
            ),
            clipBehavior: Clip.hardEdge,
            child: state.solverPanelExpanded
                ? InspectorDock(
                    onCollapse: () => bloc.add(
                      const SolverPanelToggled(expand: false),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

/// Creative obsidian-neon CAD blueprint & CNC laser-scan loading state.
class _WorkbenchLoadingView extends StatefulWidget {
  const _WorkbenchLoadingView({this.jobId});
  final String? jobId;

  @override
  State<_WorkbenchLoadingView> createState() => _WorkbenchLoadingViewState();
}

class _WorkbenchLoadingViewState extends State<_WorkbenchLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      color: AppPalette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: BlueprintGridPainter(minorStep: 24, majorStep: 120),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.chromePanel, 0.94),
                  borderRadius: radii.lgBorder,
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.45),
                  ),
                  boxShadow: AppShadows.glow(
                    AppPalette.primaryContainer,
                    28,
                    opacity: 0.22,
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;
                    final stageIdx = (t * 3).floor() % 3;
                    const stages = [
                      'FETCHING JOB GEOMETRY',
                      'PARSING GUILLOTINE TREE',
                      'COMPILING CNC TOOLPATH',
                    ];
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 220,
                          height: 132,
                          child: CustomPaint(
                            painter: _CadLoaderPainter(progress: t),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const StatusDot(
                              tone: StatusTone.cyan,
                              size: 7,
                              pulse: true,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  'SYNCHRONIZING 2D WORKBENCH',
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.jobId != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'JOB ID: ${widget.jobId}',
                            style: type.mono10.copyWith(
                              color: AppPalette.outline,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: const LinearProgressIndicator(
                            minHeight: 4,
                            backgroundColor: AppPalette.chromeInset,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppPalette.primaryContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < stages.length; i++)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: i == stageIdx
                                      ? AppPalette.a(
                                          AppPalette.primaryContainer,
                                          0.16,
                                        )
                                      : AppPalette.chromeInset,
                                  borderRadius: radii.xsBorder,
                                  border: Border.all(
                                    color: i == stageIdx
                                        ? AppPalette.primaryContainer
                                        : AppPalette.glassStroke,
                                  ),
                                ),
                                child: Text(
                                  stages[i],
                                  style: type.mono9.copyWith(
                                    color: i == stageIdx
                                        ? AppPalette.primary
                                        : AppPalette.outline,
                                    fontWeight: i == stageIdx
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CadLoaderPainter extends CustomPainter {
  const _CadLoaderPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final sheetRect = Rect.fromLTWH(16, 12, size.width - 32, size.height - 24);
    // Sheet backdrop
    canvas.drawRect(
      sheetRect,
      Paint()..color = AppPalette.chromePanelDeep,
    );
    canvas.drawRect(
      sheetRect,
      Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Ghost nested panes
    final panePaint = Paint()
      ..color = AppPalette.a(AppPalette.statusAvailable, 0.14)
      ..style = PaintingStyle.fill;
    final paneBorder = Paint()
      ..color = AppPalette.a(AppPalette.statusAvailable, 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final p1 = Rect.fromLTWH(
      sheetRect.left + 8,
      sheetRect.top + 8,
      sheetRect.width * 0.44,
      sheetRect.height * 0.52,
    );
    final p2 = Rect.fromLTWH(
      p1.right + 6,
      sheetRect.top + 8,
      sheetRect.width * 0.36,
      sheetRect.height * 0.52,
    );
    final p3 = Rect.fromLTWH(
      sheetRect.left + 8,
      p1.bottom + 6,
      sheetRect.width * 0.62,
      sheetRect.height * 0.28,
    );
    for (final r in [p1, p2, p3]) {
      canvas.drawRect(r, panePaint);
      canvas.drawRect(r, paneBorder);
    }

    // Sweeping CNC laser scan beam
    final scanX = sheetRect.left + sheetRect.width * progress;
    final beamRect = Rect.fromLTWH(
      math.max(sheetRect.left, scanX - 24),
      sheetRect.top,
      math.min(24.0, scanX - sheetRect.left),
      sheetRect.height,
    );
    if (beamRect.width > 0) {
      canvas.drawRect(
        beamRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              AppPalette.a(AppPalette.primaryContainer, 0.28),
            ],
          ).createShader(beamRect),
      );
    }

    canvas.drawLine(
      Offset(scanX, sheetRect.top - 4),
      Offset(scanX, sheetRect.bottom + 4),
      Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2.0,
    );

    // Pulsing cutting head on scan line
    final headY =
        sheetRect.top + sheetRect.height * (0.5 + 0.35 * math.sin(progress * math.pi * 4));
    canvas.drawCircle(
      Offset(scanX, headY),
      6.0,
      Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      Offset(scanX, headY),
      3.0,
      Paint()..color = AppPalette.primary,
    );
  }

  @override
  bool shouldRepaint(_CadLoaderPainter old) => old.progress != progress;
}
