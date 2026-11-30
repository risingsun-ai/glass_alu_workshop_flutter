import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_event.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_state.dart';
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
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _shaderController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _shaderController.dispose();
    super.dispose();
  }

  static Offset _mmToPx(double mmX, double mmY) {
    final px = (mmX / CadCanvasViewport.bedMmW) * CadCanvasViewport.bedPxW;
    final py =
        (1.0 - (mmY / CadCanvasViewport.bedMmH)) * CadCanvasViewport.bedPxH;
    return Offset(px, py);
  }

  static Offset _pxToMm(double px, double py) {
    final mmX = (px / CadCanvasViewport.bedPxW) * CadCanvasViewport.bedMmW;
    final mmY =
        (1.0 - (py / CadCanvasViewport.bedPxH)) * CadCanvasViewport.bedMmH;
    return Offset(mmX, mmY);
  }

  Offset? _globalToBedPx(Offset globalPosition, double scale) {
    final box = _bedKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    final dx = (globalPosition.dx - topLeft.dx) / scale;
    final dy = (globalPosition.dy - topLeft.dy) / scale;
    return Offset(dx, dy);
  }

  Offset _applyOsnap(double mmX, double mmY, bool snapEnabled) {
    if (!snapEnabled) {
      _snappedMm = null;
      return Offset(mmX, mmY);
    }
    for (final pt in _osnapPoints) {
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
        _polarRayEndPx = _mmToPx(snapped.dx, snapped.dy);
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
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy);
    final clampedX = rawMm.dx.clamp(0.0, CadCanvasViewport.bedMmW);
    final clampedY = rawMm.dy.clamp(0.0, CadCanvasViewport.bedMmH);
    final snapped = _applyOsnap(clampedX, clampedY, state.snapEnabled);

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
    if (bedPx.dx >= 0 &&
        bedPx.dx <= CadCanvasViewport.bedPxW &&
        bedPx.dy >= 0 &&
        bedPx.dy <= CadCanvasViewport.bedPxH) {
      context.read<WorkbenchBloc>().add(
            CalloutAdded(
              pxX: bedPx.dx.roundToDouble(),
              pxY: bedPx.dy.roundToDouble(),
            ),
          );
    }
  }

  void _handleBedTapUp(TapUpDetails details, WorkbenchState state) {
    if (state.activeTool != CadTool.measure) return;
    final bedPx = _globalToBedPx(details.globalPosition, state.cadScale);
    if (bedPx == null) return;
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy);
    final clampedX = rawMm.dx.clamp(0.0, CadCanvasViewport.bedMmW);
    final clampedY = rawMm.dy.clamp(0.0, CadCanvasViewport.bedMmH);
    final snapped = _applyOsnap(clampedX, clampedY, state.snapEnabled);
    context.read<WorkbenchBloc>().add(
          CaliperClickPlaced(
            mmX: snapped.dx.clamp(0.0, CadCanvasViewport.bedMmW),
            mmY: snapped.dy.clamp(0.0, CadCanvasViewport.bedMmH),
          ),
        );
  }

  void _dragTapeNode(bool isA, Offset globalPosition, WorkbenchState state) {
    final bedPx = _globalToBedPx(globalPosition, state.cadScale);
    if (bedPx == null) return;
    final rawMm = _pxToMm(bedPx.dx, bedPx.dy);
    final clampedX = rawMm.dx.clamp(0.0, CadCanvasViewport.bedMmW);
    final clampedY = rawMm.dy.clamp(0.0, CadCanvasViewport.bedMmH);
    final snapped = _applyOsnap(clampedX, clampedY, state.snapEnabled);
    final anchor = isA
        ? Offset(state.tapeP2.mmX, state.tapeP2.mmY)
        : Offset(state.tapeP1.mmX, state.tapeP1.mmY);
    final resolved = _applyOrthoOrPolar(
      targetMm: snapped,
      anchorMm: anchor,
      orthoEnabled: state.orthoEnabled,
    );
    context.read<WorkbenchBloc>().add(
          TapePointMoved(
            isA: isA,
            mmX: resolved.dx.clamp(0.0, CadCanvasViewport.bedMmW),
            mmY: resolved.dy.clamp(0.0, CadCanvasViewport.bedMmH),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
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
                final rawMm = _pxToMm(bedPx.dx, bedPx.dy);
                final clampedX = rawMm.dx.clamp(0.0, CadCanvasViewport.bedMmW);
                final clampedY = rawMm.dy.clamp(0.0, CadCanvasViewport.bedMmH);
                final snapped =
                    _applyOsnap(clampedX, clampedY, state.snapEnabled);
                context.read<WorkbenchBloc>().add(
                      CaliperClickPlaced(
                        mmX: snapped.dx.clamp(0.0, CadCanvasViewport.bedMmW),
                        mmY: snapped.dy.clamp(0.0, CadCanvasViewport.bedMmH),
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

  Widget _buildSheetBedWithRulers(
    BuildContext context,
    WorkbenchState state,
  ) {
    final type = context.type;
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      width: CadCanvasViewport.bedPxW,
      height: CadCanvasViewport.bedPxH,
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
                  for (final label in const [
                    '0',
                    '500',
                    '1000',
                    '1500',
                    '2000',
                    '2500',
                    '3000',
                  ])
                    Text(
                      label,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  Text(
                    '3210 mm [X]',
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
                  for (final label in const [
                    '0',
                    '500',
                    '1000',
                    '1500',
                    '2000',
                  ])
                    Text(
                      label,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  Text(
                    '2250 mm [Y]',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.primaryContainer),
                  ),
                ],
              ),
            ),
          ),

          // Primary Jumbo Glass Bed (#cad-sheet-bed)
          Container(
            key: _bedKey,
            width: CadCanvasViewport.bedPxW,
            height: CadCanvasViewport.bedPxH,
            decoration: BoxDecoration(
              color: AppPalette.a(AppPalette.chromePanelDeep, 0.95),
              borderRadius: BorderRadius.circular(2),
              border: Border.all(
                color: AppPalette.glassStroke,
                width: 2,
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

                // Layer 2: Rapid Traverse G00/G01 Toolpaths
                if (state.layerTraverse)
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _TraverseToolpathPainter(),
                      ),
                    ),
                  ),

                // Layer 3: Nested Glass Panes Matrix + Footer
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

                // Layer 4: Caliper Measure Tape & Kerf Band Overlay
                if (state.tapeVisible) ...[
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _CaliperTapePainter(
                          p1Px: _mmToPx(state.tapeP1.mmX, state.tapeP1.mmY),
                          p2Px: _mmToPx(state.tapeP2.mmX, state.tapeP2.mmY),
                          kerfMm: state.activeKerfWidth,
                          showKerfBand: state.kerfBandVisible,
                          snappedPx: _snappedMm == null
                              ? null
                              : _mmToPx(_snappedMm!.dx, _snappedMm!.dy),
                          polarRayEndPx: _polarRayEndPx,
                        ),
                      ),
                    ),
                  ),
                  _buildCaliperNodeHandle(
                    isA: true,
                    point: state.tapeP1,
                    state: state,
                  ),
                  _buildCaliperNodeHandle(
                    isA: false,
                    point: state.tapeP2,
                    state: state,
                  ),
                  _buildCaliperHudPill(context, state),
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
                              bedW: CadCanvasViewport.bedPxW,
                              bedH: CadCanvasViewport.bedPxH,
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
                          bedW: CadCanvasViewport.bedPxW,
                          bedH: CadCanvasViewport.bedPxH,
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

  Widget _buildCaliperNodeHandle({
    required bool isA,
    required TapePoint point,
    required WorkbenchState state,
  }) {
    final pos = _mmToPx(point.mmX, point.mmY);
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

  Widget _buildCaliperHudPill(BuildContext context, WorkbenchState state) {
    final p1 = _mmToPx(state.tapeP1.mmX, state.tapeP1.mmY);
    final p2 = _mmToPx(state.tapeP2.mmX, state.tapeP2.mmY);
    final midX = (p1.dx + p2.dx) / 2;
    final midY = math.max(50.0, (p1.dy + p2.dy) / 2 - 35);
    final type = context.type;
    final l10n = AppLocalizations.of(context);

    return Positioned(
      left: (midX - 118).clamp(8.0, CadCanvasViewport.bedPxW - 244),
      top: (midY - 62).clamp(8.0, CadCanvasViewport.bedPxH - 135),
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
  const _TraverseToolpathPainter();

  @override
  void paint(Canvas canvas, Size size) {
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
  bool shouldRepaint(_TraverseToolpathPainter old) => false;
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
    this.snappedPx,
    this.polarRayEndPx,
  });

  final Offset p1Px;
  final Offset p2Px;
  final double kerfMm;
  final bool showKerfBand;
  final Offset? snappedPx;
  final Offset? polarRayEndPx;

  @override
  void paint(Canvas canvas, Size size) {
    final angle = math.atan2(p2Px.dy - p1Px.dy, p2Px.dx - p1Px.dx);
    final perp = angle + math.pi / 2;

    // 1. Kerf Swath Corridor
    if (showKerfBand) {
      final halfK = (kerfMm / CadCanvasViewport.bedMmW) *
          CadCanvasViewport.bedPxW *
          3.5;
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
      old.snappedPx != snappedPx ||
      old.polarRayEndPx != polarRayEndPx;
}
