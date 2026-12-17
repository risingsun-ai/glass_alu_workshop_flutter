import 'package:flutter/material.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';

import '../../../theme/app_palette.dart';
import '../../../theme/app_typography.dart';

/// Proportional footprint diagram for a 2D sheet, 1D profile, or CNC remnant.
class SheetFootprintPreview extends StatelessWidget {
  const SheetFootprintPreview({
    super.key,
    this.item,
    this.remnant,
    this.widthMm,
    this.heightMm,
    this.lengthMm,
    this.stockUnitType,
    this.isRemnant,
    this.codeLabel,
  });

  final BranchInventoryDto? item;
  final RemnantDto? remnant;
  final double? widthMm;
  final double? heightMm;
  final double? lengthMm;
  final String? stockUnitType;
  final bool? isRemnant;
  final String? codeLabel;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final resolvedRemnant = isRemnant ?? (remnant != null);
    final w = widthMm ?? remnant?.widthMm ?? item?.widthMm ?? 0.0;
    final h = heightMm ?? remnant?.heightMm ?? item?.heightMm ?? 0.0;
    final l = lengthMm ?? remnant?.lengthMm ?? item?.lengthMm ?? 0.0;
    final unitType = stockUnitType ??
        item?.stockUnitType ??
        (w > 0 && h > 0 ? 'SHEET2D' : (l > 0 ? 'PROFILE1D' : 'PIECE_UNIT'));
    final label = codeLabel ?? remnant?.qrCode ?? item?.sku ?? '';
    final is1D = unitType == 'PROFILE1D' || (l > 0 && w == 0 && h == 0);
    final is2D = !is1D && w > 0 && h > 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppPalette.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: resolvedRemnant
              ? AppPalette.a(AppPalette.statusAvailable, 0.35)
              : AppPalette.glassStroke,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                is1D
                    ? Icons.straighten
                    : is2D
                        ? Icons.crop_free
                        : Icons.inventory_2_outlined,
                size: 14,
                color: resolvedRemnant
                    ? AppPalette.statusAvailable
                    : AppPalette.primaryContainer,
              ),
              const SizedBox(width: 6),
              Text(
                resolvedRemnant
                    ? 'QR REMNANT OFFCUT'
                    : (is1D
                        ? '1D PROFILE BAR'
                        : is2D
                            ? '2D SHEET FOOTPRINT'
                            : 'UNIT STOCK SPEC'),
                style: type.mono10Bold.copyWith(
                  color: resolvedRemnant
                      ? AppPalette.statusAvailable
                      : AppPalette.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                is2D
                    ? '${w.toStringAsFixed(0)} × ${h.toStringAsFixed(0)} mm'
                    : is1D
                        ? '${l.toStringAsFixed(0)} mm'
                        : unitType,
                style: type.mono10Bold.copyWith(color: AppPalette.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 112,
            child: CustomPaint(
              painter: _FootprintPainter(
                widthMm: w,
                heightMm: h,
                lengthMm: l,
                is1D: is1D,
                isRemnant: resolvedRemnant,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (is2D)
                      Text(
                        '${((w * h) / 1000000.0).toStringAsFixed(2)} m²',
                        style: type.mono12Bold.copyWith(
                          color: AppPalette.onSurface,
                        ),
                      ),
                    if (label.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        label,
                        style: type.mono10.copyWith(
                          color: AppPalette.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FootprintPainter extends CustomPainter {
  const _FootprintPainter({
    required this.widthMm,
    required this.heightMm,
    required this.lengthMm,
    required this.is1D,
    required this.isRemnant,
  });

  final double widthMm;
  final double heightMm;
  final double lengthMm;
  final bool is1D;
  final bool isRemnant;

  @override
  void paint(Canvas canvas, Size size) {
    final accent =
        isRemnant ? AppPalette.statusAvailable : AppPalette.primaryContainer;
    final fill = Paint()..color = AppPalette.a(accent, 0.10);
    final stroke = Paint()
      ..color = AppPalette.a(accent, 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    if (is1D) {
      final barRect = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: size.width * 0.86,
        height: 22,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(4)),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(barRect, const Radius.circular(4)),
        stroke,
      );
      return;
    }

    if (widthMm <= 0 || heightMm <= 0) {
      final box = Rect.fromCenter(
        center: Offset(size.width / 2, size.height / 2),
        width: 84,
        height: 64,
      );
      canvas.drawRect(box, fill);
      canvas.drawRect(box, stroke);
      return;
    }

    final scale = (size.width * 0.82 / widthMm)
        .clamp(0.0, size.height * 0.86 / heightMm);
    final drawW = (widthMm * scale).clamp(28.0, size.width * 0.9);
    final drawH = (heightMm * scale).clamp(24.0, size.height * 0.9);
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: drawW,
      height: drawH,
    );
    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, stroke);
  }

  @override
  bool shouldRepaint(covariant _FootprintPainter oldDelegate) =>
      oldDelegate.widthMm != widthMm ||
      oldDelegate.heightMm != heightMm ||
      oldDelegate.lengthMm != lengthMm ||
      oldDelegate.is1D != is1D ||
      oldDelegate.isRemnant != isRemnant;
}
