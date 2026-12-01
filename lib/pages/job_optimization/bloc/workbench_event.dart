import 'package:equatable/equatable.dart';
import 'package:glass_alu_workshop_flutter/models/optimization_models.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart' show CadMode;

/// Which tool is armed in the left palette (JS `setActiveTool`).
enum CadTool { select, pan, measure }

/// Inspector tabs (JS `switchInspectorTab`).
enum InspectorTabs { telemetry, guillotine, panes, solver }

/// CAD layer keys (JS `toggleLayer`).
enum CadLayer { suction, kerf, traverse, remnants, callouts, stress }

/// Secondary sub-header navigation tabs.
enum SubNavTab { cadViewport, boundaryConditions, topologyMesh, gcodeTrace }

/// Every event the workbench can receive — 1:1 with the source's JS
/// actions + keyboard shortcuts (V/H/M/K/C/F/S/O/P/Shift/Esc/Home).
sealed class WorkbenchEvent extends Equatable {
  const WorkbenchEvent();

  @override
  List<Object?> get props => [];
}

// ── Tools & toggles ──────────────────────────────────────────────────────────

class ToolSelected extends WorkbenchEvent {
  const ToolSelected(this.tool);
  final CadTool tool;
  @override
  List<Object?> get props => [tool];
}

class SnapToggled extends WorkbenchEvent {
  const SnapToggled();
}

class OrthoToggled extends WorkbenchEvent {
  const OrthoToggled();
}

class KerfBandToggled extends WorkbenchEvent {
  const KerfBandToggled();
}

class KerfPresetSet extends WorkbenchEvent {
  const KerfPresetSet(this.widthMm);
  final double widthMm;
  @override
  List<Object?> get props => [widthMm];
}

class GuillotineStageCycled extends WorkbenchEvent {
  const GuillotineStageCycled();
}

class CadModeSet extends WorkbenchEvent {
  const CadModeSet(this.mode);
  final CadMode mode;
  @override
  List<Object?> get props => [mode];
}

class StressLayerToggled extends WorkbenchEvent {
  const StressLayerToggled([this.force]);
  final bool? force;
  @override
  List<Object?> get props => [force];
}

class LayersDropdownToggled extends WorkbenchEvent {
  const LayersDropdownToggled();
}

class LayerToggled extends WorkbenchEvent {
  const LayerToggled(this.layer, {required this.visible});
  final CadLayer layer;
  final bool visible;
  @override
  List<Object?> get props => [layer, visible];
}

class InspectorTabsSwitched extends WorkbenchEvent {
  const InspectorTabsSwitched(this.tab);
  final InspectorTabs tab;
  @override
  List<Object?> get props => [tab];
}

class SolverPanelToggled extends WorkbenchEvent {
  const SolverPanelToggled({required this.expand});
  final bool expand;
  @override
  List<Object?> get props => [expand];
}

class CmmDialogToggled extends WorkbenchEvent {
  const CmmDialogToggled();
}

// ── Viewport transform (pan/zoom engine) ────────────────────────────────────

class CadZoomed extends WorkbenchEvent {
  const CadZoomed(this.delta);
  final double delta;
  @override
  List<Object?> get props => [delta];
}

class CadZoomSliderSet extends WorkbenchEvent {
  const CadZoomSliderSet(this.percent);
  final double percent;
  @override
  List<Object?> get props => [percent];
}

class CadPanned extends WorkbenchEvent {
  const CadPanned(this.dx, this.dy);
  final double dx;
  final double dy;
  @override
  List<Object?> get props => [dx, dy];
}

class CadViewReset extends WorkbenchEvent {
  const CadViewReset();
}

class BedOriginReset extends WorkbenchEvent {
  const BedOriginReset();
}

class CrosshairMoved extends WorkbenchEvent {
  const CrosshairMoved({
    required this.mmX,
    required this.mmY,
    this.visible = true,
  });
  final double mmX;
  final double mmY;
  final bool visible;
  @override
  List<Object?> get props => [mmX, mmY, visible];
}

class CrosshairHidden extends WorkbenchEvent {
  const CrosshairHidden();
}

// ── Measure tape (caliper) ──────────────────────────────────────────────────

class TapePointMoved extends WorkbenchEvent {
  const TapePointMoved({
    required this.isA,
    required this.mmX,
    required this.mmY,
  });
  final bool isA;
  final double mmX;
  final double mmY;
  @override
  List<Object?> get props => [isA, mmX, mmY];
}

class TapeVisibilityToggled extends WorkbenchEvent {
  const TapeVisibilityToggled({required this.visible});
  final bool visible;
  @override
  List<Object?> get props => [visible];
}

class MeasureCleared extends WorkbenchEvent {
  const MeasureCleared();
}

class DefaultTapeReset extends WorkbenchEvent {
  const DefaultTapeReset();
}

// ── Callouts ────────────────────────────────────────────────────────────────

class CalloutAdded extends WorkbenchEvent {
  const CalloutAdded({required this.pxX, required this.pxY});
  final double pxX;
  final double pxY;
  @override
  List<Object?> get props => [pxX, pxY];
}

class CalloutRemoved extends WorkbenchEvent {
  const CalloutRemoved(this.id);
  final String id;
  @override
  List<Object?> get props => [id];
}

class CalloutsCleared extends WorkbenchEvent {
  const CalloutsCleared();
}

