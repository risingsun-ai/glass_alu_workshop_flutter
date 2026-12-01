import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart'
    show OptimizeJobResponse;
import 'package:glass_alu_workshop_flutter/models/optimization_models.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/gcode_parser.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

import '../bloc/workbench_event.dart';

/// A pinned dimension callout (JS `addDimensionCalloutAtPx`).
class WorkbenchCallout extends Equatable {
  const WorkbenchCallout({
    required this.id,
    required this.index,
    required this.pxX,
    required this.pxY,
    required this.mmX,
    required this.mmY,
  });

  final String id;
  final int index;
  final double pxX;
  final double pxY;
  final int mmX;
  final int mmY;

  @override
  List<Object?> get props => [id, index, pxX, pxY, mmX, mmY];
}

/// A draggable tape endpoint in mm (JS `tapeP1` / `tapeP2`).
class TapePoint extends Equatable {
  const TapePoint({required this.mmX, required this.mmY});

  final double mmX;
  final double mmY;

  @override
  List<Object?> get props => [mmX, mmY];
}

/// Which styled dialog is open (replaces the source's alert()/prompt()).
enum WorkbenchDialog { none, exportDxf, feedHold, storeDatum, customKerf }

/// One-shot feedback event consumed by `BlocListener` → `AppSnack`.
class WorkbenchFeedback extends Equatable {
  const WorkbenchFeedback({
    required this.severity,
    required this.code,
    this.detail,
  });

  final AppSnackSeverity severity;
  final String code;
  final String? detail;

  @override
  List<Object?> get props => [severity, code, detail];
}

/// Immutable workbench state — every mutable variable from the source's
/// JS, with the source's initial-state inconsistencies *fixed*:
///   • badges now agree with their flags (SNAP: ON / ORTHO: ON / BAND: ON)
///   • kerf band visible matches `BAND: ON`
///   • HUD crosshair seeded to the tape midpoint instead of stale 0,0
class WorkbenchState extends Equatable {
  const WorkbenchState({
    // transform
    this.cadScale = 0.68,
    this.cadPanX = 10,
    this.cadPanY = -20,
    // tools & toggles (default Select tool)
    this.activeTool = CadTool.select,
    this.snapEnabled = true,
    this.orthoEnabled = true,
    this.kerfBandVisible = true,
    this.stressShaderActive = false,
    this.calloutsVisible = true,
    this.activeCadMode = CadMode.vector,
    this.guillotineStage = 0,
    this.activeKerfWidth = 1.8,
    this.volume = 45,
    // panels & tabs
    this.solverPanelExpanded = true,
    this.inspectorTab = InspectorTabs.telemetry,
    this.layersMenuOpen = false,
    this.cmmDialogOpen = false,
    this.tapeVisible = false,
    // layers
    this.layerSuction = true,
    this.layerTraverse = true,
    this.layerRemnants = true,
    // sub-nav & material
    this.activeSubNavTab = SubNavTab.cadViewport,
    this.constitutiveMaterial =
        '6mm Clear Float (E=70 GPa, ν=0.22, ρ=2500 kg/m³)',
    // tape (empty until an actual measurement is started)
    this.tapeP1 = const TapePoint(mmX: 0.0, mmY: 0.0),
    this.tapeP2 = const TapePoint(mmX: 0.0, mmY: 0.0),
    this.measureClickCount = 0,
    // callouts
    this.callouts = const [],
    this.calloutIndex = 4,
    // panes
    this.selectedPane = 'PANE_A1',
    // crosshair HUD (fixed: seeded to tape midpoint, not stale 0,0)
    this.hudMmX = 1590.0,
    this.hudMmY = 1640.0,
    this.crosshairVisible = true,
    // solver
    this.solverProgress = 0.10,
    this.solverIter = 200,
    this.solverRunning = false,
    // dialogs & feedback
    this.dialog = WorkbenchDialog.none,
    this.feedback,
    // API lifecycle (Screen 3.2)
    this.jobId,
    this.jobStatus = 'DRAFT',
    this.jobDetail,
    this.optimizeResult,
    this.releaseResult,
    this.cancelConflictMessage,
    this.activeSheetIndex = 0,
    this.isApiBusy = false,
    // Live layouts & playback
    this.layouts = const [],
    this.visibleCutCount = 0,
    this.isCutPlaying = false,
    this.cutStageFilter,
    this.highlightedStripIdx,
    this.highlightedBlockIdx,
    this.selectedOffcut,
    this.gcodeLineIndex = 0,
    this.isGcodePlaying = false,
  });

