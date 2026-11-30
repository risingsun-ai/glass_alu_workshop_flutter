import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_icon_spec.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';



/// Dimension callout badge — the HTML overlay chip pinned by double-click
/// on the bed:
/// `bg-[#0b0b0e]/95 border border-primary-container/80 rounded px-2.5 py-1
///  shadow-[0_0_15px_rgba(0,240,255,0.4)] backdrop-blur-md font-mono text-[10px]`
/// with a cyan dot, `DIM #N:` label, `POS(x, y mm)` value, and a close btn.
class CalloutBadge extends StatelessWidget {
  const CalloutBadge({
    super.key,
    required this.id,
    required this.index,
    required this.mmX,
    required this.mmY,
    this.onRemove,
  });

  final String id;
  final int index;
  final int mmX;
  final int mmY;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final shadows = context.shadows;
    final remove = onRemove;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppPalette.a(const Color(0xFF0B0B0E), 0.95),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: AppPalette.a(AppPalette.primaryContainer, 0.8),
        ),
        boxShadow: shadows.cyan15,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppPalette.primaryContainer,
              shape: BoxShape.circle,
              boxShadow: AppShadows.glow(AppPalette.primaryContainer, 6),
            ),
          ),
          const SizedBox(width: 6), // gap-1.5
          Text(
            'DIM #$index:',
            style: type.mono10Bold.copyWith(color: AppPalette.primaryContainer),
          ),
          const SizedBox(width: 6),
          Text(
            'POS($mmX, ${mmY}mm)',
            style: type.mono10.copyWith(color: AppPalette.primary),
          ),
          if (remove != null) ...[
            const SizedBox(width: 4), // ml-1
            _CloseButton(onTap: remove),
          ],
        ],
      ),
    );
  }
}

class _CloseButton extends StatefulWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_CloseButton> createState() => _CloseButtonState();
}

class _CloseButtonState extends State<_CloseButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final spec = context.icons;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Icon(
          Icons.close,
          size: 12,
          fill: spec.fill,
          weight: spec.weight,
          grade: spec.grade,
          opticalSize: spec.opticalSize,
          color: _hover ? AppPalette.error : AppPalette.outline,
        ),
      ),
    );
  }
}

/// Leader-line geometry for a callout (mirrors the SVG group in the source:
/// anchor circle + dashed osnap ring + 2-segment dashed polyline).
class CalloutGeometry {
  const CalloutGeometry({
    required this.anchorX,
    required this.anchorY,
    required this.shoulderX,
    required this.shoulderY,
    required this.endX,
    required this.badgeX,
    required this.badgeY,
  });

  final double anchorX;
  final double anchorY;
  final double shoulderX;
  final double shoulderY;
  final double endX;
  final double badgeX;
  final double badgeY;

  /// Exact port of `addDimensionCalloutAtPx` geometry rules.
  factory CalloutGeometry.fromAnchor({
    required double pxX,
    required double pxY,
    required double bedW,
    required double bedH,
  }) {
    final right = pxX > bedW / 2;
    final below = pxY > bedH / 2;
    final shoulderX = right ? pxX - 60 : pxX + 60;
    final badgeX = right ? pxX - 220 : pxX + 70;
    final shoulderY = below ? pxY - 40 : pxY + 40;
    return CalloutGeometry(
      anchorX: pxX,
      anchorY: pxY,
      shoulderX: shoulderX,
      shoulderY: shoulderY,
      endX: shoulderX + (right ? -20 : 20),
      badgeX: badgeX.clamp(10, 680),
      badgeY: shoulderY,
    );
  }
}

/// Paints a callout's leader line inside the callout SVG overlay
/// (dashed cyan polyline + solid anchor dot + dashed osnap ring).
class CalloutLeaderPainter extends CustomPainter {
  const CalloutLeaderPainter({required this.geometry});

  final CalloutGeometry geometry;

  @override
  void paint(Canvas canvas, Size size) {
    final cyan = AppPalette.primaryContainer;

    final anchorPaint = Paint()..color = cyan;
    canvas.drawCircle(
      Offset(geometry.anchorX, geometry.anchorY),
      3.5,
      anchorPaint,
    );

    // dashed osnap ring (stroke-dasharray 2,2)
    final ringPaint = Paint()
      ..color = cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    _drawDashedCircle(
      canvas,
      Offset(geometry.anchorX, geometry.anchorY),
      7,
      ringPaint,
    );

    // Leader polyline (stroke-dasharray 4,2)
    final linePaint = Paint()
      ..color = cyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    _drawDashedPath(
      canvas,
      [
        Offset(geometry.anchorX, geometry.anchorY),
        Offset(geometry.shoulderX, geometry.shoulderY),
        Offset(geometry.endX, geometry.shoulderY),
      ],
      linePaint,
      dash: 4,
      gap: 2,
    );
  }

  static void _drawDashedPath(
    Canvas canvas,
    List<Offset> points,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (var i = 0; i < points.length - 1; i++) {
      final a = points[i];
      final b = points[i + 1];
      final dist = (b - a).distance;
      if (dist == 0) continue;
      final dir = (b - a) / dist;
      double traveled = 0;
      while (traveled < dist) {
        final start = a + dir * traveled;
        final end = a + dir * (traveled + dash).clamp(0.0, dist);
        canvas.drawLine(start, end, paint);
        traveled += dash + gap;
      }
    }
  }

  static void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    const steps = 44;
    const twoPi = 2 * 3.141592653589793;
    for (var i = 0; i < steps; i++) {
      if (i.isOdd) continue;
      final a0 = (i / steps) * twoPi;
      final a1 = ((i + 1) / steps) * twoPi;
      final p0 = center + Offset(math.cos(a0), math.sin(a0)) * radius;
      final p1 = center + Offset(math.cos(a1), math.sin(a1)) * radius;
      canvas.drawLine(p0, p1, paint);
    }
  }

  @override
  bool shouldRepaint(CalloutLeaderPainter old) =>
      old.geometry.anchorX != geometry.anchorX ||
      old.geometry.anchorY != geometry.anchorY ||
      old.geometry.shoulderX != geometry.shoulderX ||
      old.geometry.shoulderY != geometry.shoulderY;
}
