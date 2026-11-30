import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// CAD ruler strip — ticks + numeric labels along one edge of the viewport,
/// mirroring the source's top/left ruler strips (`tick` divs every N px).
class Ruler extends StatelessWidget {
  const Ruler({
    super.key,
    required this.length,
    this.orientation = Axis.horizontal,
    this.majorEvery = 50, // px between labeled ticks
    this.minorEvery = 10, // px between small ticks
    this.pixelsPerMm = 1,
    this.startMm = 0,
    this.height = 16,
  });

  /// Total length of the ruler in logical pixels.
  final double length;
  final Axis orientation;

  /// Spacing between labeled (major) ticks, in logical px.
  final double majorEvery;

  /// Spacing between unlabeled (minor) ticks, in logical px.
  final double minorEvery;

  /// Scale conversion for labels (px → mm).
  final double pixelsPerMm;

  /// Value (mm) at the ruler's origin.
  final double startMm;

  /// Thickness of the strip.
  final double height;

  @override
  Widget build(BuildContext context) {
    final type = context.type;

    return SizedBox(
      width: orientation == Axis.horizontal ? length : height,
      height: orientation == Axis.horizontal ? height : length,
      child: CustomPaint(
        painter: _RulerPainter(
          length: length,
          orientation: orientation,
          majorEvery: majorEvery,
          minorEvery: minorEvery,
          pixelsPerMm: pixelsPerMm,
          startMm: startMm,
          labelStyle: type.mono8.copyWith(color: AppPalette.outline),
          tickColor: AppPalette.a(AppPalette.outline, 0.6),
          majorTickColor: AppPalette.primaryContainer,
          backgroundColor: AppPalette.chromeHeader,
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  const _RulerPainter({
    required this.length,
    required this.orientation,
    required this.majorEvery,
    required this.minorEvery,
    required this.pixelsPerMm,
    required this.startMm,
    required this.labelStyle,
    required this.tickColor,
    required this.majorTickColor,
    required this.backgroundColor,
  });

  final double length;
  final Axis orientation;
  final double majorEvery;
  final double minorEvery;
  final double pixelsPerMm;
  final double startMm;
  final TextStyle labelStyle;
  final Color tickColor;
  final Color majorTickColor;
  final Color backgroundColor;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final minorPaint = Paint()
      ..color = tickColor
      ..strokeWidth = 1;
    final majorPaint = Paint()
      ..color = majorTickColor
      ..strokeWidth = 1;

    final horizontal = orientation == Axis.horizontal;
    final edge = horizontal ? size.height : size.width;

    for (double p = 0; p <= length; p += minorEvery) {
      final isMajor = (p % majorEvery).abs() < 0.001;
      final tickLen = isMajor ? edge * 0.65 : edge * 0.35;
      final a = horizontal ? Offset(p, edge) : Offset(edge, p);
      final b = horizontal
          ? Offset(p, edge - tickLen)
          : Offset(edge - tickLen, p);
      canvas.drawLine(a, b, isMajor ? majorPaint : minorPaint);

      if (isMajor) {
        final mm = startMm + p / pixelsPerMm;
        final tp = TextPainter(
          text: TextSpan(text: mm.toStringAsFixed(0), style: labelStyle),
          textDirection: TextDirection.ltr,
        )..layout();

        if (horizontal) {
          tp.paint(canvas, Offset(p + 2, 1));
        } else {
          canvas.save();
          canvas.translate(size.width - 1, p + 2);
          canvas.rotate(-3.141592653589793 / 2);
          tp.paint(canvas, Offset.zero);
          canvas.restore();
        }
      }
    }

    // Baseline hairline
    final basePaint = Paint()..color = AppPalette.glassStroke;
    canvas.drawLine(
      horizontal ? Offset(0, 0) : Offset(0, 0),
      horizontal ? Offset(size.width, 0) : Offset(0, size.height),
      basePaint,
    );
  }

  @override
  bool shouldRepaint(_RulerPainter old) =>
      old.length != length ||
      old.startMm != startMm ||
      old.pixelsPerMm != pixelsPerMm ||
      old.majorEvery != majorEvery ||
      old.minorEvery != minorEvery;
}