  // ── Viewport transform ────────────────────────────────────────────────────
  final double cadScale;
  final double cadPanX;
  final double cadPanY;

  // ── Tools & toggles ───────────────────────────────────────────────────────
  final CadTool activeTool;
  final bool snapEnabled;
  final bool orthoEnabled;
  final bool kerfBandVisible;
  final bool stressShaderActive;
  final bool calloutsVisible;
  final CadMode activeCadMode;
  final int guillotineStage; // 0=None, 1=Rip, 2=Cross, 3=Sub
  final double activeKerfWidth;
  final double volume; // volSlider 10..80

  // ── Panels & tabs ─────────────────────────────────────────────────────────
  final bool solverPanelExpanded;
  final InspectorTabs inspectorTab;
  final bool layersMenuOpen;
  final bool cmmDialogOpen;
  final bool tapeVisible;

  // ── Layers dropdown ───────────────────────────────────────────────────────
  final bool layerSuction;
  final bool layerTraverse; // kerf layer follows kerfBandVisible
  final bool layerRemnants;

  // ── Sub-nav & Material ────────────────────────────────────────────────────
  final SubNavTab activeSubNavTab;
  final String constitutiveMaterial;
  final int measureClickCount;

  // ── Measure tape ──────────────────────────────────────────────────────────
  final TapePoint tapeP1;
  final TapePoint tapeP2;

  // ── Callouts ──────────────────────────────────────────────────────────────
  final List<WorkbenchCallout> callouts;
  final int calloutIndex;

  // ── Panes ─────────────────────────────────────────────────────────────────
  final String selectedPane;

  // ── Crosshair HUD ─────────────────────────────────────────────────────────
  final double hudMmX;
  final double hudMmY;
  final bool crosshairVisible;

  // ── Solver ────────────────────────────────────────────────────────────────
  final double solverProgress; // 0..1
  final int solverIter;
  final bool solverRunning;

  // ── Dialogs & Feedback ────────────────────────────────────────────────────
  final WorkbenchDialog dialog;
  final WorkbenchFeedback? feedback;

  // ── API Lifecycle (Screen 3.2) ────────────────────────────────────────────
  final String? jobId;
  final String jobStatus;
  final Map<String, dynamic>? jobDetail;
  final OptimizeJobResponse? optimizeResult;
  final Map<String, dynamic>? releaseResult;
  final String? cancelConflictMessage;
  final int activeSheetIndex;
  final bool isApiBusy;

  // ── Live Layouts & Replayable Playback ────────────────────────────────────
  final List<SheetPlanModel> layouts;
  final int visibleCutCount;
  final bool isCutPlaying;
  final CutStage? cutStageFilter;
  final int? highlightedStripIdx;
  final int? highlightedBlockIdx;
  final ReusableOffcutModel? selectedOffcut;
  final int gcodeLineIndex;
  final bool isGcodePlaying;

  /// Active sheet plan for [activeSheetIndex], or null in offline demo mode.
  SheetPlanModel? get activeSheet =>
      (activeSheetIndex >= 0 && activeSheetIndex < layouts.length)
          ? layouts[activeSheetIndex]
          : null;

  /// Whether the loaded job is already completed (disables re-optimization).
  bool get isJobCompleted => jobStatus.toUpperCase() == 'COMPLETED';

  /// Whether optimization actions are permitted.
  bool get canOptimize => !isJobCompleted && !isApiBusy;

  /// Parsed G-code lines for the active sheet, if any.
  List<ParsedGcodeLine> get activeGcodeLines =>
      activeSheet != null ? parseCncGcode(activeSheet!.cncGcode) : const [];

  // ── Derived getters (mirroring JS DOM text sync) ─────────────────────────

  /// `SNAP: ON/OFF` badge text — agrees with [snapEnabled].
  String get snapBadgeText => snapEnabled ? 'SNAP: ON' : 'SNAP: OFF';

  /// `ORTHO: ON/OFF` badge text — agrees with [orthoEnabled].
  String get orthoBadgeText => orthoEnabled ? 'ORTHO: ON' : 'ORTHO: OFF';

  /// `BAND: ON/OFF` — agrees with [kerfBandVisible].
  String get bandText => kerfBandVisible ? 'BAND: ON' : 'BAND: OFF';

  /// `OSNAP: ON/OFF` HUD badge.
  String get osnapHudText => snapEnabled ? 'OSNAP: ON' : 'OSNAP: OFF';

  /// Zoom percentage string for HUD / meta / scale pill.
  String get scalePercent => '${(cadScale * 100).round()}%';

