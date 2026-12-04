import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import '../models/optimization_models.dart';

/// Interactive CAD Viewport with Google Maps-style focal zoom, pan, hit-testing,
/// scale-invariant vector rendering, and metric scale bar HUD.
class CadCutMapCanvas extends StatefulWidget {
  final SheetPlanModel layout;
  final int visibleCutCount;
  final CutStage? stageFilter;
  final String? selectedPartId;
  final int? highlightedStripIdx;
  final int? highlightedBlockIdx;
  final ValueChanged<PlacedPartModel?> onPartSelected;
  final ValueChanged<ReusableOffcutModel?> onOffcutSelected;

  const CadCutMapCanvas({
    super.key,
    required this.layout,
    required this.visibleCutCount,
    this.stageFilter,
    this.selectedPartId,
    this.highlightedStripIdx,
    this.highlightedBlockIdx,
    required this.onPartSelected,
    required this.onOffcutSelected,
  });

  @override
  State<CadCutMapCanvas> createState() => _CadCutMapCanvasState();
}

class _CadCutMapCanvasState extends State<CadCutMapCanvas>
    with SingleTickerProviderStateMixin {
  /// Pixels per millimeter (`scale = 0.25` means 1000 mm = 250 logical px)
  double _scale = 0.22;
  Offset _pan = Offset.zero;
  Size _viewportSize = Size.zero;
  bool _hasInitializedFit = false;

  // Gesture tracking for Google Maps pinch-to-zoom + simultaneous pan
  double _baseScale = 0.22;
  Offset _basePan = Offset.zero;
  Offset _baseFocalPoint = Offset.zero;
  Offset? _lastTapPosition;
  Offset? _cursorWorldMm;

  late final AnimationController _zoomAnimController;
  Animation<double>? _scaleAnim;
  Animation<Offset>? _panAnim;

  static const double _minScale = 0.04;
  static const double _maxScale = 8.0;

  @override
  void initState() {
    super.initState();
    _zoomAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_scaleAnim != null && _panAnim != null) {
          setState(() {
            _scale = _scaleAnim!.value;
            _pan = _panAnim!.value;
          });
        }
      });
  }

  @override
  void didUpdateWidget(covariant CadCutMapCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layout.sequenceNum != widget.layout.sequenceNum &&
        _viewportSize != Size.zero) {
      _fitSheetToViewport(_viewportSize, animate: false);
    }
  }

  @override
  void dispose() {
    _zoomAnimController.dispose();
    super.dispose();
  }

  void _fitSheetToViewport(Size size, {bool animate = true}) {
    if (size.width <= 0 || size.height <= 0) return;
    const double paddingPx = 56.0;
    final double availW = math.max(50.0, size.width - paddingPx * 2);
    final double availH = math.max(50.0, size.height - paddingPx * 2);

    final double scaleX = availW / widget.layout.rawWidthMm;
    final double scaleY = availH / widget.layout.rawHeightMm;
    final double targetScale = math.min(scaleX, scaleY).clamp(_minScale, _maxScale);

    final double sheetPxW = widget.layout.rawWidthMm * targetScale;
    final double sheetPxH = widget.layout.rawHeightMm * targetScale;
    final Offset targetPan = Offset(
      (size.width - sheetPxW) / 2.0,
      (size.height - sheetPxH) / 2.0,
    );

    if (animate) {
      _animateCameraTo(targetScale, targetPan);
    } else {
      setState(() {
        _scale = targetScale;
        _pan = targetPan;
      });
    }
  }

  void _zoomAtFocalPoint(double zoomFactor, Offset focalScreen, {bool animate = false}) {
    final double targetScale = (_scale * zoomFactor).clamp(_minScale, _maxScale);
    final double actualFactor = targetScale / _scale;
    final Offset targetPan = focalScreen - (focalScreen - _pan) * actualFactor;

    if (animate) {
      _animateCameraTo(targetScale, targetPan);
    } else {
      setState(() {
        _scale = targetScale;
        _pan = targetPan;
      });
    }
  }

  void _animateCameraTo(double targetScale, Offset targetPan) {
    _scaleAnim = Tween<double>(begin: _scale, end: targetScale).animate(
      CurvedAnimation(parent: _zoomAnimController, curve: Curves.easeOutCubic),
    );
    _panAnim = Tween<Offset>(begin: _pan, end: targetPan).animate(
      CurvedAnimation(parent: _zoomAnimController, curve: Curves.easeOutCubic),
    );
    _zoomAnimController.forward(from: 0.0);
  }

  Offset _screenToMachineMm(Offset screenPos) {
    final double worldX = (screenPos.dx - _pan.dx) / _scale;
    final double topDownY = (screenPos.dy - _pan.dy) / _scale;
    final double machineY = widget.layout.rawHeightMm - topDownY;
    return Offset(worldX, machineY);
  }

  void _handleTapAt(Offset screenPos) {
    final Offset mm = _screenToMachineMm(screenPos);

    for (final part in widget.layout.placedParts) {
      if (mm.dx >= part.xMm &&
          mm.dx <= part.xMm + part.widthMm &&
          mm.dy >= part.yMm &&
          mm.dy <= part.yMm + part.heightMm) {
        widget.onOffcutSelected(null);
        widget.onPartSelected(part);
        return;
      }
    }

    for (final offcut in widget.layout.reusableOffcuts) {
      if (mm.dx >= offcut.xMm &&
          mm.dx <= offcut.xMm + offcut.widthMm &&
          mm.dy >= offcut.yMm &&
          mm.dy <= offcut.yMm + offcut.heightMm) {
        widget.onPartSelected(null);
        widget.onOffcutSelected(offcut);
        return;
      }
    }

    widget.onPartSelected(null);
    widget.onOffcutSelected(null);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final Size newSize = Size(constraints.maxWidth, constraints.maxHeight);
        if (newSize != _viewportSize) {
          _viewportSize = newSize;
          if (!_hasInitializedFit && newSize.width > 0 && newSize.height > 0) {
            _hasInitializedFit = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _fitSheetToViewport(newSize, animate: false);
            });
          }
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            color: Theme.of(context).canvasColor,
            child: Stack(
              children: [
                Listener(
                  onPointerSignal: (event) {
                    if (event is PointerScrollEvent) {
                      final double factor = event.scrollDelta.dy < 0 ? 1.18 : 1 / 1.18;
                      _zoomAtFocalPoint(factor, event.localPosition);
                    }
                  },
                  child: MouseRegion(
                    onHover: (event) {
                      setState(() {
                        _cursorWorldMm = _screenToMachineMm(event.localPosition);
                      });
                    },
                    onExit: (_) => setState(() => _cursorWorldMm = null),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onScaleStart: (details) {
                        _zoomAnimController.stop();
                        _baseScale = _scale;
                        _basePan = _pan;
                        _baseFocalPoint = details.localFocalPoint;
                      },
                      onScaleUpdate: (details) {
                        setState(() {
                          final double nextScale =
                              (_baseScale * details.scale).clamp(_minScale, _maxScale);
                          final double ratio = nextScale / _baseScale;
                          _scale = nextScale;
                          _pan = details.localFocalPoint -
                              (_baseFocalPoint - _basePan) * ratio;
                        });
                      },
                      onTapDown: (details) => _lastTapPosition = details.localPosition,
                      onTap: () {
                        if (_lastTapPosition != null) {
                          _handleTapAt(_lastTapPosition!);
                        }
                      },
                      onDoubleTap: () {
                        final focal = _lastTapPosition ??
                            Offset(_viewportSize.width / 2, _viewportSize.height / 2);
                        _zoomAtFocalPoint(2.0, focal, animate: true);
                      },
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: _CadSheetPainter(
                          layout: widget.layout,
                          scale: _scale,
                          pan: _pan,
                          visibleCutCount: widget.visibleCutCount,
                          stageFilter: widget.stageFilter,
                          selectedPartId: widget.selectedPartId,
                          highlightedStripIdx: widget.highlightedStripIdx,
                          highlightedBlockIdx: widget.highlightedBlockIdx,
                        ),
                      ),
                    ),
                  ),
                ),

                // Top-Left CAD Coordinate & Zoom Readout HUD
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B).withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'ZOOM: ${(_scale * 400).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Color(0xFF38BDF8),
                            fontFamily: 'monospace',
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_cursorWorldMm != null) ...[
                          const SizedBox(width: 12),
                          Text(
                            'X: ${_cursorWorldMm!.dx.toStringAsFixed(1)} mm  '
                            'Y: ${_cursorWorldMm!.dy.toStringAsFixed(1)} mm',
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontFamily: 'monospace',
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom-Left Google Maps Style Dynamic Metric Scale Bar
                Positioned(
                  bottom: 14,
                  left: 14,
                  child: _DynamicScaleBar(pixelsPerMm: _scale),
                ),

                // Bottom-Right Google Maps Style Zoom Controls (+ / - / Fit)
                Positioned(
                  bottom: 14,
                  right: 14,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MapControlButton(
                        icon: Icons.add,
                        tooltip: AppLocalizations.of(context).cadZoomInTooltip,
                        onPressed: () => _zoomAtFocalPoint(
                          1.45,
                          Offset(_viewportSize.width / 2, _viewportSize.height / 2),
                          animate: true,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        icon: Icons.remove,
                        tooltip: AppLocalizations.of(context).cadZoomOutTooltip,
                        onPressed: () => _zoomAtFocalPoint(
                          1 / 1.45,
                          Offset(_viewportSize.width / 2, _viewportSize.height / 2),
                          animate: true,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _MapControlButton(
                        icon: Icons.crop_free,
                        tooltip: AppLocalizations.of(context).cadFitSheetTooltip,
                        onPressed: () => _fitSheetToViewport(_viewportSize, animate: true),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF1E293B),
      elevation: 4,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Tooltip(
          message: tooltip,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF475569)),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

class _DynamicScaleBar extends StatelessWidget {
  final double pixelsPerMm;
  const _DynamicScaleBar({required this.pixelsPerMm});

  @override
  Widget build(BuildContext context) {
    const List<double> niceStepsMm = [
      10, 20, 50, 100, 200, 250, 500, 1000, 2000, 5000
    ];
    double chosenMm = 500;
    for (final step in niceStepsMm) {
      final px = step * pixelsPerMm;
      if (px >= 65 && px <= 160) {
        chosenMm = step;
        break;
      }
    }
    final double barWidthPx = (chosenMm * pixelsPerMm).clamp(40.0, 220.0);
    final String label = chosenMm >= 1000
        ? '${(chosenMm / 1000).toStringAsFixed(chosenMm % 1000 == 0 ? 0 : 1)} m'
        : '${chosenMm.toStringAsFixed(0)} mm';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Container(
            width: barWidthPx,
            height: 6,
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(color: Colors.white, width: 2),
                right: BorderSide(color: Colors.white, width: 2),
                bottom: BorderSide(color: Colors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CadSheetPainter extends CustomPainter {
  final SheetPlanModel layout;
  final double scale;
  final Offset pan;
  final int visibleCutCount;
  final CutStage? stageFilter;
  final String? selectedPartId;
  final int? highlightedStripIdx;
  final int? highlightedBlockIdx;

  _CadSheetPainter({
    required this.layout,
    required this.scale,
    required this.pan,
    required this.visibleCutCount,
    required this.stageFilter,
    required this.selectedPartId,
    required this.highlightedStripIdx,
    required this.highlightedBlockIdx,
  });

  Offset _toScreen(double machineXMm, double machineYMm) {
    final double sx = pan.dx + machineXMm * scale;
    final double sy = pan.dy + (layout.rawHeightMm - machineYMm) * scale;
    return Offset(sx, sy);
  }

  Rect _rectToScreen(double xMm, double yMm, double wMm, double hMm) {
    final Offset topLeft = _toScreen(xMm, yMm + hMm);
    return Rect.fromLTWH(topLeft.dx, topLeft.dy, wMm * scale, hMm * scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    _drawBlueprintGrid(canvas, size);

    final Rect sheetRect =
        _rectToScreen(0, 0, layout.rawWidthMm, layout.rawHeightMm);

    canvas.drawRect(
      sheetRect,
      Paint()..color = const Color(0xFF1E293B),
    );
    _drawDiagonalHatch(canvas, sheetRect);
    canvas.drawRect(
      sheetRect,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    _drawDimensionCallouts(canvas, sheetRect);

    for (final offcut in layout.reusableOffcuts) {
      final Rect r = _rectToScreen(
        offcut.xMm,
        offcut.yMm,
        offcut.widthMm,
        offcut.heightMm,
      );
      canvas.drawRect(
        r,
        Paint()..color = const Color(0xFF064E3B).withValues(alpha: 0.72),
      );
      _drawDashedRect(
        canvas,
        r,
        Paint()
          ..color = const Color(0xFF34D399)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      if (r.width > 54 && r.height > 28) {
        _drawCenteredLabel(
          canvas,
          r,
          'OFFCUT\n${offcut.widthMm.toStringAsFixed(0)}×${offcut.heightMm.toStringAsFixed(0)}',
          const Color(0xFF6EE7B7),
          fontSize: 11,
          bold: true,
        );
      }
    }

    for (final part in layout.placedParts) {
      final Rect r = _rectToScreen(part.xMm, part.yMm, part.widthMm, part.heightMm);
      final bool isSelected = part.partId == selectedPartId;
      final bool isTreeHighlighted =
          (highlightedStripIdx != null &&
              part.stage1StripIdx == highlightedStripIdx &&
              (highlightedBlockIdx == null ||
                  part.stage2BlockIdx == highlightedBlockIdx));

      Color fillColor = const Color(0xFF0284C7).withValues(alpha: 0.30);
      Color borderColor = const Color(0xFF38BDF8);
      double borderWidth = 1.5;

      if (isSelected) {
        fillColor = const Color(0xFFFACC15).withValues(alpha: 0.35);
        borderColor = const Color(0xFFFACC15);
        borderWidth = 3.0;
      } else if (isTreeHighlighted) {
        fillColor = const Color(0xFFA855F7).withValues(alpha: 0.35);
        borderColor = const Color(0xFFD8B4FE);
        borderWidth = 2.5;
      }

      canvas.drawRect(r, Paint()..color = fillColor);
      canvas.drawRect(
        r,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = borderWidth,
      );

      if (r.width > 30 && r.height > 30) {
        final double tick = math.min(12.0, math.min(r.width, r.height) * 0.2);
        canvas.drawLine(
          Offset(r.left + 4, r.top + 4 + tick),
          Offset(r.left + 4 + tick, r.top + 4),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.35)
            ..strokeWidth = 1.2,
        );
      }

      if (r.width > 42 && r.height > 22) {
        final rotTag = part.rotated ? ' [90°]' : '';
        final text = r.height > 44
            ? '${part.partId}$rotTag\n${part.widthMm.toStringAsFixed(0)} × ${part.heightMm.toStringAsFixed(0)}'
            : part.partId;
        _drawCenteredLabel(
          canvas,
          r,
          text,
          Colors.white,
          fontSize: r.width > 110 ? 12.0 : 10.0,
          bold: true,
        );
      }
    }

    final int count = visibleCutCount.clamp(0, layout.orderedCutLines.length);
    for (int i = 0; i < count; i++) {
      final cut = layout.orderedCutLines[i];
      if (stageFilter != null && cut.stage != stageFilter) continue;

      final Offset p1 = _toScreen(cut.x1Mm, cut.y1Mm);
      final Offset p2 = _toScreen(cut.x2Mm, cut.y2Mm);
      final bool isLatest = (i == count - 1);
      final Color stageColor = Color(cut.stage.argbColor);

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = stageColor
          ..strokeWidth = isLatest ? 4.0 : 2.2
          ..strokeCap = StrokeCap.butt,
      );

      if (isLatest) {
        canvas.drawCircle(
          p2,
          9.0,
          Paint()..color = const Color(0xFFFACC15),
        );
        canvas.drawCircle(
          p2,
          9.0,
          Paint()
            ..color = const Color(0xFF0F172A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }

      if ((p1 - p2).distance > 36) {
        final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
        canvas.drawCircle(mid, 9.5, Paint()..color = stageColor);
        canvas.drawCircle(
          mid,
          9.5,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        _drawCenteredLabel(
          canvas,
          Rect.fromCenter(center: mid, width: 20, height: 20),
          '${i + 1}',
          Colors.white,
          fontSize: 9.5,
          bold: true,
        );
      }
    }
  }

  void _drawBlueprintGrid(Canvas canvas, Size size) {
    final double gridStepMm = scale > 0.45 ? 100.0 : 500.0;
    final double stepPx = gridStepMm * scale;
    if (stepPx < 12) return;

    final Paint gridPaint = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.65)
      ..strokeWidth = 1.0;

    final double startX = pan.dx % stepPx;
    for (double x = startX; x < size.width; x += stepPx) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final double startY = pan.dy % stepPx;
    for (double y = startY; y < size.height; y += stepPx) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  void _drawDiagonalHatch(Canvas canvas, Rect rect) {
    canvas.save();
    canvas.clipRect(rect);
    final Paint hatchPaint = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.45)
      ..strokeWidth = 1.0;

    const double spacing = 14.0;
    final double diag = rect.width + rect.height;
    for (double d = -rect.height; d < diag; d += spacing) {
      canvas.drawLine(
        Offset(rect.left + d, rect.top),
        Offset(rect.left + d - rect.height, rect.bottom),
        hatchPaint,
      );
    }
    canvas.restore();
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    const double dash = 6.0;
    const double gap = 4.0;
    void drawDashedLine(Offset a, Offset b) {
      final double total = (b - a).distance;
      if (total <= 0) return;
      final Offset dir = (b - a) / total;
      double dist = 0;
      while (dist < total) {
        final double next = math.min(dist + dash, total);
        canvas.drawLine(a + dir * dist, a + dir * next, paint);
        dist += dash + gap;
      }
    }

    drawDashedLine(rect.topLeft, rect.topRight);
    drawDashedLine(rect.topRight, rect.bottomRight);
    drawDashedLine(rect.bottomRight, rect.bottomLeft);
    drawDashedLine(rect.bottomLeft, rect.topLeft);
  }

  void _drawDimensionCallouts(Canvas canvas, Rect sheetRect) {
    _drawCenteredLabel(
      canvas,
      Rect.fromLTWH(sheetRect.left, sheetRect.bottom + 6, sheetRect.width, 20),
      '${layout.rawWidthMm.toStringAsFixed(1)} mm',
      const Color(0xFF94A3B8),
      fontSize: 11,
      bold: true,
    );

    canvas.save();
    final Offset leftCenter = Offset(sheetRect.left - 16, sheetRect.center.dy);
    canvas.translate(leftCenter.dx, leftCenter.dy);
    canvas.rotate(-math.pi / 2);
    _drawCenteredLabel(
      canvas,
      Rect.fromCenter(center: Offset.zero, width: sheetRect.height, height: 20),
      '${layout.rawHeightMm.toStringAsFixed(1)} mm',
      const Color(0xFF94A3B8),
      fontSize: 11,
      bold: true,
    );
    canvas.restore();
  }

  void _drawCenteredLabel(
    Canvas canvas,
    Rect bounds,
    String text,
    Color color, {
    double fontSize = 11.0,
    bool bold = false,
  }) {
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontFamily: 'monospace',
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          height: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      maxLines: 2,
      ellipsis: '…',
    )..layout(maxWidth: math.max(1.0, bounds.width - 6));

    final Offset offset = Offset(
      bounds.center.dx - tp.width / 2,
      bounds.center.dy - tp.height / 2,
    );
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _CadSheetPainter old) {
    return old.layout != layout ||
        old.scale != scale ||
        old.pan != pan ||
        old.visibleCutCount != visibleCutCount ||
        old.stageFilter != stageFilter ||
        old.selectedPartId != selectedPartId ||
        old.highlightedStripIdx != highlightedStripIdx ||
        old.highlightedBlockIdx != highlightedBlockIdx;
  }
}
