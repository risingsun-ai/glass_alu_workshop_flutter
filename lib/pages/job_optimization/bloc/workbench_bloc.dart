import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/models/optimization_models.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

import 'workbench_event.dart';
import 'workbench_state.dart';

/// The workbench state machine — a 1:1 port of the source's JS actions,
/// extended with Screen 3.2 `GlassAluApiClient` lifecycle & `AppSnack` feedback.
class WorkbenchBloc extends Bloc<WorkbenchEvent, WorkbenchState> {
  WorkbenchBloc({
    CuttingShopfloorApiService? cuttingApi,
    String? initialJobId,
  })  : _cuttingApi = cuttingApi,
        super(WorkbenchState(jobId: initialJobId)) {
    on<ToolSelected>(_setActiveTool);
    on<SnapToggled>(_toggleSnap);
    on<OrthoToggled>(_toggleOrtho);
    on<KerfBandToggled>(_toggleKerfBandVisibility);
    on<KerfPresetSet>(_setKerfPreset);
    on<GuillotineStageCycled>(_cycleGuillotineStage);
    on<CadModeSet>(_setCadMode);
    on<StressLayerToggled>(_toggleStressShaderLayer);
    on<LayersDropdownToggled>(_toggleLayersDropdown);
    on<LayerToggled>(_toggleLayer);
    on<InspectorTabsSwitched>(_switchInspectorTab);
    on<SolverPanelToggled>(_toggleSolverPanel);
    on<CmmDialogToggled>(_toggleCmmDialog);
    on<SubNavTabSelected>(_selectSubNavTab);
    on<ConstitutiveMaterialChanged>(_changeMaterial);

    on<CadZoomed>(_cadZoom);
    on<CadZoomSliderSet>(_handleZoomSlider);
    on<CadPanned>(_pan);
    on<CadViewReset>(_resetCadView);
    on<BedOriginReset>(_resetToBedOrigin);
    on<CrosshairMoved>(_crosshairMoved);
    on<CrosshairHidden>(_crosshairHidden);

    on<TapePointMoved>(_tapePointMoved);
    on<CaliperClickPlaced>(_caliperClickPlaced);
    on<TapeVisibilityToggled>(_toggleCaliperTape);
    on<MeasureCleared>(_clearMeasure);
    on<DefaultTapeReset>(_resetDefaultTape);

    on<CalloutAdded>(_addCallout);
    on<CalloutRemoved>(_removeCallout);
    on<CalloutsCleared>(_clearCallouts);
    on<CalloutsVisibilityToggled>(_toggleCalloutsVisibility);

    on<PaneSelected>(_selectPane);
    on<OptimizationStarted>(_triggerOptAnimation);
    on<SolverProgressTicked>(_solverTicked);
    on<VolumeChanged>(_volumeChanged);

    on<ExportDxfRequested>(
      (e, emit) => emit(state.copyWith(dialog: WorkbenchDialog.exportDxf)),
    );
    on<FeedHoldRequested>(
      (e, emit) => emit(state.copyWith(
        dialog: WorkbenchDialog.feedHold,
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.warning,
          code: 'feed_hold',
        ),
      )),
    );
    on<StoreDatumRequested>(
      (e, emit) => emit(state.copyWith(
        cmmDialogOpen: false,
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.success,
          code: 'datum_stored',
        ),
      )),
    );
    on<CustomKerfRequested>(
      (e, emit) => emit(state.copyWith(dialog: WorkbenchDialog.customKerf)),
    );
    on<DialogDismissed>(
      (e, emit) => emit(state.copyWith(dialog: WorkbenchDialog.none)),
    );
    on<FeedbackCleared>(
      (e, emit) => emit(state.copyWith(clearFeedback: true)),
    );
    on<FeedbackEmitted>(_onFeedbackEmitted);

    on<JobLoadRequested>(_onJobLoadRequested);
    on<JobOptimizeRequested>(_onJobOptimizeRequested);
    on<JobReserveRequested>(_onJobReserveRequested);
    on<JobReleaseRequested>(_onJobReleaseRequested);
    on<JobCancelRequested>(_onJobCancelRequested);
    on<SheetTabSelected>(_onSheetTabSelected);

    on<CutPlaybackToggled>(_onCutPlaybackToggled);
    on<CutPlaybackTicked>(_onCutPlaybackTicked);
    on<CutStepChanged>(_onCutStepChanged);
    on<CutStageFilterChanged>(_onCutStageFilterChanged);
    on<GuillotineHierarchyHighlighted>(_onGuillotineHierarchyHighlighted);
    on<OffcutSelected>(_onOffcutSelected);

    on<GcodePlaybackToggled>(_onGcodePlaybackToggled);
    on<GcodePlaybackTicked>(_onGcodePlaybackTicked);
    on<GcodeLineSelected>(_onGcodeLineSelected);
    on<GcodePlaybackReset>(_onGcodePlaybackReset);
    on<CanvasBackgroundTapped>(_onCanvasBackgroundTapped);
    on<StageCutsPlayRequested>(_onStageCutsPlayRequested);

    if (initialJobId != null && cuttingApi != null) {
      add(JobLoadRequested(initialJobId));
    }
  }

  final CuttingShopfloorApiService? _cuttingApi;
  Timer? _solverTimer;
  Timer? _cutPlaybackTimer;
  Timer? _gcodePlaybackTimer;

  // ── setActiveTool ─────────────────────────────────────────────────────────
  void _setActiveTool(ToolSelected e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(
      activeTool: e.tool,
      tapeVisible: e.tool == CadTool.measure ? true : state.tapeVisible,
    ));
  }

  // ── toggleSnap ────────────────────────────────────────────────────────────
  void _toggleSnap(SnapToggled e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(snapEnabled: !state.snapEnabled));
  }

  // ── toggleOrtho ───────────────────────────────────────────────────────────
  void _toggleOrtho(OrthoToggled e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(orthoEnabled: !state.orthoEnabled));
  }

  // ── toggleKerfBandVisibility ──────────────────────────────────────────────
  void _toggleKerfBandVisibility(
    KerfBandToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(kerfBandVisible: !state.kerfBandVisible));
  }

  // ── setKerfPreset ─────────────────────────────────────────────────────────
  void _setKerfPreset(KerfPresetSet e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(activeKerfWidth: e.widthMm));
  }

  // ── cycleGuillotineStage (0→1→2→3→0) ─────────────────────────────────────
  void _cycleGuillotineStage(
    GuillotineStageCycled e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(guillotineStage: (state.guillotineStage + 1) % 4));
  }

  // ── setCadMode ────────────────────────────────────────────────────────────
  void _setCadMode(CadModeSet e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(
      activeCadMode: e.mode,
      stressShaderActive: e.mode == CadMode.thermal,
    ));
  }

  // ── toggleStressShaderLayer ───────────────────────────────────────────────
  void _toggleStressShaderLayer(
    StressLayerToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    final next = e.force ?? !state.stressShaderActive;
    emit(state.copyWith(stressShaderActive: next));
  }

  // ── toggleLayersDropdown ──────────────────────────────────────────────────
  void _toggleLayersDropdown(
    LayersDropdownToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(layersMenuOpen: !state.layersMenuOpen));
  }

  // ── toggleLayer ───────────────────────────────────────────────────────────
  void _toggleLayer(LayerToggled e, Emitter<WorkbenchState> emit) {
    switch (e.layer) {
      case CadLayer.suction:
        emit(state.copyWith(layerSuction: e.visible));
      case CadLayer.kerf:
        emit(state.copyWith(kerfBandVisible: e.visible));
      case CadLayer.traverse:
        emit(state.copyWith(layerTraverse: e.visible));
      case CadLayer.remnants:
        emit(state.copyWith(layerRemnants: e.visible));
      case CadLayer.callouts:
        emit(state.copyWith(calloutsVisible: e.visible));
      case CadLayer.stress:
        emit(state.copyWith(stressShaderActive: e.visible));
    }
  }

  void _selectSubNavTab(SubNavTabSelected e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(activeSubNavTab: e.tab));
  }

  void _changeMaterial(
    ConstitutiveMaterialChanged e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(constitutiveMaterial: e.material));
  }

  // ── switchInspectorTab ────────────────────────────────────────────────────
  void _switchInspectorTab(
    InspectorTabsSwitched e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(inspectorTab: e.tab));
  }

  // ── toggleSolverPanel ─────────────────────────────────────────────────────
  void _toggleSolverPanel(SolverPanelToggled e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(solverPanelExpanded: e.expand));
  }

  // ── toggleCmmDialog ───────────────────────────────────────────────────────
  void _toggleCmmDialog(CmmDialogToggled e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(cmmDialogOpen: !state.cmmDialogOpen));
  }

  // ── cadZoom / updateTransform ─────────────────────────────────────────────
  void _cadZoom(CadZoomed e, Emitter<WorkbenchState> emit) {
    final next = (state.cadScale + e.delta).clamp(0.35, 2.5);
    emit(state.copyWith(cadScale: next));
  }

  void _handleZoomSlider(CadZoomSliderSet e, Emitter<WorkbenchState> emit) {
    final next = (e.percent / 100).clamp(0.35, 2.5);
    emit(state.copyWith(cadScale: next));
  }

  void _pan(CadPanned e, Emitter<WorkbenchState> emit) {
    emit(
      state.copyWith(
        cadPanX: state.cadPanX + e.dx,
        cadPanY: state.cadPanY + e.dy,
      ),
    );
  }

  // ── resetCadView / resetToBedOrigin ───────────────────────────────────────
  void _resetCadView(CadViewReset e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(cadScale: 0.68, cadPanX: 10, cadPanY: -20));
  }

  void _resetToBedOrigin(BedOriginReset e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(cadScale: 0.85, cadPanX: 180, cadPanY: 120));
  }

  // ── crosshair HUD ─────────────────────────────────────────────────────────
  void _crosshairMoved(CrosshairMoved e, Emitter<WorkbenchState> emit) {
    emit(
      state.copyWith(hudMmX: e.mmX, hudMmY: e.mmY, crosshairVisible: e.visible),
    );
  }

  void _crosshairHidden(CrosshairHidden e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(crosshairVisible: false));
  }

  // ── tape drag / click-to-place / visibility ───────────────────────────────
  void _tapePointMoved(TapePointMoved e, Emitter<WorkbenchState> emit) {
    final p = TapePoint(mmX: e.mmX, mmY: e.mmY);
    emit(e.isA ? state.copyWith(tapeP1: p) : state.copyWith(tapeP2: p));
  }

  void _caliperClickPlaced(
    CaliperClickPlaced e,
    Emitter<WorkbenchState> emit,
  ) {
    final p = TapePoint(mmX: e.mmX, mmY: e.mmY);
    final isFirstClick = state.measureClickCount % 2 == 0;
    emit(state.copyWith(
      tapeP1: isFirstClick ? p : state.tapeP1,
      tapeP2: p,
      measureClickCount: state.measureClickCount + 1,
      tapeVisible: true,
    ));
  }

  void _toggleCaliperTape(
    TapeVisibilityToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(tapeVisible: e.visible));
  }

  // ── clearMeasure (Esc) ────────────────────────────────────────────────────
  void _clearMeasure(MeasureCleared e, Emitter<WorkbenchState> emit) {
    emit(
      state.copyWith(
        tapeP1: const TapePoint(mmX: 0, mmY: 0),
        tapeP2: const TapePoint(mmX: 0, mmY: 0),
        measureClickCount: 0,
        tapeVisible: false,
      ),
    );
  }

  void _resetDefaultTape(DefaultTapeReset e, Emitter<WorkbenchState> emit) {
    emit(
      state.copyWith(
        tapeP1: const TapePoint(mmX: 1180.0, mmY: 1480.0),
        tapeP2: const TapePoint(mmX: 2000.0, mmY: 1800.0),
        tapeVisible: true,
      ),
    );
  }

  // ── addDimensionCalloutAtPx / removeCallout / clearCallouts ───────────────
  void _addCallout(CalloutAdded e, Emitter<WorkbenchState> emit) {
    const bedMmW = 3210.0, bedMmH = 2250.0, bedPxW = 920.0, bedPxH = 645.0;
    final mmX = ((e.pxX / bedPxW) * bedMmW).round();
    final mmY = ((1 - (e.pxY / bedPxH)) * bedMmH).round();
    final id = 'c${state.calloutIndex}';

    emit(
      state.copyWith(
        callouts: [
          ...state.callouts,
          WorkbenchCallout(
            id: id,
            index: state.calloutIndex,
            pxX: e.pxX,
            pxY: e.pxY,
            mmX: mmX,
            mmY: mmY,
          ),
        ],
        calloutIndex: state.calloutIndex + 1,
      ),
    );
  }

  void _removeCallout(CalloutRemoved e, Emitter<WorkbenchState> emit) {
    emit(
      state.copyWith(
        callouts: state.callouts.where((c) => c.id != e.id).toList(),
      ),
    );
  }

  void _clearCallouts(CalloutsCleared e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(callouts: const []));
  }

  void _toggleCalloutsVisibility(
    CalloutsVisibilityToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(calloutsVisible: !state.calloutsVisible));
  }

  // ── selectPane ────────────────────────────────────────────────────────────
  void _selectPane(PaneSelected e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(selectedPane: e.paneId));
  }

  // ── triggerOptAnimation (110ms tick, +15% / +300 iter) ───────────────────
  void _triggerOptAnimation(
    OptimizationStarted e,
    Emitter<WorkbenchState> emit,
  ) {
    if (state.isJobCompleted) return;
    _solverTimer?.cancel();
    emit(
      state.copyWith(
        solverProgress: 0.10,
        solverIter: 200,
        solverRunning: true,
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.info,
          code: 'optimization_started',
        ),
      ),
    );
    _solverTimer = Timer.periodic(const Duration(milliseconds: 110), (t) {
      if (state.solverProgress >= 1) {
        t.cancel();
        return;
      }
      add(const SolverProgressTicked());
    });
    final jobId = state.jobId;
    if (jobId != null && _cuttingApi != null) {
      add(JobOptimizeRequested(jobId: jobId));
    }
  }

  void _solverTicked(SolverProgressTicked e, Emitter<WorkbenchState> emit) {
    final p = state.solverProgress + 0.15;
    final iter = state.solverIter + 300;
    if (p >= 1) {
      _solverTimer?.cancel();
      emit(
        state.copyWith(
          solverProgress: 1,
          solverIter: 2000,
          solverRunning: false,
          feedback: const WorkbenchFeedback(
            severity: AppSnackSeverity.success,
            code: 'optimization_complete',
          ),
        ),
      );
    } else {
      emit(
        state.copyWith(
          solverProgress: p,
          solverIter: iter > 2000 ? 2000 : iter,
        ),
      );
    }
  }

  // ── volSlider input ───────────────────────────────────────────────────────
  void _volumeChanged(VolumeChanged e, Emitter<WorkbenchState> emit) {
    emit(state.copyWith(volume: e.value));
  }

  void _onFeedbackEmitted(FeedbackEmitted e, Emitter<WorkbenchState> emit) {
    final severity = switch (e.kind) {
      'success' => AppSnackSeverity.success,
      'warning' => AppSnackSeverity.warning,
      'error' => AppSnackSeverity.error,
      'critical' => AppSnackSeverity.critical,
      _ => AppSnackSeverity.info,
    };
    emit(state.copyWith(
      feedback: WorkbenchFeedback(
        severity: severity,
        code: e.kind,
        detail: e.detail,
      ),
    ));
  }

  Future<void> _onJobLoadRequested(
    JobLoadRequested e,
    Emitter<WorkbenchState> emit,
  ) async {
    final api = _cuttingApi;
    if (api == null) return;
    _stopCutPlayback();
    _stopGcodePlayback();
    emit(state.copyWith(isApiBusy: true));
    final sw = Stopwatch()..start();
    try {
      final resp = await api.getCuttingJobById(e.jobId);
      const minDisplay = Duration(milliseconds: 850);
      if (sw.elapsed < minDisplay) {
        await Future<void>.delayed(minDisplay - sw.elapsed);
      }
      final data = resp.data;
      final parsedLayouts = data.layouts
          .map((l) => SheetPlanModel.fromJson(l.toJson()))
          .toList();
      final firstCutCount = parsedLayouts.isNotEmpty
          ? parsedLayouts.first.orderedCutLines.length
          : 0;
      emit(state.copyWith(
        isApiBusy: false,
        jobDetail: {
          'id': data.id,
          'job_number': data.jobNumber,
          'customer_name': data.customerName,
          'material_id': data.materialId,
          'branch_id': data.branchId,
          'sales_order_id': data.salesOrderId,
          'status': data.status,
          'priority': data.priority,
          'total_sheet_cost': data.totalSheetCost,
          'total_reusable_area_m2': data.totalReusableAreaM2,
          'overall_utilization_pct': data.overallUtilizationPct,
          'workshop_config_json': data.workshopConfigJson,
          'layouts': data.layouts.map((l) => l.toJson()).toList(),
          'created_at': data.createdAt,
          'reserved_at': data.reservedAt,
          'released_at': data.releasedAt,
          'completed_at': data.completedAt,
        },
        jobStatus: data.status,
        layouts: parsedLayouts,
        activeSheetIndex: 0,
        visibleCutCount: firstCutCount,
        isCutPlaying: false,
        gcodeLineIndex: 0,
        isGcodePlaying: false,
        clearSelectedPane: parsedLayouts.isNotEmpty,
        clearSelectedOffcut: true,
        clearHighlightedStrip: true,
        clearHighlightedBlock: true,
      ));
    } catch (err) {
      emit(state.copyWith(
        isApiBusy: false,
        feedback: WorkbenchFeedback(
          severity: AppSnackSeverity.error,
          code: 'api_error',
          detail: err.toString(),
        ),
      ));
    }
  }

  Future<void> _onJobOptimizeRequested(
    JobOptimizeRequested e,
    Emitter<WorkbenchState> emit,
  ) async {
    if (state.isJobCompleted) return;
    final api = _cuttingApi;
    if (api == null) return;
    _stopCutPlayback();
    _stopGcodePlayback();
    emit(state.copyWith(isApiBusy: true));
    try {
      final resp = await api.optimizeCuttingJob(
        e.jobId,
        OptimizeJobRequest(mode: e.mode),
      );
      final parsedLayouts = resp.data.layouts
          .map((l) => SheetPlanModel.fromJson(l.toJson()))
          .toList();
      final firstCutCount = parsedLayouts.isNotEmpty
          ? parsedLayouts.first.orderedCutLines.length
          : 0;
      emit(state.copyWith(
        isApiBusy: false,
        optimizeResult: resp.data,
        layouts: parsedLayouts,
        activeSheetIndex: 0,
        visibleCutCount: firstCutCount,
        isCutPlaying: false,
        gcodeLineIndex: 0,
        isGcodePlaying: false,
        clearSelectedPane: parsedLayouts.isNotEmpty,
        clearSelectedOffcut: true,
        clearHighlightedStrip: true,
        clearHighlightedBlock: true,
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.success,
          code: 'optimization_complete',
        ),
      ));
    } catch (err) {
      emit(state.copyWith(
        isApiBusy: false,
        feedback: WorkbenchFeedback(
          severity: AppSnackSeverity.error,
          code: 'api_error',
          detail: err.toString(),
        ),
      ));
    }
  }

  Future<void> _onJobReserveRequested(
    JobReserveRequested e,
    Emitter<WorkbenchState> emit,
  ) async {
    final api = _cuttingApi;
    final layouts = state.optimizeResult?.layouts;
    if (api == null || layouts == null) return;
    emit(state.copyWith(isApiBusy: true));
    try {
      await api.reserveCuttingJob(
        e.jobId,
        ReserveJobRequest(approvedLayouts: layouts),
      );
      emit(state.copyWith(
        isApiBusy: false,
        jobStatus: 'RESERVED',
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.success,
          code: 'stock_reserved',
        ),
      ));
    } catch (err) {
      emit(state.copyWith(
        isApiBusy: false,
        feedback: WorkbenchFeedback(
          severity: AppSnackSeverity.error,
          code: 'api_error',
          detail: err.toString(),
        ),
      ));
    }
  }

  Future<void> _onJobReleaseRequested(
    JobReleaseRequested e,
    Emitter<WorkbenchState> emit,
  ) async {
    final api = _cuttingApi;
    final layouts = state.optimizeResult?.layouts;
    if (api == null || layouts == null) return;
    emit(state.copyWith(isApiBusy: true));
    try {
      final resp = await api.releaseCuttingJob(
        e.jobId,
        ReleaseJobRequest(approvedLayouts: layouts),
      );
      final rel = resp.data;
      emit(state.copyWith(
        isApiBusy: false,
        jobStatus: 'RELEASED',
        releaseResult: {
          'job_id': rel.jobId,
          'status': rel.status,
          'consumed_sheet_count': rel.consumedSheetCount,
          'generated_piece_barcodes': rel.generatedPieceBarcodes,
          'registered_remnants': rel.registeredRemnants
              .map((r) => {
                    'remnant_id': r.remnantId,
                    'qr_code': r.qrCode,
                    'width_mm': r.widthMm,
                    'height_mm': r.heightMm,
                    'valuation_cost': r.valuationCost,
                    'parent_layout_seq': r.parentLayoutSeq,
                  })
              .toList(),
        },
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.success,
          code: 'job_released',
        ),
      ));
    } catch (err) {
      emit(state.copyWith(
        isApiBusy: false,
        feedback: WorkbenchFeedback(
          severity: AppSnackSeverity.error,
          code: 'api_error',
          detail: err.toString(),
        ),
      ));
    }
  }

  Future<void> _onJobCancelRequested(
    JobCancelRequested e,
    Emitter<WorkbenchState> emit,
  ) async {
    final api = _cuttingApi;
    if (api == null) return;
    emit(state.copyWith(isApiBusy: true, clearCancelConflict: true));
    try {
      await api.cancelCuttingJob(
        e.jobId,
        CancelJobRequest(
          reason: e.reason,
          forceOverride: e.forceOverride,
        ),
      );
      emit(state.copyWith(
        isApiBusy: false,
        jobStatus: 'CANCELLED',
        feedback: const WorkbenchFeedback(
          severity: AppSnackSeverity.warning,
          code: 'job_cancelled',
          detail: 'Cutting job cancelled and stock reservations released.',
        ),
      ));
    } catch (err) {
      if (err is ApiException &&
          err.code == AppErrorCode.conflict &&
          !e.forceOverride) {
        emit(state.copyWith(
          isApiBusy: false,
          cancelConflictMessage: err.message,
        ));
        return;
      }
      emit(state.copyWith(
        isApiBusy: false,
        feedback: WorkbenchFeedback(
          severity: AppSnackSeverity.error,
          code: 'api_error',
          detail: err.toString(),
        ),
      ));
    }
  }

  void _onSheetTabSelected(
    SheetTabSelected e,
    Emitter<WorkbenchState> emit,
  ) {
    if (e.index < 0 || e.index >= state.layouts.length) return;
    _stopCutPlayback();
    _stopGcodePlayback();
    final sheet = state.layouts[e.index];
    emit(state.copyWith(
      activeSheetIndex: e.index,
      visibleCutCount: sheet.orderedCutLines.length,
      isCutPlaying: false,
      gcodeLineIndex: 0,
      isGcodePlaying: false,
      clearSelectedPane: true,
      clearSelectedOffcut: true,
      clearHighlightedStrip: true,
      clearHighlightedBlock: true,
    ));
  }

  void _stopCutPlayback() {
    _cutPlaybackTimer?.cancel();
    _cutPlaybackTimer = null;
  }

  void _stopGcodePlayback() {
    _gcodePlaybackTimer?.cancel();
    _gcodePlaybackTimer = null;
  }

  void _onCutPlaybackToggled(
    CutPlaybackToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    final sheet = state.activeSheet;
    if (sheet == null) return;
    final totalCuts = sheet.orderedCutLines.length;
    if (totalCuts == 0) return;

    if (state.isCutPlaying) {
      _stopCutPlayback();
      emit(state.copyWith(isCutPlaying: false));
      return;
    }

    final startCount =
        (state.visibleCutCount <= 0 || state.visibleCutCount >= totalCuts)
            ? 1
            : state.visibleCutCount;
    emit(state.copyWith(isCutPlaying: true, visibleCutCount: startCount));
    _cutPlaybackTimer = Timer.periodic(const Duration(milliseconds: 650), (_) {
      add(const CutPlaybackTicked());
    });
  }

  void _onCutPlaybackTicked(
    CutPlaybackTicked e,
    Emitter<WorkbenchState> emit,
  ) {
    final sheet = state.activeSheet;
    if (sheet == null || !state.isCutPlaying) {
      _stopCutPlayback();
      return;
    }
    final total = sheet.orderedCutLines.length;
    if (state.visibleCutCount >= total) {
      _stopCutPlayback();
      emit(state.copyWith(isCutPlaying: false));
    } else {
      emit(state.copyWith(visibleCutCount: state.visibleCutCount + 1));
    }
  }

  void _onCutStepChanged(
    CutStepChanged e,
    Emitter<WorkbenchState> emit,
  ) {
    final sheet = state.activeSheet;
    if (sheet == null) return;
    _stopCutPlayback();
    final clamped = e.count.clamp(0, sheet.orderedCutLines.length);
    emit(state.copyWith(visibleCutCount: clamped, isCutPlaying: false));
  }

  void _onCutStageFilterChanged(
    CutStageFilterChanged e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(
      cutStageFilter: e.stage,
      clearCutStageFilter: e.stage == null,
    ));
  }

  void _onGuillotineHierarchyHighlighted(
    GuillotineHierarchyHighlighted e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(
      highlightedStripIdx: e.stripIdx,
      clearHighlightedStrip: e.stripIdx == null,
      highlightedBlockIdx: e.blockIdx,
      clearHighlightedBlock: e.blockIdx == null,
    ));
  }

  void _onOffcutSelected(
    OffcutSelected e,
    Emitter<WorkbenchState> emit,
  ) {
    emit(state.copyWith(
      selectedOffcut: e.offcut,
      clearSelectedOffcut: e.offcut == null,
      clearSelectedPane: e.offcut != null,
    ));
  }

  void _onGcodePlaybackToggled(
    GcodePlaybackToggled e,
    Emitter<WorkbenchState> emit,
  ) {
    final lines = state.activeGcodeLines;
    if (lines.isEmpty) return;

    if (state.isGcodePlaying) {
      _stopGcodePlayback();
      emit(state.copyWith(isGcodePlaying: false));
      return;
    }

    final startIdx = state.gcodeLineIndex >= lines.length - 1 ? 0 : state.gcodeLineIndex;
    emit(state.copyWith(isGcodePlaying: true, gcodeLineIndex: startIdx));
    _gcodePlaybackTimer = Timer.periodic(const Duration(milliseconds: 850), (_) {
      add(const GcodePlaybackTicked());
    });
  }

  void _onGcodePlaybackTicked(
    GcodePlaybackTicked e,
    Emitter<WorkbenchState> emit,
  ) {
    final lines = state.activeGcodeLines;
    if (lines.isEmpty || !state.isGcodePlaying) {
      _stopGcodePlayback();
      return;
    }
    if (state.gcodeLineIndex >= lines.length - 1) {
      _stopGcodePlayback();
      emit(state.copyWith(isGcodePlaying: false));
    } else {
      emit(state.copyWith(gcodeLineIndex: state.gcodeLineIndex + 1));
    }
  }

  void _onGcodeLineSelected(
    GcodeLineSelected e,
    Emitter<WorkbenchState> emit,
  ) {
    final lines = state.activeGcodeLines;
    if (lines.isEmpty) return;
    _stopGcodePlayback();
    final clamped = e.index.clamp(0, lines.length - 1);
    emit(state.copyWith(gcodeLineIndex: clamped, isGcodePlaying: false));
  }

  void _onGcodePlaybackReset(
    GcodePlaybackReset e,
    Emitter<WorkbenchState> emit,
  ) {
    _stopGcodePlayback();
    emit(state.copyWith(gcodeLineIndex: 0, isGcodePlaying: false));
  }

  void _onCanvasBackgroundTapped(
    CanvasBackgroundTapped e,
    Emitter<WorkbenchState> emit,
  ) {
    _stopCutPlayback();
    emit(state.copyWith(
      clearSelectedPane: true,
      clearSelectedOffcut: true,
      clearHighlightedStrip: true,
      clearHighlightedBlock: true,
      isCutPlaying: false,
      visibleCutCount: 0,
      inspectorTab: InspectorTabs.telemetry,
    ));
  }

  void _onStageCutsPlayRequested(
    StageCutsPlayRequested e,
    Emitter<WorkbenchState> emit,
  ) {
    final sheet = state.activeSheet;
    if (sheet == null) {
      emit(state.copyWith(guillotineStage: e.stage.order));
      return;
    }
    if (state.cutStageFilter == e.stage && state.visibleCutCount > 0) {
      _stopCutPlayback();
      emit(state.copyWith(
        isCutPlaying: false,
        visibleCutCount: 0,
        guillotineStage: 0,
        clearCutStageFilter: true,
      ));
      return;
    }
    _stopCutPlayback();
    final total = sheet.orderedCutLines.length;
    if (total == 0) return;
    emit(state.copyWith(
      cutStageFilter: e.stage,
      guillotineStage: e.stage.order,
      visibleCutCount: total,
      isCutPlaying: true,
    ));
  }

  @override
  Future<void> close() {
    _solverTimer?.cancel();
    _cutPlaybackTimer?.cancel();
    _gcodePlaybackTimer?.cancel();
    return super.close();
  }
}