  /// Kerf label in the top bar (`topKerfLabel`).
  String get kerfLabel => activeKerfWidth.toStringAsFixed(1);

  /// Solver progress as a percent string.
  String get solverProgressPercent => '${(solverProgress * 100).round()}%';

  /// `Iter: N / 2,000` label (thousands-separated, matching the source).
  String get solverIterLabel =>
      'Iter: ${_grouped(solverIter.clamp(0, 2000))} / 2,000';

  /// Formats an integer with `,` thousands separators (e.g. 2000 → 2,000).
  static String _grouped(int n) {
    final s = '$n';
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  /// Tape measurements (mm) — port of `renderTapeTape` math.
  double get tapeDx => tapeP2.mmX - tapeP1.mmX;
  double get tapeDy => tapeP2.mmY - tapeP1.mmY;
  double get tapeDistance => math.sqrt(tapeDx * tapeDx + tapeDy * tapeDy);

  /// Net clearance after kerf subtraction (`max(0, ΔL - kerf)`).
  double get netClearanceMm => math.max(0, tapeDistance - activeKerfWidth);

  /// Count of currently visible layers in the Layers dropdown (0..6).
  int get activeLayersCount =>
      (layerSuction ? 1 : 0) +
      (kerfBandVisible ? 1 : 0) +
      (layerTraverse ? 1 : 0) +
      (layerRemnants ? 1 : 0) +
      (calloutsVisible ? 1 : 0) +
      (stressShaderActive ? 1 : 0);

  /// Angle in degrees, 0..360 (per source: atan2(dy, dx)).
  double get tapeAngle {
    var deg = math.atan2(tapeDy, tapeDx) * 180 / math.pi;
    if (deg < 0) deg += 360;
    return deg;
  }

  // ── copyWith ──────────────────────────────────────────────────────────────
  WorkbenchState copyWith({
    double? cadScale,
    double? cadPanX,
    double? cadPanY,
    CadTool? activeTool,
    bool? snapEnabled,
    bool? orthoEnabled,
    bool? kerfBandVisible,
    bool? stressShaderActive,
    bool? calloutsVisible,
    CadMode? activeCadMode,
    int? guillotineStage,
    double? activeKerfWidth,
    double? volume,
    bool? solverPanelExpanded,
    InspectorTabs? inspectorTab,
    bool? layersMenuOpen,
    bool? cmmDialogOpen,
    bool? tapeVisible,
    bool? layerSuction,
    bool? layerTraverse,
    bool? layerRemnants,
    SubNavTab? activeSubNavTab,
    String? constitutiveMaterial,
    TapePoint? tapeP1,
    TapePoint? tapeP2,
    int? measureClickCount,
    List<WorkbenchCallout>? callouts,
    int? calloutIndex,
    String? selectedPane,
    double? hudMmX,
    double? hudMmY,
    bool? crosshairVisible,
    double? solverProgress,
    int? solverIter,
    bool? solverRunning,
    WorkbenchDialog? dialog,
    WorkbenchFeedback? feedback,
    bool clearFeedback = false,
    String? jobId,
    String? jobStatus,
    Map<String, dynamic>? jobDetail,
    OptimizeJobResponse? optimizeResult,
    Map<String, dynamic>? releaseResult,
    String? cancelConflictMessage,
    bool clearCancelConflict = false,
    int? activeSheetIndex,
    bool? isApiBusy,
    List<SheetPlanModel>? layouts,
    int? visibleCutCount,
    bool? isCutPlaying,
    CutStage? cutStageFilter,
    bool clearCutStageFilter = false,
    int? highlightedStripIdx,
    bool clearHighlightedStrip = false,
    int? highlightedBlockIdx,
    bool clearHighlightedBlock = false,
    ReusableOffcutModel? selectedOffcut,
    bool clearSelectedOffcut = false,
    bool clearSelectedPane = false,
    int? gcodeLineIndex,
    bool? isGcodePlaying,
  }) {
    return WorkbenchState(
      cadScale: cadScale ?? this.cadScale,
      cadPanX: cadPanX ?? this.cadPanX,
      cadPanY: cadPanY ?? this.cadPanY,
      activeTool: activeTool ?? this.activeTool,
      snapEnabled: snapEnabled ?? this.snapEnabled,
      orthoEnabled: orthoEnabled ?? this.orthoEnabled,
      kerfBandVisible: kerfBandVisible ?? this.kerfBandVisible,
      stressShaderActive: stressShaderActive ?? this.stressShaderActive,
      calloutsVisible: calloutsVisible ?? this.calloutsVisible,
      activeCadMode: activeCadMode ?? this.activeCadMode,
      guillotineStage: guillotineStage ?? this.guillotineStage,
      activeKerfWidth: activeKerfWidth ?? this.activeKerfWidth,
      volume: volume ?? this.volume,
      solverPanelExpanded: solverPanelExpanded ?? this.solverPanelExpanded,
      inspectorTab: inspectorTab ?? this.inspectorTab,
      layersMenuOpen: layersMenuOpen ?? this.layersMenuOpen,
      cmmDialogOpen: cmmDialogOpen ?? this.cmmDialogOpen,
      tapeVisible: tapeVisible ?? this.tapeVisible,
      layerSuction: layerSuction ?? this.layerSuction,
      layerTraverse: layerTraverse ?? this.layerTraverse,
      layerRemnants: layerRemnants ?? this.layerRemnants,
      activeSubNavTab: activeSubNavTab ?? this.activeSubNavTab,
      constitutiveMaterial: constitutiveMaterial ?? this.constitutiveMaterial,
      tapeP1: tapeP1 ?? this.tapeP1,
      tapeP2: tapeP2 ?? this.tapeP2,
      measureClickCount: measureClickCount ?? this.measureClickCount,
      callouts: callouts ?? this.callouts,
      calloutIndex: calloutIndex ?? this.calloutIndex,
      selectedPane: clearSelectedPane ? '' : (selectedPane ?? this.selectedPane),
      hudMmX: hudMmX ?? this.hudMmX,
      hudMmY: hudMmY ?? this.hudMmY,
      crosshairVisible: crosshairVisible ?? this.crosshairVisible,
      solverProgress: solverProgress ?? this.solverProgress,
      solverIter: solverIter ?? this.solverIter,
      solverRunning: solverRunning ?? this.solverRunning,
      dialog: dialog ?? this.dialog,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
      jobId: jobId ?? this.jobId,
      jobStatus: jobStatus ?? this.jobStatus,
      jobDetail: jobDetail ?? this.jobDetail,
      optimizeResult: optimizeResult ?? this.optimizeResult,
      releaseResult: releaseResult ?? this.releaseResult,
      cancelConflictMessage: clearCancelConflict
          ? null
          : (cancelConflictMessage ?? this.cancelConflictMessage),
      activeSheetIndex: activeSheetIndex ?? this.activeSheetIndex,
      isApiBusy: isApiBusy ?? this.isApiBusy,
      layouts: layouts ?? this.layouts,
      visibleCutCount: visibleCutCount ?? this.visibleCutCount,
      isCutPlaying: isCutPlaying ?? this.isCutPlaying,
      cutStageFilter: clearCutStageFilter
          ? null
          : (cutStageFilter ?? this.cutStageFilter),
      highlightedStripIdx: clearHighlightedStrip
          ? null
          : (highlightedStripIdx ?? this.highlightedStripIdx),
      highlightedBlockIdx: clearHighlightedBlock
          ? null
          : (highlightedBlockIdx ?? this.highlightedBlockIdx),
      selectedOffcut: clearSelectedOffcut
          ? null
          : (selectedOffcut ?? this.selectedOffcut),
      gcodeLineIndex: gcodeLineIndex ?? this.gcodeLineIndex,
      isGcodePlaying: isGcodePlaying ?? this.isGcodePlaying,
    );
  }

  @override
  List<Object?> get props => [
    cadScale,
    cadPanX,
    cadPanY,
    activeTool,
    snapEnabled,
    orthoEnabled,
    kerfBandVisible,
    stressShaderActive,
    calloutsVisible,
    activeCadMode,
    guillotineStage,
    activeKerfWidth,
    volume,
    solverPanelExpanded,
    inspectorTab,
    layersMenuOpen,
    cmmDialogOpen,
    tapeVisible,
    layerSuction,
    layerTraverse,
    layerRemnants,
    activeSubNavTab,
    constitutiveMaterial,
    tapeP1,
    tapeP2,
    measureClickCount,
    callouts,
    calloutIndex,
    selectedPane,
    hudMmX,
    hudMmY,
    crosshairVisible,
    solverProgress,
    solverIter,
    solverRunning,
    dialog,
    feedback,
    jobId,
    jobStatus,
    jobDetail,
    optimizeResult,
    releaseResult,
    cancelConflictMessage,
    activeSheetIndex,
    isApiBusy,
    layouts,
    visibleCutCount,
    isCutPlaying,
    cutStageFilter,
    highlightedStripIdx,
    highlightedBlockIdx,
    selectedOffcut,
    gcodeLineIndex,
    isGcodePlaying,
  ];
}
