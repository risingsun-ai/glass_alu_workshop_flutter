import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/models/optimization_models.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_event.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_state.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/gcode_parser.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/callout_badge.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/painters.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/pane_card.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart';

/// Exact 1:1 Flutter clone of `DESIGNS/CadCanvasViewport_mine_refactored.html`
/// `#cad-viewport` and `#cad-scene`, driven by [WorkbenchBloc].
class CadCanvasViewport extends StatefulWidget {
  const CadCanvasViewport({super.key});

  static const double bedMmW = 3210.0;
  static const double bedMmH = 2250.0;
  static const double bedPxW = 920.0;
  static const double bedPxH = 645.0;

  @override
  State<CadCanvasViewport> createState() => _CadCanvasViewportState();
}

class _CadCanvasViewportState extends State<CadCanvasViewport>
    with TickerProviderStateMixin {
  static const List<Offset> _osnapPoints = [
    Offset(0, 0),
    Offset(1180, 0),
    Offset(1180, 1480),
    Offset(0, 1480),
    Offset(2360, 1480),
    Offset(2360, 2250),
    Offset(1180, 2250),
    Offset(2000, 1800),
    Offset(2360, 0),
    Offset(3210, 2250),
    Offset(3210, 0),
  ];

  static const List<int> _polarAngles = [
    0,
    30,
    45,
    60,
    90,
    120,
    135,
    150,
    180,
    210,
    225,
    240,
    270,
    300,
    315,
    330,
  ];

  late final AnimationController _pulseController;
  late final AnimationController _shaderController;
  late final AnimationController _gcodeMoveController;
  int _lastGcodeLineIndex = -1;

  final GlobalKey _bedKey = GlobalKey();

  Offset? _cursorViewportPx;
  Offset? _snappedMm;
  Offset? _polarRayEndPx;
  String? _draggingNode; // 'A', 'B', or null

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _shaderController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
    _gcodeMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    )..value = 1.0;
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shaderController.dispose();
    _gcodeMoveController.dispose();
    super.dispose();
  }

  static double _sheetMmW(WorkbenchState s) =>
      (s.activeSheet != null && s.activeSheet!.rawWidthMm > 0)
          ? s.activeSheet!.rawWidthMm
          : CadCanvasViewport.bedMmW;

  static double _sheetMmH(WorkbenchState s) =>
      (s.activeSheet != null && s.activeSheet!.rawHeightMm > 0)
          ? s.activeSheet!.rawHeightMm
          : CadCanvasViewport.bedMmH;

  static double _bedPxHFor(double mmW, double mmH) =>
      (CadCanvasViewport.bedPxW * (mmH / mmW)).clamp(240.0, 1400.0);

  static Offset _mmToPx(
    double mmX,
    double mmY, {
    double mmW = CadCanvasViewport.bedMmW,
    double mmH = CadCanvasViewport.bedMmH,
    double pxW = CadCanvasViewport.bedPxW,
    double pxH = CadCanvasViewport.bedPxH,
  }) {
    final px = (mmX / mmW) * pxW;
    final py = (1.0 - (mmY / mmH)) * pxH;
    return Offset(px, py);
  }

  static Offset _pxToMm(
    double px,
    double py, {
    double mmW = CadCanvasViewport.bedMmW,
    double mmH = CadCanvasViewport.bedMmH,
    double pxW = CadCanvasViewport.bedPxW,
    double pxH = CadCanvasViewport.bedPxH,
  }) {
    final mmX = (px / pxW) * mmW;
    final mmY = (1.0 - (py / pxH)) * mmH;
    return Offset(mmX, mmY);
  }

  List<Offset> _osnapPointsFor(WorkbenchState state) {
    final sheet = state.activeSheet;
    if (sheet == null) return _osnapPoints;
    final pts = <Offset>{
      const Offset(0, 0),
      Offset(sheet.rawWidthMm, 0),
      Offset(0, sheet.rawHeightMm),
      Offset(sheet.rawWidthMm, sheet.rawHeightMm),
    };
    for (final p in sheet.placedParts) {
      pts.add(Offset(p.xMm, p.yMm));
      pts.add(Offset(p.xMm + p.widthMm, p.yMm));
      pts.add(Offset(p.xMm, p.yMm + p.heightMm));
      pts.add(Offset(p.xMm + p.widthMm, p.yMm + p.heightMm));
    }
    return pts.toList();
  }

  Offset? _globalToBedPx(Offset globalPosition, double scale) {
    final box = _bedKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final dx = (globalPosition.dx - topLeft.dx) / scale;
    final dy = (globalPosition.dy - topLeft.dy) / scale;
    return Offset(dx, dy);
  }

  Offset _applyOsnap(
    double mmX,
    double mmY,
    bool snapEnabled,
    List<Offset> osnapPts,
  ) {
    if (!snapEnabled) {
      _snappedMm = null;
      return Offset(mmX, mmY);
    }
    for (final pt in osnapPts) {
      if ((pt - Offset(mmX, mmY)).distance < 110) {
        _snappedMm = pt;
        return pt;
      }
    }
    _snappedMm = null;
    return Offset(mmX, mmY);
  }

  Offset _applyOrthoOrPolar({
    required Offset targetMm,
    required Offset anchorMm,
    required bool orthoEnabled,
    required double mmW,
    required double mmH,
    required double pxW,
    required double pxH,
  }) {
    final dX = targetMm.dx - anchorMm.dx;
    final dY = targetMm.dy - anchorMm.dy;
    if (orthoEnabled) {
      _polarRayEndPx = null;
      if (dX.abs() > dY.abs()) {
        return Offset(targetMm.dx, anchorMm.dy);
      }
      return Offset(anchorMm.dx, targetMm.dy);
    }

    final angle = (math.atan2(dY, dX) * 180 / math.pi + 360) % 360;
    for (final pa in _polarAngles) {
      if ((angle - pa).abs() < 3.5) {
        final dist = math.sqrt(dX * dX + dY * dY);
        final rad = pa * math.pi / 180;
        final snapped = Offset(
          anchorMm.dx + dist * math.cos(rad),
          anchorMm.dy + dist * math.sin(rad),
        );
        _polarRayEndPx = _mmToPx(
          snapped.dx,
          snapped.dy,
          mmW: mmW,
          mmH: mmH,
          pxW: pxW,
          pxH: pxH,
        );
        return snapped;
      }
    }
    _polarRayEndPx = null;
    return targetMm;
  }

  void _handlePointerHover(PointerHoverEvent e, WorkbenchState state) {
    setState(() => _cursorViewportPx = e.localPosition);

    final bedPx = _globalToBedPx(e.position, state.cadScale);
    if (bedPx == null) return;
    final mmW = _sheetMmW(state);
    final mmH = _sheetMmH(state);
    const pxW = CadCanvasViewport.bedPxW;
    final pxH = _bedPxHFor(mmW, mmH);
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy, mmW: mmW, mmH: mmH, pxW: pxW, pxH: pxH);
    final clampedX = rawMm.dx.clamp(0.0, mmW);
    final clampedY = rawMm.dy.clamp(0.0, mmH);
    final snapped = _applyOsnap(
      clampedX,
      clampedY,
      state.snapEnabled,
      _osnapPointsFor(state),
    );

    context.read<WorkbenchBloc>().add(
          CrosshairMoved(
            mmX: (snapped.dx * 10).roundToDouble() / 10,
            mmY: (snapped.dy * 10).roundToDouble() / 10,
          ),
        );
  }

  void _handlePointerSignal(PointerSignalEvent e, WorkbenchState state) {
    if (e is! PointerScrollEvent) return;
    final bloc = context.read<WorkbenchBloc>();
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed) {
      final delta = e.scrollDelta.dy < 0 ? 0.08 : -0.08;
      bloc.add(CadZoomed(delta));
    } else {
      double dx = e.scrollDelta.dx;
      double dy = e.scrollDelta.dy;
      if (keys.isShiftPressed && dx == 0) {
        dx = dy;
        dy = 0;
      }
      bloc.add(CadPanned(-dx, -dy));
    }
  }

  void _handleDoubleTap(TapDownDetails details, WorkbenchState state) {
    final bedPx = _globalToBedPx(details.globalPosition, state.cadScale);
    if (bedPx == null) return;
    final mmW = _sheetMmW(state);
    final mmH = _sheetMmH(state);
    const pxW = CadCanvasViewport.bedPxW;
    final pxH = _bedPxHFor(mmW, mmH);
    if (bedPx.dx >= 0 &&
        bedPx.dx <= pxW &&
        bedPx.dy >= 0 &&
        bedPx.dy <= pxH) {
      context.read<WorkbenchBloc>().add(
            CalloutAdded(
              pxX: bedPx.dx.roundToDouble(),
              pxY: bedPx.dy.roundToDouble(),
            ),
          );
    }
  }

  void _handleBedTapUp(TapUpDetails details, WorkbenchState state) {
    final bedPx = _globalToBedPx(details.globalPosition, state.cadScale);
    if (state.activeTool == CadTool.select) {
      final sheet = state.activeSheet;
      if (sheet == null || bedPx == null) {
        context.read<WorkbenchBloc>().add(const CanvasBackgroundTapped());
        return;
      }
      final mmW = _sheetMmW(state);
      final mmH = _sheetMmH(state);
      const pxW = CadCanvasViewport.bedPxW;
      final pxH = _bedPxHFor(mmW, mmH);
      final mm = _pxToMm(bedPx.dx, bedPx.dy, mmW: mmW, mmH: mmH, pxW: pxW, pxH: pxH);
      final hitPart = sheet.placedParts.any(
        (p) =>
            mm.dx >= p.xMm &&
            mm.dx <= p.xMm + p.widthMm &&
            mm.dy >= p.yMm &&
            mm.dy <= p.yMm + p.heightMm,
      );
      final hitOffcut = sheet.reusableOffcuts.any(
        (o) =>
            mm.dx >= o.xMm &&
            mm.dx <= o.xMm + o.widthMm &&
            mm.dy >= o.yMm &&
            mm.dy <= o.yMm + o.heightMm,
      );
      if (!hitPart && !hitOffcut) {
        context.read<WorkbenchBloc>().add(const CanvasBackgroundTapped());
      }
      return;
    }
    if (state.activeTool != CadTool.measure) return;
    if (bedPx == null) return;
    final mmW = _sheetMmW(state);
    final mmH = _sheetMmH(state);
    const pxW = CadCanvasViewport.bedPxW;
    final pxH = _bedPxHFor(mmW, mmH);
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy, mmW: mmW, mmH: mmH, pxW: pxW, pxH: pxH);
    final clampedX = rawMm.dx.clamp(0.0, mmW);
    final clampedY = rawMm.dy.clamp(0.0, mmH);
    final snapped = _applyOsnap(
      clampedX,
      clampedY,
      state.snapEnabled,
      _osnapPointsFor(state),
    );
    context.read<WorkbenchBloc>().add(
          CaliperClickPlaced(
            mmX: snapped.dx.clamp(0.0, mmW),
            mmY: snapped.dy.clamp(0.0, mmH),
          ),
        );
  }

  void _dragTapeNode(bool isA, Offset globalPosition, WorkbenchState state) {
    final bedPx = _globalToBedPx(globalPosition, state.cadScale);
    if (bedPx == null) return;
    final mmW = _sheetMmW(state);
    final mmH = _sheetMmH(state);
    const pxW = CadCanvasViewport.bedPxW;
    final pxH = _bedPxHFor(mmW, mmH);
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy, mmW: mmW, mmH: mmH, pxW: pxW, pxH: pxH);
    final clampedX = rawMm.dx.clamp(0.0, mmW);
    final clampedY = rawMm.dy.clamp(0.0, mmH);
    final snapped = _applyOsnap(
      clampedX,
      clampedY,
      state.snapEnabled,
      _osnapPointsFor(state),
    );
    final anchor = isA
        ? Offset(state.tapeP2.mmX, state.tapeP2.mmY)
        : Offset(state.tapeP1.mmX, state.tapeP1.mmY);
    final resolved = _applyOrthoOrPolar(
      targetMm: snapped,
      anchorMm: anchor,
      orthoEnabled: state.orthoEnabled,
      mmW: mmW,
      mmH: mmH,
      pxW: pxW,
      pxH: pxH,
    );
    context.read<WorkbenchBloc>().add(
          TapePointMoved(
            isA: isA,
            mmX: resolved.dx.clamp(0.0, mmW),
            mmY: resolved.dy.clamp(0.0, mmH),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    if (state.gcodeLineIndex != _lastGcodeLineIndex) {
      _lastGcodeLineIndex = state.gcodeLineIndex;
      if (state.isGcodePlaying) {
        _gcodeMoveController.forward(from: 0.0);
      } else {
        _gcodeMoveController.value = 1.0;
      }
    }
    final cursor = switch (state.activeTool) {
      CadTool.select => SystemMouseCursors.basic,
      CadTool.pan => SystemMouseCursors.grab,
      CadTool.measure => SystemMouseCursors.precise,
    };

    return Listener(
      onPointerSignal: (e) => _handlePointerSignal(e, state),
      child: MouseRegion(
        cursor: cursor,
        onHover: (e) => _handlePointerHover(e, state),
        onExit: (_) {
          setState(() => _cursorViewportPx = null);
          context.read<WorkbenchBloc>().add(const CrosshairHidden());
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTapDown: (d) => _handleDoubleTap(d, state),
          onTapUp: (d) => _handleBedTapUp(d, state),
          onPanStart: (details) {
            if (state.activeTool == CadTool.measure && _draggingNode == null) {
              final bedPx =
                  _globalToBedPx(details.globalPosition, state.cadScale);
              if (bedPx != null) {
                final mmW = _sheetMmW(state);
                final mmH = _sheetMmH(state);
                const pxW = CadCanvasViewport.bedPxW;
                final pxH = _bedPxHFor(mmW, mmH);
                final rawMm = _pxToMm(
                  bedPx.dx,
                  bedPx.dy,
                  mmW: mmW,
                  mmH: mmH,
                  pxW: pxW,
                  pxH: pxH,
                );
                final clampedX = rawMm.dx.clamp(0.0, mmW);
                final clampedY = rawMm.dy.clamp(0.0, mmH);
                final snapped = _applyOsnap(
                  clampedX,
                  clampedY,
                  state.snapEnabled,
                  _osnapPointsFor(state),
                );
                context.read<WorkbenchBloc>().add(
                      CaliperClickPlaced(
                        mmX: snapped.dx.clamp(0.0, mmW),
                        mmY: snapped.dy.clamp(0.0, mmH),
                      ),
                    );
                setState(() => _draggingNode = 'B');
              }
            }
          },
          onPanUpdate: (details) {
            if (_draggingNode != null) {
              _dragTapeNode(
                _draggingNode == 'A',
                details.globalPosition,
                state,
              );
            } else if (state.activeTool == CadTool.pan) {
              context
                  .read<WorkbenchBloc>()
                  .add(CadPanned(details.delta.dx, details.delta.dy));
            }
          },
          onPanEnd: (_) => setState(() {
            _draggingNode = null;
            _polarRayEndPx = null;
          }),
          child: Container(
            color: AppPalette.background,
            child: ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Technical Blueprint Grid Backdrop
                  const Positioned.fill(
                    child: CustomPaint(
                      painter: BlueprintGridPainter(
                        minorStep: 24,
                        majorStep: 120,
                      ),
                    ),
                  ),

                  // 2. Centered Pan & Zoom CAD Scene
                  Center(
                    child: OverflowBox(
                      minWidth: 0,
                      maxWidth: double.infinity,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.translationValues(
                          state.cadPanX,
                          state.cadPanY,
                          0,
                        )..scaleByDouble(
                            state.cadScale,
                            state.cadScale,
                            1.0,
                            1.0,
                          ),
                        child: _buildSheetBedWithRulers(context, state),
                      ),
                    ),
                  ),

                  // 3. Real-time Full-Viewport Crosshairs
                  if (state.crosshairVisible && _cursorViewportPx != null)
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _CrosshairPainter(
                          cursor: _cursorViewportPx!,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<String> _rulerTicks(double maxMm, {int divisions = 6}) {
    final step = (maxMm / divisions / 100).ceil() * 100;
    final ticks = <String>['0'];
    for (var v = step; v < maxMm - step * 0.35; v += step) {
      ticks.add('$v');
    }
    return ticks;
  }

  Widget _buildSheetBedWithRulers(
    BuildContext context,
    WorkbenchState state,
  ) {
    final type = context.type;
    final l10n = AppLocalizations.of(context);
    final sheet = state.activeSheet;
    final mmW = _sheetMmW(state);
    final mmH = _sheetMmH(state);
    const pxW = CadCanvasViewport.bedPxW;
    final pxH = _bedPxHFor(mmW, mmH);
    final xTicks = sheet == null
        ? const ['0', '500', '1000', '1500', '2000', '2500', '3000']
        : _rulerTicks(mmW, divisions: 6);
    final yTicks = sheet == null
        ? const ['0', '500', '1000', '1500', '2000']
        : _rulerTicks(mmH, divisions: 5);
    final gcodeLines = state.activeGcodeLines;

    return SizedBox(
      width: pxW,
      height: pxH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Top AutoCAD X Ruler
          Positioned(
            top: -22,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final label in xTicks)
                    Text(
                      label,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  Text(
                    '${mmW.toStringAsFixed(0)} mm [X]',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.primaryContainer),
                  ),
                ],
              ),
            ),
          ),

          // Left AutoCAD Y Ruler
          Positioned(
            top: 0,
            bottom: 0,
            left: -58,
            child: IgnorePointer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final label in yTicks)
                    Text(
                      label,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  Text(
                    '${mmH.toStringAsFixed(0)} mm [Y]',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.primaryContainer),
                  ),
                ],
              ),
            ),
          ),

          // Architectural Bottom Width Dimension Line (|------ W ------|)
          Positioned(
            bottom: -34,
            left: 0,
            width: pxW,
            height: 22,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ArchitecturalDimensionPainter(
                  label: '${mmW.toStringAsFixed(1)} mm',
                  isVertical: false,
                ),
              ),
            ),
          ),

          // Architectural Left Height Dimension Line (|------ H ------|)
          Positioned(
            top: 0,
            left: -94,
            width: 24,
            height: pxH,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _ArchitecturalDimensionPainter(
                  label: '${mmH.toStringAsFixed(1)} mm',
                  isVertical: true,
                ),
              ),
            ),
          ),

          // Primary Jumbo Glass Bed (#cad-sheet-bed)
          Container(
            key: _bedKey,
            width: pxW,
            height: pxH,
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.chromePanelDeep, 0.95),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: AppPalette.a(AppPalette.primaryContainer, 0.72),
                width: 2.2,
              ),
              boxShadow: context.shadows.bed,
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Layer 0: Procedural Von Mises Stress Heatmap
                if (state.stressShaderActive ||
                    state.activeCadMode == CadMode.thermal)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _shaderController,
                        builder: (context, _) => CustomPaint(
                          painter: _StressHeatmapPainter(
                            time: _shaderController.value * 2 * math.pi,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Layer 1: 12-Zone Vacuum Bed Overlay
                if (state.layerSuction)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Opacity(
                        opacity: 0.30,
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: _VacuumZonesGrid(),
                        ),
                      ),
                    ),
                  ),

                // Layer 2: Nested Glass Panes Matrix + Parts & Offcuts
                if (sheet != null)
                  Positioned.fill(
                    child: IgnorePointer(
                      ignoring: state.activeTool != CadTool.select,
                      child: _LiveSheetPartsLayer(
                        sheet: sheet,
                        state: state,
                        mmW: mmW,
                        mmH: mmH,
                        pxW: pxW,
                        pxH: pxH,
                        pulseAnimation: _pulseController,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Expanded(
                          child: IgnorePointer(
                            ignoring: state.activeTool != CadTool.select,
                            child: _NestedPanesMatrix(
                              state: state,
                              pulseAnimation: _pulseController,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.only(top: 4),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: AppPalette.glassStroke),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Text(
                                  l10n.bedFooterLeft,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.mono10
                                      .copyWith(color: AppPalette.outline),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  l10n.bedFooterRight,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.mono10
                                      .copyWith(color: AppPalette.outline),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                // Layer 3: Rapid Traverse G00/G01 Toolpaths (above parts so never covered)
                if (state.layerTraverse)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _gcodeMoveController,
                        builder: (context, _) => CustomPaint(
                          painter: _TraverseToolpathPainter(
                            gcodeLines: sheet != null ? gcodeLines : null,
                            activeLineIndex: state.gcodeLineIndex,
                            activeProgress: state.isGcodePlaying
                                ? _gcodeMoveController.value
                                : 1.0,
                            mmW: mmW,
                            mmH: mmH,
                            pxW: pxW,
                            pxH: pxH,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Layer 3b: Progressive Active G-Code Cut Head Glow Indicator
                if (sheet != null &&
                    state.layerTraverse &&
                    gcodeLines.isNotEmpty &&
                    state.gcodeLineIndex >= 0 &&
                    state.gcodeLineIndex < gcodeLines.length &&
                    gcodeLines[state.gcodeLineIndex].endMm != null)
                  AnimatedBuilder(
                    animation: _gcodeMoveController,
                    builder: (context, _) {
                      final activeLine = gcodeLines[state.gcodeLineIndex];
                      final progress = state.isGcodePlaying
                          ? _gcodeMoveController.value
                          : 1.0;
                      final headMm = Offset.lerp(
                            activeLine.startMm ?? activeLine.endMm!,
                            activeLine.endMm!,
                            progress,
                          ) ??
                          activeLine.endMm!;
                      return _buildActiveGcodeHeadOverlay(
                        headMm,
                        mmW,
                        mmH,
                        pxW,
                        pxH,
                        type,
                      );
                    },
                  ),

                // Layer 4: Blinking Strict 3/4-Stage Orthogonal Guillotine Cut Lines
                if (sheet != null &&
                    sheet.orderedCutLines.isNotEmpty &&
                    state.visibleCutCount > 0)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, _) => CustomPaint(
                          painter: _OrthogonalCutLinesPainter(
                            cutLines: sheet.orderedCutLines,
                            visibleCutCount: state.visibleCutCount,
                            stageFilter: state.cutStageFilter,
                            pulseValue: _pulseController.value,
                            mmW: mmW,
                            mmH: mmH,
                            pxW: pxW,
                            pxH: pxH,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Layer 4b: Floating Part / Offcut Inspection Card (same design as Caliper card)
                if (sheet != null && state.activeTool == CadTool.select)
                  ..._buildSelectionInspectionOverlay(
                    context,
                    sheet,
                    state,
                    mmW: mmW,
                    mmH: mmH,
                    pxW: pxW,
                    pxH: pxH,
                  ),

                // Layer 4: Caliper Measure Tape & Kerf Band Overlay
                if (state.tapeVisible &&
                    (state.tapeDistance > 0 || state.measureClickCount > 0)) ...[
                  Builder(
                    builder: (context) {
                      final p1Px = _mmToPx(
                        state.tapeP1.mmX,
                        state.tapeP1.mmY,
                        mmW: mmW,
                        mmH: mmH,
                        pxW: pxW,
                        pxH: pxH,
                      );
                      final p2Px = _mmToPx(
                        state.tapeP2.mmX,
                        state.tapeP2.mmY,
                        mmW: mmW,
                        mmH: mmH,
                        pxW: pxW,
                        pxH: pxH,
                      );
                      final midX = (p1Px.dx + p2Px.dx) / 2;
                      final midY = (p1Px.dy + p2Px.dy) / 2;
                      final placeAbove = midY < pxH / 2;
                      final cardLeft =
                          (midX - 118).clamp(0.0, math.max(0.0, pxW - 236));
                      final cardAnchorPx = Offset(
                        cardLeft + 118,
                        placeAbove ? -26.0 : pxH + 22.0,
                      );
                      return Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _CaliperTapePainter(
                              p1Px: p1Px,
                              p2Px: p2Px,
                              kerfMm: state.activeKerfWidth,
                              showKerfBand: state.kerfBandVisible,
                              mmW: mmW,
                              pxW: pxW,
                              cardAnchorPx: cardAnchorPx,
                              snappedPx: _snappedMm == null
                                  ? null
                                  : _mmToPx(
                                      _snappedMm!.dx,
                                      _snappedMm!.dy,
                                      mmW: mmW,
                                      mmH: mmH,
                                      pxW: pxW,
                                      pxH: pxH,
                                    ),
                              polarRayEndPx: _polarRayEndPx,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  _buildCaliperNodeHandle(
                    isA: true,
                    point: state.tapeP1,
                    state: state,
                    mmW: mmW,
                    mmH: mmH,
                    pxW: pxW,
                    pxH: pxH,
                  ),
                  _buildCaliperNodeHandle(
                    isA: false,
                    point: state.tapeP2,
                    state: state,
                    mmW: mmW,
                    mmH: mmH,
                    pxW: pxW,
                    pxH: pxH,
                  ),
                  _buildCaliperHudPill(
                    context,
                    state,
                    mmW: mmW,
                    mmH: mmH,
                    pxW: pxW,
                    pxH: pxH,
                  ),
                ],

                // Layer 5: Dynamic Dimension Callouts
                if (state.calloutsVisible) ...[
                  for (final c in state.callouts) ...[
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: CalloutLeaderPainter(
                            geometry: CalloutGeometry.fromAnchor(
                              pxX: c.pxX,
                              pxY: c.pxY,
                              bedW: pxW,
                              bedH: pxH,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Builder(
                      builder: (context) {
                        final geom = CalloutGeometry.fromAnchor(
                          pxX: c.pxX,
                          pxY: c.pxY,
                          bedW: pxW,
                          bedH: pxH,
                        );
                        return Positioned(
                          left: geom.badgeX,
                          top: geom.badgeY - 14,
                          child: CalloutBadge(
                            id: c.id,
                            index: c.index,
                            mmX: c.mmX,
                            mmY: c.mmY,
                            onRemove: () => context
                                .read<WorkbenchBloc>()
                                .add(CalloutRemoved(c.id)),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildSelectionInspectionOverlay(
    BuildContext context,
    SheetPlanModel sheet,
    WorkbenchState state, {
    required double mmW,
    required double mmH,
    required double pxW,
    required double pxH,
  }) {
    final type = context.type;
    PlacedPartModel? part;
    if (state.selectedPane.isNotEmpty) {
      for (final p in sheet.placedParts) {
        if (p.partId == state.selectedPane) {
          part = p;
          break;
        }
      }
    }
    final offcut = state.selectedOffcut;
    if (part == null && offcut == null) return const [];

    final double targetX = part != null ? part.xMm : offcut!.xMm;
    final double targetY = part != null ? part.yMm : offcut!.yMm;
    final double targetW = part != null ? part.widthMm : offcut!.widthMm;
    final double targetH = part != null ? part.heightMm : offcut!.heightMm;

    final leftPx = (targetX / mmW) * pxW;
    final topPx = (1.0 - ((targetY + targetH) / mmH)) * pxH;
    final widthPx = (targetW / mmW) * pxW;
    final heightPx = (targetH / mmH) * pxH;
    final centerPx = Offset(leftPx + widthPx / 2, topPx + heightPx / 2);

    // Position the inspection card next to the selected part (right if room, else left; or outside bed)
    const double cardW = 236.0;
    const double cardH = 132.0;
    final bool placeRight = leftPx + widthPx + cardW + 24 <= pxW;
    final bool placeLeft = !placeRight && leftPx - cardW - 24 >= 0;
    final double cardLeft = placeRight
        ? leftPx + widthPx + 18
        : (placeLeft ? leftPx - cardW - 18 : pxW + 18);
    final double cardTop =
        (centerPx.dy - cardH / 2).clamp(0.0, math.max(0.0, pxH - cardH));
    final Offset cardAnchor = Offset(
      placeRight || (!placeLeft) ? cardLeft : cardLeft + cardW,
      cardTop + cardH / 2,
    );

    final areaM2 = (targetW * targetH) / 1000000.0;
    final diagMm = math.sqrt(targetW * targetW + targetH * targetH);
    final isPart = part != null;

    return [
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            painter: _SelectionLeaderPainter(
              partCenterPx: centerPx,
              cardAnchorPx: cardAnchor,
            ),
          ),
        ),
      ),
      Positioned(
        left: cardLeft,
        top: cardTop,
        child: Container(
          width: cardW,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.chromePanel, 0.95),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppPalette.a(AppPalette.primaryContainer, 0.9),
            ),
            boxShadow: AppShadows.glow(
              AppPalette.primaryContainer,
              24,
              opacity: 0.4,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 4),
                margin: const EdgeInsets.only(bottom: 6),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: AppPalette.glassStroke),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isPart
                          ? Icons.crop_square_outlined
                          : Icons.inventory_2_outlined,
                      size: 14,
                      color: AppPalette.primaryContainer,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        isPart ? part.partId : 'REUSABLE OFFCUT',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10Bold
                            .copyWith(color: AppPalette.primaryContainer),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(
                          isPart && part.rotated
                              ? AppPalette.statusWarning
                              : AppPalette.statusAvailable,
                          0.2,
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        isPart
                            ? (part.rotated ? '90° ROT' : '0° GRAIN')
                            : 'QR SALVAGE',
                        style: type.mono9.copyWith(
                          fontWeight: FontWeight.w700,
                          color: isPart && part.rotated
                              ? AppPalette.statusWarning
                              : AppPalette.statusAvailable,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'SIZE',
                    style: type.mono9.copyWith(color: AppPalette.outline),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '${targetW.toStringAsFixed(1)} × ${targetH.toStringAsFixed(1)} mm',
                        style: type.mono10Bold.copyWith(color: AppPalette.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: _caliperDeltaChip(
                      'X:',
                      targetX.toStringAsFixed(1),
                      AppPalette.onSurface,
                      type,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _caliperDeltaChip(
                      'Y:',
                      targetY.toStringAsFixed(1),
                      AppPalette.onSurface,
                      type,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _caliperDeltaChip(
                      'A:',
                      '${areaM2.toStringAsFixed(2)}m²',
                      AppPalette.statusAvailable,
                      type,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.only(top: 5),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppPalette.glassStroke)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        isPart
                            ? 'STRIP #${part.stage1StripIdx + 1} → BLK #${part.stage2BlockIdx + 1}'
                            : 'AREA: ${areaM2.toStringAsFixed(3)} m²',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono9.copyWith(color: AppPalette.outline),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'DIAG: ${diagMm.toStringAsFixed(0)}mm',
                      style: type.mono9.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppPalette.statusAvailable,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  Widget _buildActiveGcodeHeadOverlay(
    Offset endMm,
    double mmW,
    double mmH,
    double pxW,
    double pxH,
    AppTypography type,
  ) {
    final pos = _mmToPx(
      endMm.dx,
      endMm.dy,
      mmW: mmW,
      mmH: mmH,
      pxW: pxW,
      pxH: pxH,
    );
    return Positioned(
      left: pos.dx - 18,
      top: pos.dy - 18,
      child: IgnorePointer(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) => CustomPaint(
                size: const Size(36, 36),
                painter: CutHeadGlowPainter(
                  color: AppPalette.primaryContainer,
                  radius: 10 + 6 * _pulseController.value,
                ),
              ),
            ),
            Positioned(
              left: 28,
              top: -8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.chromeHeader, 0.95),
                  borderRadius: BorderRadius.circular(2),
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.5),
                  ),
                ),
                child: Text(
                  'HEAD: X:${endMm.dx.toStringAsFixed(1)} Y:${endMm.dy.toStringAsFixed(1)}',
                  style: type.mono9.copyWith(
                    color: AppPalette.primaryContainer,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaliperNodeHandle({
    required bool isA,
    required TapePoint point,
    required WorkbenchState state,
    required double mmW,
    required double mmH,
    required double pxW,
    required double pxH,
  }) {
    final pos = _mmToPx(
      point.mmX,
      point.mmY,
      mmW: mmW,
      mmH: mmH,
      pxW: pxW,
      pxH: pxH,
    );
    final accent =
        isA ? AppPalette.primaryContainer : AppPalette.statusWarning;
    final labelColor =
        isA ? AppPalette.primary : AppPalette.statusWarning;
    final tagPrefix = isA ? 'PT A:' : 'PT B:';
    final prefixColor =
        isA ? AppPalette.statusWarning : AppPalette.primaryContainer;
    final type = context.type;

    return Positioned(
      left: pos.dx - 12,
      top: pos.dy - 12,
      child: GestureDetector(
        onPanStart: (_) => setState(() => _draggingNode = isA ? 'A' : 'B'),
        onPanUpdate: (d) =>
            _dragTapeNode(isA, d.globalPosition, state),
        onPanEnd: (_) => setState(() {
          _draggingNode = null;
          _polarRayEndPx = null;
        }),
        child: MouseRegion(
          cursor: SystemMouseCursors.move,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppPalette.a(AppPalette.chromeHeader, 0.90),
                  border: Border.all(color: accent, width: 2),
                  boxShadow: AppShadows.glow(accent, 12),
                ),
                child: Center(
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: isA ? -26 : null,
                bottom: isA ? null : -26,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppPalette.a(AppPalette.chromeHeader, 0.95),
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: AppPalette.a(accent, 0.8)),
                    boxShadow: context.shadows.panel,
                  ),
                  child: RichText(
                    text: TextSpan(
                      style: type.mono9.copyWith(color: labelColor),
                      children: [
                        TextSpan(
                          text: '$tagPrefix ',
                          style: TextStyle(
                            color: prefixColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        TextSpan(
                          text:
                              'X:${point.mmX.toStringAsFixed(1)} Y:${point.mmY.toStringAsFixed(1)}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaliperHudPill(
    BuildContext context,
    WorkbenchState state, {
    required double mmW,
    required double mmH,
    required double pxW,
    required double pxH,
  }) {
    final p1 = _mmToPx(
      state.tapeP1.mmX,
      state.tapeP1.mmY,
      mmW: mmW,
      mmH: mmH,
      pxW: pxW,
      pxH: pxH,
    );
    final p2 = _mmToPx(
      state.tapeP2.mmX,
      state.tapeP2.mmY,
      mmW: mmW,
      mmH: mmH,
      pxW: pxW,
      pxH: pxH,
    );
    final midX = (p1.dx + p2.dx) / 2;
    final midY = (p1.dy + p2.dy) / 2;
    final placeAbove = midY < pxH / 2;
    final type = context.type;
    final l10n = AppLocalizations.of(context);

    return Positioned(
      left: (midX - 118).clamp(0.0, math.max(0.0, pxW - 236)),
      top: placeAbove ? -156.0 : pxH + 22.0,
      child: Container(
        width: 236,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppPalette.a(AppPalette.chromePanel, 0.95),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppPalette.a(AppPalette.primaryContainer, 0.9),
          ),
          boxShadow: AppShadows.glow(
            AppPalette.primaryContainer,
            24,
            opacity: 0.4,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.only(bottom: 4),
              margin: const EdgeInsets.only(bottom: 6),
              decoration: const BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: AppPalette.glassStroke),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.straighten,
                    size: 14,
                    color: AppPalette.primaryContainer,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.caliperMeasureTitle.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: type.mono10Bold
                          .copyWith(color: AppPalette.outline),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                    decoration: BoxDecoration(
                      color: AppPalette.a(
                        state.snapEnabled
                            ? AppPalette.statusAvailable
                            : AppPalette.outline,
                        0.2,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: Text(
                      state.snapEnabled ? l10n.snapOn : l10n.snapOff,
                      style: type.mono9.copyWith(
                        fontWeight: FontWeight.w700,
                        color: state.snapEnabled
                            ? AppPalette.statusAvailable
                            : AppPalette.outline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    l10n.totalDistanceLabel,
                    overflow: TextOverflow.ellipsis,
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'ΔL: ${state.tapeDistance.toStringAsFixed(1)} mm',
                      style: type.mono16BoldTight
                          .copyWith(color: AppPalette.primary),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppPalette.glassStroke)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _caliperDeltaChip(
                      'ΔX:',
                      state.tapeDx.abs().toStringAsFixed(1),
                      AppPalette.onSurface,
                      type,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _caliperDeltaChip(
                      'ΔY:',
                      state.tapeDy.abs().toStringAsFixed(1),
                      AppPalette.onSurface,
                      type,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: _caliperDeltaChip(
                      'θ:',
                      '${state.tapeAngle.toStringAsFixed(1)}°',
                      AppPalette.statusWarning,
                      type,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.only(top: 6),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppPalette.glassStroke)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.netClearanceLabel,
                    style: type.mono9.copyWith(color: AppPalette.outline),
                  ),
                  Text(
                    '${state.netClearanceMm.toStringAsFixed(1)} mm',
                    style: type.mono9.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppPalette.statusAvailable,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _caliperDeltaChip(
    String prefix,
    String val,
    Color valColor,
    AppTypography type,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainer,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: RichText(
          text: TextSpan(
            style: type.mono9.copyWith(color: AppPalette.outline),
            children: [
              TextSpan(text: '$prefix '),
              TextSpan(
                text: val,
                style: TextStyle(
                  color: valColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VacuumZonesGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      children: [
        for (int row = 0; row < 3; row++)
          Expanded(
            child: Row(
              children: [
                for (int col = 0; col < 4; col++)
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: AppPalette.a(AppPalette.statusAvailable, 0.4),
                        ),
                      ),
                      alignment: Alignment.topRight,
                      child: Text(
                        'VAC_Z${row * 4 + col + 1} [ON]',
                        style: type.mono8
                            .copyWith(color: AppPalette.statusAvailable),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NestedPanesMatrix extends StatelessWidget {
  const _NestedPanesMatrix({
    required this.state,
    required this.pulseAnimation,
  });

  final WorkbenchState state;
  final Animation<double> pulseAnimation;

  Color? _stageColorFor(String paneId) {
    return switch (state.guillotineStage) {
      1 when paneId == 'REM_410' => AppPalette.statusWarning,
      2 when paneId == 'PANE_A1' || paneId == 'PANE_A2' =>
        AppPalette.primaryContainer,
      3 when paneId == 'PANE_B1' || paneId == 'PANE_B2' =>
        AppPalette.statusAvailable,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Columns 1..10 (2 rows × 2 panes)
        Expanded(
          flex: 10,
          child: Column(
            children: [
              // Row A: PANE_A1 + PANE_A2
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: PaneCard(
                        id: 'PANE_A1',
                        title: 'PANE_A1 (1180×1480)',
                        widthMm: 1180,
                        heightMm: 1480,
                        diagMm: 1892,
                        footerLeft: 'CUT FINISHED // 01m 42s',
                        footerRight: '1.746 m²',
                        status: PaneStatus.completed,
                        mode: state.activeCadMode,
                        selected: state.selectedPane == 'PANE_A1',
                        guillotineStageColor: _stageColorFor('PANE_A1'),
                        onTap: () => bloc.add(const PaneSelected('PANE_A1')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PaneCard(
                        id: 'PANE_A2',
                        title: 'PANE_A2 (1180×1480)',
                        widthMm: 1180,
                        heightMm: 1480,
                        footerLeft: 'STREAM: N142 G01 X742.4 Y1180.0',
                        footerRight: '3,850 PSI',
                        progress: 0.65,
                        status: PaneStatus.cutting,
                        mode: state.activeCadMode,
                        selected: state.selectedPane == 'PANE_A2',
                        guillotineStageColor: _stageColorFor('PANE_A2'),
                        onTap: () => bloc.add(const PaneSelected('PANE_A2')),
                        overlayChild: IgnorePointer(
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Positioned(
                                left: 175,
                                top: 145,
                                child: AnimatedBuilder(
                                  animation: pulseAnimation,
                                  builder: (context, _) => CustomPaint(
                                    size: const Size(36, 36),
                                    painter: CutHeadGlowPainter(
                                      color: AppPalette.primaryContainer,
                                      radius: 12 + 6 * pulseAnimation.value,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 205,
                                top: 122,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppPalette.a(
                                      AppPalette.chromeHeader,
                                      0.95,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                    border: Border.all(
                                      color: AppPalette.a(
                                        AppPalette.primaryContainer,
                                        0.4,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'HEAD: X:742.4 Y:1180.0',
                                    style: type.mono9.copyWith(
                                      color: AppPalette.primaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              // Row B: PANE_B1 + PANE_B2
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: PaneCard(
                        id: 'PANE_B1',
                        title: 'PANE_B1 (1180×1480)',
                        widthMm: 1180,
                        heightMm: 1480,
                        footerLeft: 'EST: 01m 45s',
                        footerRight:
                            'KERF: ${state.activeKerfWidth.toStringAsFixed(3)}mm',
                        status: PaneStatus.queued,
                        mode: state.activeCadMode,
                        selected: state.selectedPane == 'PANE_B1',
                        guillotineStageColor: _stageColorFor('PANE_B1'),
                        onTap: () => bloc.add(const PaneSelected('PANE_B1')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PaneCard(
                        id: 'PANE_B2',
                        title: 'PANE_B2 (1180×1480)',
                        widthMm: 1180,
                        heightMm: 1480,
                        footerLeft: 'EST: 01m 45s',
                        footerRight: 'CULLET SCRAP: 2.8%',
                        status: PaneStatus.queued,
                        mode: state.activeCadMode,
                        selected: state.selectedPane == 'PANE_B2',
                        guillotineStageColor: _stageColorFor('PANE_B2'),
                        onTap: () => bloc.add(const PaneSelected('PANE_B2')),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        // Columns 11..12: Contiguous Salvage Zone #REM-410
        Expanded(
          flex: 2,
          child: Opacity(
            opacity: state.layerRemnants ? 1.0 : 0.15,
            child: PaneCard(
              id: 'REM_410',
              title: '#REM-410',
              widthMm: 1420,
              heightMm: 940,
              status: PaneStatus.salvage,
              mode: state.activeCadMode,
              selected: state.selectedPane == 'REM_410',
              guillotineStageColor: _stageColorFor('REM_410'),
              salvageTitle: l10n.salvageTitle,
              salvageDetail: '#REM-410\n(1420 × 940 mm)\n1.33 m² Grade AAA',
              salvageBadgeText: l10n.salvageBadge,
              onTap: () => bloc.add(const PaneSelected('REM_410')),
            ),
          ),
        ),
      ],
    );
  }
}

class _LiveSheetPartsLayer extends StatelessWidget {
  const _LiveSheetPartsLayer({
    required this.sheet,
    required this.state,
    required this.mmW,
    required this.mmH,
    required this.pxW,
    required this.pxH,
    required this.pulseAnimation,
  });

  final SheetPlanModel sheet;
  final WorkbenchState state;
  final double mmW;
  final double mmH;
  final double pxW;
  final double pxH;
  final Animation<double> pulseAnimation;

  Color? _stageColorForPart(PlacedPartModel part) {
    if (state.highlightedStripIdx != null &&
        part.stage1StripIdx == state.highlightedStripIdx &&
        (state.highlightedBlockIdx == null ||
            part.stage2BlockIdx == state.highlightedBlockIdx)) {
      return const Color(0xFFA855F7);
    }
    if (state.cutStageFilter != null) {
      return Color(state.cutStageFilter!.argbColor);
    }
    return switch (state.guillotineStage) {
      1 => AppPalette.statusWarning,
      2 => AppPalette.primaryContainer,
      3 => AppPalette.statusAvailable,
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // 1. Reusable Offcuts (Salvage Zones)
        if (state.layerRemnants)
          for (var i = 0; i < sheet.reusableOffcuts.length; i++)
            Builder(
              builder: (context) {
                final offcut = sheet.reusableOffcuts[i];
                final left = (offcut.xMm / mmW) * pxW;
                final top = (1.0 - ((offcut.yMm + offcut.heightMm) / mmH)) * pxH;
                final w = math.max(12.0, (offcut.widthMm / mmW) * pxW);
                final h = math.max(12.0, (offcut.heightMm / mmH) * pxH);
                final isSelected = state.selectedOffcut == offcut;

                return Positioned(
                  left: left,
                  top: top,
                  width: w,
                  height: h,
                  child: w >= 85 && h >= 70
                      ? PaneCard(
                          id: 'OFFCUT_$i',
                          title: 'OFFCUT #${i + 1}',
                          widthMm: offcut.widthMm,
                          heightMm: offcut.heightMm,
                          status: PaneStatus.salvage,
                          mode: state.activeCadMode,
                          selected: isSelected,
                          salvageTitle: l10n.salvageTitle,
                          salvageDetail:
                              '${offcut.widthMm.toStringAsFixed(0)} × ${offcut.heightMm.toStringAsFixed(0)} mm\n${offcut.areaM2.toStringAsFixed(3)} m²',
                          salvageBadgeText: l10n.salvageBadge,
                          onTap: () => bloc.add(OffcutSelected(offcut)),
                        )
                      : GestureDetector(
                          onTap: () => bloc.add(OffcutSelected(offcut)),
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppPalette.a(AppPalette.statusAvailable, 0.10),
                              border: Border.all(
                                color: isSelected
                                    ? AppPalette.primaryContainer
                                    : AppPalette.a(AppPalette.statusAvailable, 0.65),
                                width: isSelected ? 2.0 : 1.2,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: w >= 38 && h >= 18
                                ? Text(
                                    '${offcut.widthMm.toStringAsFixed(0)}×${offcut.heightMm.toStringAsFixed(0)}',
                                    overflow: TextOverflow.ellipsis,
                                    style: type.mono8.copyWith(
                                      color: AppPalette.statusAvailable,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                );
              },
            ),

        // 2. Placed Parts from layouts.parts (centered part_id, dimensions & m² for all parts)
        for (final part in sheet.placedParts)
          Builder(
            builder: (context) {
              final left = (part.xMm / mmW) * pxW;
              final top = (1.0 - ((part.yMm + part.heightMm) / mmH)) * pxH;
              final w = math.max(8.0, (part.widthMm / mmW) * pxW);
              final h = math.max(8.0, (part.heightMm / mmH) * pxH);
              final isSelected = state.selectedPane == part.partId;
              final stageColor = _stageColorForPart(part);
              final areaM2 = (part.widthMm * part.heightMm) / 1000000.0;
              final rotTag = part.rotated ? ' [90°]' : '';
              final status =
                  isSelected ? PaneStatus.cutting : PaneStatus.completed;
              final style = PaneStatusStyle.resolve(status, state.activeCadMode);
              final borderColor = stageColor ??
                  (isSelected ? AppPalette.primaryContainer : style.border);
              final minDim = math.min(w, h);
              final titleSize = (minDim * 0.14).clamp(7.5, 13.0);
              final metaSize = (minDim * 0.11).clamp(6.5, 10.5);

              return Positioned(
                left: left,
                top: top,
                width: w,
                height: h,
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: () {
                      bloc.add(const OffcutSelected(null));
                      bloc.add(PaneSelected(part.partId));
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: EdgeInsets.all((minDim * 0.06).clamp(2.0, 8.0)),
                      decoration: BoxDecoration(
                        gradient: state.activeCadMode == CadMode.wireframe
                            ? null
                            : state.activeCadMode == CadMode.shaded
                                ? PaneStatusStyle.shadedBackground(status)
                                : LinearGradient(
                                    colors: [
                                      AppPalette.a(
                                        stageColor ??
                                            (isSelected
                                                ? AppPalette.primaryContainer
                                                : AppPalette.statusAvailable),
                                        stageColor != null
                                            ? 0.22
                                            : (isSelected ? 0.14 : 0.10),
                                      ),
                                      AppPalette.a(
                                        stageColor ??
                                            (isSelected
                                                ? AppPalette.primaryContainer
                                                : AppPalette.statusAvailable),
                                        stageColor != null
                                            ? 0.22
                                            : (isSelected ? 0.14 : 0.10),
                                      ),
                                    ],
                                  ),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: borderColor,
                          width: state.activeCadMode == CadMode.wireframe
                              ? 1.5
                              : (isSelected || stageColor != null ? 2.2 : 1.5),
                        ),
                        boxShadow: state.activeCadMode == CadMode.wireframe
                            ? const []
                            : [
                                ...style.glow,
                                if (isSelected)
                                  ...AppShadows.glow(
                                    AppPalette.primaryContainer,
                                    18,
                                    opacity: 0.4,
                                  ),
                                if (stageColor != null)
                                  ...AppShadows.glow(stageColor, 16, opacity: 0.45),
                              ],
                      ),
                      alignment: Alignment.center,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${part.partId}$rotTag',
                              textAlign: TextAlign.center,
                              style: type.mono11Bold.copyWith(
                                fontSize: titleSize,
                                color: style.titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${part.widthMm.toStringAsFixed(0)} × ${part.heightMm.toStringAsFixed(0)} mm',
                              textAlign: TextAlign.center,
                              style: type.mono9.copyWith(
                                fontSize: metaSize,
                                color: style.metaColor,
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${areaM2.toStringAsFixed(3)} m²',
                              textAlign: TextAlign.center,
                              style: type.mono9.copyWith(
                                fontSize: metaSize,
                                color: style.metaColor.withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Draws strict 3-stage / 4-stage orthogonal guillotine cuts on the CAD bed,
/// matching `DESIGNS/InteractiveCutMap.tsx`.
class _OrthogonalCutLinesPainter extends CustomPainter {
  const _OrthogonalCutLinesPainter({
    required this.cutLines,
    required this.visibleCutCount,
    required this.stageFilter,
    required this.pulseValue,
    required this.mmW,
    required this.mmH,
    required this.pxW,
    required this.pxH,
  });

  final List<CutLineModel> cutLines;
  final int visibleCutCount;
  final CutStage? stageFilter;
  final double pulseValue;
  final double mmW;
  final double mmH;
  final double pxW;
  final double pxH;

  Offset _toPx(double xMm, double yMm) {
    return Offset(
      (xMm / mmW) * pxW,
      (1.0 - (yMm / mmH)) * pxH,
    );
  }

  double _stageStrokeWidth(CutStage stage) => switch (stage) {
        CutStage.stage1VerticalRip => 2.4,
        CutStage.stage2HorizontalCrosscut => 2.2,
        CutStage.stage3VerticalSubcut => 1.9,
        CutStage.stage4HorizontalTrim => 1.6,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final count = visibleCutCount.clamp(0, cutLines.length);
    final blinkAlpha = 0.42 + 0.58 * pulseValue;
    // Reddish neon cut-line color tuned for the dark CAD bed
    const reddishCutColor = Color(0xFFFF4D6D);
    for (int i = 0; i < count; i++) {
      final cut = cutLines[i];
      if (stageFilter != null && cut.stage != stageFilter) continue;

      final p1 = _toPx(cut.x1Mm, cut.y1Mm);
      final p2 = _toPx(cut.x2Mm, cut.y2Mm);
      final isLatest = i == count - 1;
      final isAnimated = isLatest || stageFilter != null;
      final baseStroke = _stageStrokeWidth(cut.stage);

      // Blinking outer neon glow on active / stage cuts
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = reddishCutColor.withValues(
            alpha: isAnimated ? blinkAlpha * 0.72 : 0.32,
          )
          ..strokeWidth = isAnimated ? baseStroke * 2.4 : baseStroke * 1.5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
      );

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = isAnimated
              ? reddishCutColor.withValues(alpha: blinkAlpha)
              : reddishCutColor
          ..strokeWidth = isAnimated ? baseStroke * 1.25 : baseStroke
          ..strokeCap = StrokeCap.butt,
      );

      // Animated CNC Scoring Wheel Marker on Active Cut
      if (isLatest && stageFilter == null) {
        canvas.drawCircle(
          p2,
          6.0 + 1.8 * pulseValue,
          Paint()..color = reddishCutColor.withValues(alpha: blinkAlpha),
        );
        canvas.drawCircle(
          p2,
          5.5,
          Paint()
            ..color = AppPalette.chromePanelDeep
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }

      if ((p1 - p2).distance > 28) {
        final mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        canvas.drawCircle(mid, 8.0, Paint()..color = reddishCutColor);
        canvas.drawCircle(
          mid,
          8.0,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '${i + 1}',
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(mid.dx - tp.width / 2, mid.dy - tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _OrthogonalCutLinesPainter old) =>
      old.cutLines != cutLines ||
      old.visibleCutCount != visibleCutCount ||
      old.stageFilter != stageFilter ||
      old.pulseValue != pulseValue ||
      old.mmW != mmW ||
      old.mmH != mmH;
}

class _SelectionLeaderPainter extends CustomPainter {
  const _SelectionLeaderPainter({
    required this.partCenterPx,
    required this.cardAnchorPx,
  });

  final Offset partCenterPx;
  final Offset cardAnchorPx;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      partCenterPx,
      4.0,
      Paint()..color = AppPalette.primaryContainer,
    );
    final paint = Paint()
      ..color = AppPalette.a(AppPalette.primaryContainer, 0.85)
      ..strokeWidth = 1.4;
    const dash = 4.0;
    const gap = 3.0;
    final d = (cardAnchorPx - partCenterPx).distance;
    if (d == 0) return;
    final dir = (cardAnchorPx - partCenterPx) / d;
    double t = 0;
    while (t < d) {
      canvas.drawLine(
        partCenterPx + dir * t,
        partCenterPx + dir * math.min(t + dash, d),
        paint,
      );
      t += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_SelectionLeaderPainter old) =>
      old.partCenterPx != partCenterPx || old.cardAnchorPx != cardAnchorPx;
}

/// Draws architectural CAD dimension lines with long dashes: |---- 1520.5 mm ----|
class _ArchitecturalDimensionPainter extends CustomPainter {
  const _ArchitecturalDimensionPainter({
    required this.label,
    required this.isVertical,
  });

  final String label;
  final bool isVertical;

  void _longDash(Canvas canvas, Offset a, Offset b, Paint paint) {
    const double dash = 14.0;
    const double gap = 6.0;
    final d = (b - a).distance;
    if (d <= 0) return;
    final dir = (b - a) / d;
    double t = 0;
    while (t < d) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + dash, d), paint);
      t += dash + gap;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppPalette.a(AppPalette.primaryContainer, 0.85)
      ..strokeWidth = 1.5;

    final tp = TextPainter(
      text: TextSpan(
        text: ' $label ',
        style: const TextStyle(
          color: AppPalette.primary,
          fontFamily: 'monospace',
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    if (!isVertical) {
      final y = size.height / 2;
      final midX = size.width / 2;
      final gapHalf = tp.width / 2 + 6;
      // Extension ticks
      canvas.drawLine(Offset(0, y - 9), Offset(0, y + 9), linePaint);
      canvas.drawLine(
        Offset(size.width, y - 9),
        Offset(size.width, y + 9),
        linePaint,
      );
      // Long dashed dimension line segments around centered text
      if (midX - gapHalf > 0) {
        _longDash(canvas, Offset(0, y), Offset(midX - gapHalf, y), linePaint);
      }
      if (midX + gapHalf < size.width) {
        _longDash(
          canvas,
          Offset(midX + gapHalf, y),
          Offset(size.width, y),
          linePaint,
        );
      }
      tp.paint(canvas, Offset(midX - tp.width / 2, y - tp.height / 2));
    } else {
      final x = size.width / 2;
      final midY = size.height / 2;
      final gapHalf = tp.width / 2 + 6;
      // Extension ticks
      canvas.drawLine(Offset(x - 9, 0), Offset(x + 9, 0), linePaint);
      canvas.drawLine(
        Offset(x - 9, size.height),
        Offset(x + 9, size.height),
        linePaint,
      );
      if (midY - gapHalf > 0) {
        _longDash(canvas, Offset(x, 0), Offset(x, midY - gapHalf), linePaint);
      }
      if (midY + gapHalf < size.height) {
        _longDash(
          canvas,
          Offset(x, midY + gapHalf),
          Offset(x, size.height),
          linePaint,
        );
      }
      canvas.save();
      canvas.translate(x, midY);
      canvas.rotate(-math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ArchitecturalDimensionPainter old) =>
      old.label != label || old.isVertical != isVertical;
}

class _CrosshairPainter extends CustomPainter {
  const _CrosshairPainter({required this.cursor});

  final Offset cursor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppPalette.a(AppPalette.primaryContainer, 0.40)
      ..strokeWidth = 1;
    _dashLine(canvas, Offset(cursor.dx, 0), Offset(cursor.dx, size.height), paint);
    _dashLine(canvas, Offset(0, cursor.dy), Offset(size.width, cursor.dy), paint);
  }

  void _dashLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    const dash = 4.0;
    const gap = 4.0;
    final d = (b - a).distance;
    if (d == 0) return;
    final dir = (b - a) / d;
    double t = 0;
    while (t < d) {
      canvas.drawLine(
        a + dir * t,
        a + dir * math.min(t + dash, d),
        paint,
      );
      t += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_CrosshairPainter old) => old.cursor != cursor;
}

class _TraverseToolpathPainter extends CustomPainter {
  const _TraverseToolpathPainter({
    this.gcodeLines,
    this.activeLineIndex = 0,
    this.activeProgress = 1.0,
    this.mmW = CadCanvasViewport.bedMmW,
    this.mmH = CadCanvasViewport.bedMmH,
    this.pxW = CadCanvasViewport.bedPxW,
    this.pxH = CadCanvasViewport.bedPxH,
  });

  final List<ParsedGcodeLine>? gcodeLines;
  final int activeLineIndex;
  final double activeProgress;
  final double mmW;
  final double mmH;
  final double pxW;
  final double pxH;

  Offset _toPx(Offset mm) => Offset(
        (mm.dx / mmW) * pxW,
        (1.0 - (mm.dy / mmH)) * pxH,
      );

  @override
  void paint(Canvas canvas, Size size) {
    final lines = gcodeLines;
    if (lines != null) {
      if (lines.isEmpty) return;
      final rapidPaint = Paint()
        ..color = AppPalette.a(AppPalette.statusWarning, 0.70)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      final cutGlowPaint = Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.38)
        ..strokeWidth = 5.5
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4)
        ..style = PaintingStyle.stroke;
      final cutDottedPaint = Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2.0
        ..style = PaintingStyle.stroke;
      final activeCutDottedPaint = Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2.8
        ..style = PaintingStyle.stroke;

      final limit = activeLineIndex.clamp(0, lines.length - 1);
      for (int i = 0; i <= limit; i++) {
        final line = lines[i];
        if (!line.hasMotion) continue;
        final isActive = i == limit;
        final endMm = isActive
            ? (Offset.lerp(line.startMm!, line.endMm!, activeProgress) ??
                line.endMm!)
            : line.endMm!;
        final p1 = _toPx(line.startMm!);
        final p2 = _toPx(endMm);

        if (line.isRapid) {
          _dash(canvas, p1, p2, rapidPaint, 6, 4);
        } else if (line.isCut) {
          if (isActive) {
            _dash(canvas, p1, p2, cutGlowPaint, 4, 3);
            _dash(canvas, p1, p2, activeCutDottedPaint, 4, 3);
            canvas.drawCircle(
              p2,
              3.5,
              Paint()..color = AppPalette.primaryContainer,
            );
          } else {
            _dash(canvas, p1, p2, cutDottedPaint, 4, 3);
          }
        }
      }
      return;
    }

    final amber = Paint()
      ..color = AppPalette.a(AppPalette.statusWarning, 0.6)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    _dash(canvas, const Offset(20, 20), const Offset(440, 20), amber, 6, 4);
    _dash(canvas, const Offset(440, 20), const Offset(440, 240), amber, 6, 4);

    canvas.drawCircle(
      const Offset(440, 240),
      3.5,
      Paint()..color = AppPalette.primaryContainer,
    );

    final arc = Path()
      ..moveTo(440, 240)
      ..quadraticBezierTo(470, 215, 500, 240);
    canvas.drawPath(
      arc,
      Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    final cutRect = Paint()
      ..color = AppPalette.primaryContainer
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    _dash(canvas, const Offset(440, 30), const Offset(755, 30), cutRect, 4, 2);
    _dash(canvas, const Offset(755, 30), const Offset(755, 225), cutRect, 4, 2);
    _dash(canvas, const Offset(755, 225), const Offset(440, 225), cutRect, 4, 2);
    _dash(canvas, const Offset(440, 225), const Offset(440, 30), cutRect, 4, 2);
  }

  void _dash(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint,
    double dash,
    double gap,
  ) {
    final d = (b - a).distance;
    if (d == 0) return;
    final dir = (b - a) / d;
    double t = 0;
    while (t < d) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + dash, d), paint);
      t += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_TraverseToolpathPainter old) =>
      old.gcodeLines != gcodeLines ||
      old.activeLineIndex != activeLineIndex ||
      old.activeProgress != activeProgress ||
      old.mmW != mmW ||
      old.mmH != mmH;
}

class _StressHeatmapPainter extends CustomPainter {
  const _StressHeatmapPainter({required this.time});

  final double time;

  @override
  void paint(Canvas canvas, Size size) {
    // Procedural Von Mises field matching the HTML WebGL shader hotspots
    final hotspots = [
      (Offset(size.width * 0.55, size.height * 0.35), size.width * 0.32, 0.55),
      (Offset(size.width * 0.35, size.height * 0.50), size.width * 0.25, 0.38),
      (Offset(size.width * 0.85, size.height * 0.60), size.width * 0.28, 0.42),
    ];

    for (final (center, radius, alpha) in hotspots) {
      final pulse = 1.0 + 0.08 * math.sin(time);
      final r = radius * pulse;
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppPalette.a(AppPalette.statusOccupied, alpha * 0.65),
            AppPalette.a(AppPalette.statusWarning, alpha * 0.45),
            AppPalette.a(AppPalette.statusAvailable, alpha * 0.28),
            AppPalette.a(AppPalette.primaryContainer, alpha * 0.12),
            Colors.transparent,
          ],
          stops: const [0.0, 0.30, 0.60, 0.82, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: r));
      canvas.drawCircle(center, r, paint);
    }
  }

  @override
  bool shouldRepaint(_StressHeatmapPainter old) => old.time != time;
}

class _CaliperTapePainter extends CustomPainter {
  const _CaliperTapePainter({
    required this.p1Px,
    required this.p2Px,
    required this.kerfMm,
    required this.showKerfBand,
    this.mmW = CadCanvasViewport.bedMmW,
    this.pxW = CadCanvasViewport.bedPxW,
    this.cardAnchorPx,
    this.snappedPx,
    this.polarRayEndPx,
  });

  final Offset p1Px;
  final Offset p2Px;
  final double kerfMm;
  final bool showKerfBand;
  final double mmW;
  final double pxW;
  final Offset? cardAnchorPx;
  final Offset? snappedPx;
  final Offset? polarRayEndPx;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = math.atan2(p2Px.dy - p1Px.dy, p2Px.dx - p1Px.dx);
    final perp = angle + math.pi / 2;

    // 1. Kerf Swath Corridor
    if (showKerfBand) {
      final halfK = (kerfMm / mmW) * pxW * 3.5;
      final offset = Offset(math.cos(perp) * halfK, math.sin(perp) * halfK);
      final poly = Path()
        ..moveTo(p1Px.dx - offset.dx, p1Px.dy - offset.dy)
        ..lineTo(p2Px.dx - offset.dx, p2Px.dy - offset.dy)
        ..lineTo(p2Px.dx + offset.dx, p2Px.dy + offset.dy)
        ..lineTo(p1Px.dx + offset.dx, p1Px.dy + offset.dy)
        ..close();
      canvas.drawPath(
        poly,
        Paint()..color = AppPalette.a(AppPalette.primaryContainer, 0.14),
      );
      final borderPaint = Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.8)
        ..strokeWidth = 1;
      _dash(canvas, p1Px - offset, p2Px - offset, borderPaint, 3, 3);
      _dash(canvas, p1Px + offset, p2Px + offset, borderPaint, 3, 3);
    }

    // 2. Ortho Guides (Amber dashed)
    final orthoPaint = Paint()
      ..color = AppPalette.a(AppPalette.statusWarning, 0.65)
      ..strokeWidth = 1.2;
    final corner = Offset(p2Px.dx, p1Px.dy);
    _dash(canvas, p1Px, corner, orthoPaint, 3, 3);
    _dash(canvas, corner, p2Px, orthoPaint, 3, 3);

    // 3. Polar Ray
    if (polarRayEndPx != null) {
      _dash(
        canvas,
        p1Px,
        polarRayEndPx!,
        Paint()
          ..color = AppPalette.a(AppPalette.primaryContainer, 0.9)
          ..strokeWidth = 1.2,
        4,
        4,
      );
    }

    // 4. Perpendicular Leader Ticks
    final tick = Offset(math.cos(perp) * 9, math.sin(perp) * 9);
    final tickPaint = Paint()
      ..color = AppPalette.a(AppPalette.primaryContainer, 0.85)
      ..strokeWidth = 1.5;
    canvas.drawLine(p1Px - tick, p1Px + tick, tickPaint);
    canvas.drawLine(p2Px - tick, p2Px + tick, tickPaint);

    // 5. Main Glowing Dashed Tape Line
    _dash(
      canvas,
      p1Px,
      p2Px,
      Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.35)
        ..strokeWidth = 6
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      6,
      4,
    );
    _dash(
      canvas,
      p1Px,
      p2Px,
      Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2.2,
      6,
      4,
    );

    // 5b. Pointing leader line to external Caliper Measure card
    if (cardAnchorPx != null) {
      final midPx = Offset((p1Px.dx + p2Px.dx) / 2, (p1Px.dy + p2Px.dy) / 2);
      canvas.drawCircle(
        midPx,
        3.5,
        Paint()..color = AppPalette.primaryContainer,
      );
      _dash(
        canvas,
        midPx,
        cardAnchorPx!,
        Paint()
          ..color = AppPalette.a(AppPalette.primaryContainer, 0.85)
          ..strokeWidth = 1.4,
        4,
        3,
      );
    }

    // 6. OSNAP Magnet Indicator
    if (snappedPx != null) {
      canvas.save();
      canvas.translate(snappedPx!.dx, snappedPx!.dy);
      canvas.drawCircle(
        Offset.zero,
        10,
        Paint()
          ..color = AppPalette.statusWarning
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      canvas.rotate(math.pi / 4);
      canvas.drawRect(
        const Rect.fromLTWH(-5, -5, 10, 10),
        Paint()
          ..color = AppPalette.primaryContainer
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      canvas.restore();
    }
  }

  void _dash(
    Canvas canvas,
    Offset a,
    Offset b,
    Paint paint,
    double dash,
    double gap,
  ) {
    final d = (b - a).distance;
    if (d == 0) return;
    final dir = (b - a) / d;
    double t = 0;
    while (t < d) {
      canvas.drawLine(a + dir * t, a + dir * math.min(t + dash, d), paint);
      t += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_CaliperTapePainter old) =>
      old.p1Px != p1Px ||
      old.p2Px != p2Px ||
      old.kerfMm != kerfMm ||
      old.showKerfBand != showKerfBand ||
      old.cardAnchorPx != cardAnchorPx ||
      old.snappedPx != snappedPx ||
      old.polarRayEndPx != polarRayEndPx;
}
