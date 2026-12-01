import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Proportional CAD-style blueprint preview for a [StockItemDto] (2D sheet or 1D bar).
class SheetFootprintPreview extends StatelessWidget {
  const SheetFootprintPreview({super.key, required this.item});

  final StockItemDto item;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;
    final accent = item.isRemnant
        ? AppPalette.statusAvailable
        : AppPalette.primaryContainer;

    return Container(
      height: 164,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppPalette.chromePanelDeep,
        borderRadius: radii.defaultBorder,
        border: Border.all(color: AppPalette.a(accent, 0.35)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _BlueprintPainter(
                widthMm: item.widthMm,
                heightMm: item.heightMm,
                isRemnant: item.isRemnant,
                accent: accent,
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppPalette.a(accent, 0.14),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppPalette.a(accent, 0.4)),
              ),
              child: Text(
                item.isRemnant ? 'QR REMNANT OFFCUT' : 'VIRGIN STOCK',
                style: type.mono10.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppPalette.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: AppPalette.glassStroke),
              ),
              child: Text(
                item.widthMm > 0 && item.heightMm > 0
                    ? '${item.widthMm.toStringAsFixed(0)} × ${item.heightMm.toStringAsFixed(0)} mm'
                    : 'UNIT / CONSUMABLE',
                style: type.mono11.copyWith(color: AppPalette.onSurface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlueprintPainter extends CustomPainter {
  _BlueprintPainter({
    required this.widthMm,
    required this.heightMm,
    required this.isRemnant,
    required this.accent,
  });

  final double widthMm;
  final double heightMm;
  final bool isRemnant;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0x14FFFFFF)
      ..strokeWidth = 1;
    const step = 18.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final safeW = widthMm <= 0 ? 1000.0 : widthMm;
    final safeH = heightMm <= 0 ? 1000.0 : heightMm;
    final availW = size.width * 0.68;
    final availH = size.height * 0.64;
    final scale = math.min(availW / safeW, availH / safeH);
    final rectW = (safeW * scale).clamp(32.0, availW);
    final rectH = (safeH * scale).clamp(24.0, availH);

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: rectW,
      height: rectH,
    );

    final fillPaint = Paint()..color = accent.withValues(alpha: 0.12);
    final strokePaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, strokePaint);

    if (isRemnant) {
      final hatchPaint = Paint()
        ..color = accent.withValues(alpha: 0.25)
        ..strokeWidth = 1;
      for (double dx = -rect.height; dx < rect.width; dx += 12) {
        final p1 = Offset(
          (rect.left + dx).clamp(rect.left, rect.right),
          rect.top,
        );
        final p2 = Offset(
          (rect.left + dx + rect.height).clamp(rect.left, rect.right),
          rect.bottom,
        );
        canvas.drawLine(p1, p2, hatchPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BlueprintPainter oldDelegate) =>
      oldDelegate.widthMm != widthMm ||
      oldDelegate.heightMm != heightMm ||
      oldDelegate.isRemnant != isRemnant;
}