class CalloutsVisibilityToggled extends WorkbenchEvent {
  const CalloutsVisibilityToggled();
}

// ── Panes / solver ──────────────────────────────────────────────────────────

class PaneSelected extends WorkbenchEvent {
  const PaneSelected(this.paneId);
  final String paneId;
  @override
  List<Object?> get props => [paneId];
}

class OptimizationStarted extends WorkbenchEvent {
  const OptimizationStarted();
}

class SolverProgressTicked extends WorkbenchEvent {
  const SolverProgressTicked();
}

class VolumeChanged extends WorkbenchEvent {
  const VolumeChanged(this.value);
  final double value;
  @override
  List<Object?> get props => [value];
}

// ── Dialogs (alert/prompt replacements) ─────────────────────────────────────

class ExportDxfRequested extends WorkbenchEvent {
  const ExportDxfRequested();
}

class FeedHoldRequested extends WorkbenchEvent {
  const FeedHoldRequested();
}

class StoreDatumRequested extends WorkbenchEvent {
  const StoreDatumRequested();
}

class CustomKerfRequested extends WorkbenchEvent {
  const CustomKerfRequested();
}

class DialogDismissed extends WorkbenchEvent {
  const DialogDismissed();
}

class SubNavTabSelected extends WorkbenchEvent {
  const SubNavTabSelected(this.tab);
  final SubNavTab tab;
  @override
  List<Object?> get props => [tab];
}

class ConstitutiveMaterialChanged extends WorkbenchEvent {
  const ConstitutiveMaterialChanged(this.material);
  final String material;
  @override
  List<Object?> get props => [material];
}

class CaliperClickPlaced extends WorkbenchEvent {
  const CaliperClickPlaced({required this.mmX, required this.mmY});
  final double mmX;
  final double mmY;
  @override
  List<Object?> get props => [mmX, mmY];
}

class FeedbackCleared extends WorkbenchEvent {
  const FeedbackCleared();
}

class FeedbackEmitted extends WorkbenchEvent {
  const FeedbackEmitted({
    required this.kind,
    this.detail,
  });
  final String kind;
  final String? detail;
  @override
  List<Object?> get props => [kind, detail];
}

// ── Screen 3.2 GlassAluApiClient Lifecycle ──────────────────────────────────

class JobOptimizeRequested extends WorkbenchEvent {
  const JobOptimizeRequested({required this.jobId, this.mode = 'production'});
  final String jobId;
  final String mode;
  @override
  List<Object?> get props => [jobId, mode];
}

class JobReserveRequested extends WorkbenchEvent {
  const JobReserveRequested({required this.jobId, required this.operatorId});
  final String jobId;
  final String operatorId;
  @override
  List<Object?> get props => [jobId, operatorId];
}

class JobReleaseRequested extends WorkbenchEvent {
  const JobReleaseRequested({required this.jobId, required this.operatorId});
  final String jobId;
  final String operatorId;
  @override
  List<Object?> get props => [jobId, operatorId];
}

class JobLoadRequested extends WorkbenchEvent {
  const JobLoadRequested(this.jobId);
  final String jobId;
  @override
  List<Object?> get props => [jobId];
}

class JobCancelRequested extends WorkbenchEvent {
  const JobCancelRequested({
    required this.jobId,
    required this.operatorId,
    required this.reason,
    this.forceOverride = false,
  });
  final String jobId;
  final String operatorId;
  final String reason;
  final bool forceOverride;
  @override
  List<Object?> get props => [jobId, operatorId, reason, forceOverride];
}

class SheetTabSelected extends WorkbenchEvent {
  const SheetTabSelected(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

// ── Replayable Guillotine Cut Stages & G-Code Playback ──────────────────────

class CutPlaybackToggled extends WorkbenchEvent {
  const CutPlaybackToggled();
}

class CutPlaybackTicked extends WorkbenchEvent {
  const CutPlaybackTicked();
}

class CutStepChanged extends WorkbenchEvent {
  const CutStepChanged(this.count);
  final int count;
  @override
  List<Object?> get props => [count];
}

class CutStageFilterChanged extends WorkbenchEvent {
  const CutStageFilterChanged(this.stage);
  final CutStage? stage;
  @override
  List<Object?> get props => [stage];
}

class GuillotineHierarchyHighlighted extends WorkbenchEvent {
  const GuillotineHierarchyHighlighted({this.stripIdx, this.blockIdx});
  final int? stripIdx;
  final int? blockIdx;
  @override
  List<Object?> get props => [stripIdx, blockIdx];
}

class OffcutSelected extends WorkbenchEvent {
  const OffcutSelected(this.offcut);
  final ReusableOffcutModel? offcut;
  @override
  List<Object?> get props => [offcut];
}

class GcodePlaybackToggled extends WorkbenchEvent {
  const GcodePlaybackToggled();
}

class GcodePlaybackTicked extends WorkbenchEvent {
  const GcodePlaybackTicked();
}

class GcodeLineSelected extends WorkbenchEvent {
  const GcodeLineSelected(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}

class GcodePlaybackReset extends WorkbenchEvent {
  const GcodePlaybackReset();
}

class CanvasBackgroundTapped extends WorkbenchEvent {
  const CanvasBackgroundTapped();
}

class StageCutsPlayRequested extends WorkbenchEvent {
  const StageCutsPlayRequested(this.stage);
  final CutStage stage;
  @override
  List<Object?> get props => [stage];
}
