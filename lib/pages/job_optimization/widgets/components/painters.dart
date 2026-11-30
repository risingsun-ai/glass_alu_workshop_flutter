import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';

/// Dashed line painter — port of `stroke-dasharray` used throughout the
/// source (callout leader lines `4,2`, osnap rings `2,2`, dashed pane
/// borders `6,4`).
class DashedLinePainter extends CustomPainter {
  const DashedLinePainter({
    required this.color,
    this.strokeWidth = 1,
    this.dash = 4,
    this.gap = 2,
    this.points = const [],
    this.from,
    this.to,
  });

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  /// Polyline vertices; if non-empty, these are drawn instead of
  /// [from]→[to].
  final List<Offset> points;

  /// Simple two-point line used when [points] is empty.
  final Offset? from;
  final Offset? to;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final path = points.isNotEmpty ? points : [from, to];
    for (var i = 0; i < path.length - 1; i++) {
      _dashedSegment(canvas, path[i]!, path[i + 1]!, paint);
    }
  }

  void _dashedSegment(Canvas canvas, Offset a, Offset b, Paint paint) {
    final dist = (b - a).distance;
    if (dist == 0) return;
    final dir = (b - a) / dist;
    double traveled = 0;
    while (traveled < dist) {
      final start = a + dir * traveled;
      final end = a + dir * math.min(traveled + dash, dist);
      canvas.drawLine(start, end, paint);
      traveled += dash + gap;
    }
  }

  @override
  bool shouldRepaint(DashedLinePainter old) =>
      old.color != color ||
      old.strokeWidth != strokeWidth ||
      old.dash != dash ||
      old.gap != gap ||
      old.points.length != points.length;
}

/// `salvage-hatch` — repeating −45° stripes over a translucent green base,
/// used on REM_410 salvage panes (`repeating-linear-gradient`).
class HatchPainter extends CustomPainter {
  const HatchPainter({
    this.base = AppPalette.hatchBase,
    this.stripe = AppPalette.hatchStripe,
    this.spacing = 8,
    this.strokeWidth = 3,
    this.angle = -math.pi / 4, // −45°
  });

  final Color base;
  final Color stripe;
  final double spacing;
  final double strokeWidth;
  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = base);

    final stripePaint = Paint()
      ..color = stripe
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    final diag = math.sqrt(size.width * size.width + size.height * size.height);
    final cos = math.cos(angle);
    final sin = math.sin(angle);
    final normal = Offset(-sin, cos);

    final center = Offset(size.width / 2, size.height / 2);
    final count = (diag / spacing).ceil() * 2;

    for (var i = -count; i <= count; i++) {
      final offset = normal * (i * spacing);
      final mid = center + offset;
      final along = Offset(cos, sin) * diag;
      canvas.drawLine(mid - along, mid + along, stripePaint);
    }
  }

  @override
  bool shouldRepaint(HatchPainter old) =>
      old.base != base ||
      old.stripe != stripe ||
      old.spacing != spacing ||
      old.strokeWidth != strokeWidth;
}

/// Blueprint grid backdrop — minor 10px white/2.5% lines + major 50px
/// cyan/6% lines (the bed's `background-image` grid).
class BlueprintGridPainter extends CustomPainter {
  const BlueprintGridPainter({
    this.minorStep = 10,
    this.majorStep = 50,
    this.origin = Offset.zero,
  });

  final double minorStep;
  final double majorStep;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    final minor = Paint()
      ..color = AppPalette.gridMinor
      ..strokeWidth = 1;
    final major = Paint()
      ..color = AppPalette.gridMajor
      ..strokeWidth = 1;

    final startX = origin.dx % minorStep;
    for (double x = startX; x < size.width; x += minorStep) {
      final isMajor = ((x - origin.dx) % majorStep).abs() < 0.01;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        isMajor ? major : minor,
      );
    }

    final startY = origin.dy % minorStep;
    for (double y = startY; y < size.height; y += minorStep) {
      final isMajor = ((y - origin.dy) % majorStep).abs() < 0.01;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        isMajor ? major : minor,
      );
    }
  }

  @override
  bool shouldRepaint(BlueprintGridPainter old) =>
      old.minorStep != minorStep ||
      old.majorStep != majorStep ||
      old.origin != origin;
}

/// Selection marching-ants outline around a selected piece
/// (`stroke-dasharray 4,2` animated via `stroke-dashoffset`).
class MarchingAntsPainter extends CustomPainter {
  const MarchingAntsPainter({
    required this.rect,
    required this.color,
    this.phase = 0,
    this.dash = 4,
    this.gap = 2,
    this.strokeWidth = 1.5,
  });

  final Rect rect;
  final Color color;
  final double phase;
  final double dash;
  final double gap;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()..addRect(rect);
    final metrics = path.computeMetrics().first;
    final total = metrics.length;

    double traveled = -phase % (dash + gap);
    while (traveled < total) {
      final end = math.min(traveled + dash, total);
      canvas.drawPath(metrics.extractPath(traveled, end), paint);
      traveled += dash + gap;
    }
  }

  @override
  bool shouldRepaint(MarchingAntsPainter old) =>
      old.rect != rect ||
      old.color != color ||
      old.phase != phase ||
      old.dash != dash ||
      old.gap != gap;
}

/// Radial "cut head" comet glow painted under the moving head marker.
class CutHeadGlowPainter extends CustomPainter {
  const CutHeadGlowPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
        .createShader(rect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = shader
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(CutHeadGlowPainter old) =>
      old.color != color || old.radius != radius;
}
