import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/painters.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Shared obsidian-neon CAD blueprint & CNC laser-scan loading view used by
/// both `OptimizationPage` and the `/auth-loading` session check screen.
class WorkbenchLoadingView extends StatefulWidget {
  const WorkbenchLoadingView({
    super.key,
    this.title = 'SYNCHRONIZING 2D WORKBENCH',
    this.subtitle,
    this.stages = const [
      'FETCHING JOB GEOMETRY',
      'PARSING GUILLOTINE TREE',
      'COMPILING CNC TOOLPATH',
    ],
  });

  final String title;
  final String? subtitle;
  final List<String> stages;

  @override
  State<WorkbenchLoadingView> createState() => _WorkbenchLoadingViewState();
}

class _WorkbenchLoadingViewState extends State<WorkbenchLoadingView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      color: AppPalette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: BlueprintGridPainter(minorStep: 24, majorStep: 120),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.chromePanel, 0.94),
                  borderRadius: radii.lgBorder,
                  border: Border.all(
                    color: AppPalette.a(AppPalette.primaryContainer, 0.45),
                  ),
                  boxShadow: AppShadows.glow(
                    AppPalette.primaryContainer,
                    28,
                    opacity: 0.22,
                  ),
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = _controller.value;
                    final stages = widget.stages;
                    final stageIdx =
                        stages.isEmpty ? 0 : (t * stages.length).floor() % stages.length;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 220,
                          height: 132,
                          child: CustomPaint(
                            painter: _CadLoaderPainter(progress: t),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const StatusDot(
                              tone: StatusTone.cyan,
                              size: 7,
                              pulse: true,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  widget.title,
                                  style: type.mono12Bold.copyWith(
                                    color: AppPalette.primaryContainer,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            widget.subtitle!,
                            style: type.mono10.copyWith(
                              color: AppPalette.outline,
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: const LinearProgressIndicator(
                            minHeight: 4,
                            backgroundColor: AppPalette.chromeInset,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppPalette.primaryContainer,
                            ),
                          ),
                        ),
                        if (stages.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            alignment: WrapAlignment.center,
                            children: [
                              for (var i = 0; i < stages.length; i++)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: i == stageIdx
                                        ? AppPalette.a(
                                            AppPalette.primaryContainer,
                                            0.16,
                                          )
                                        : AppPalette.chromeInset,
                                    borderRadius: radii.xsBorder,
                                    border: Border.all(
                                      color: i == stageIdx
                                          ? AppPalette.primaryContainer
                                          : AppPalette.glassStroke,
                                    ),
                                  ),
                                  child: Text(
                                    stages[i],
                                    style: type.mono9.copyWith(
                                      color: i == stageIdx
                                          ? AppPalette.primary
                                          : AppPalette.outline,
                                      fontWeight: i == stageIdx
                                          ? FontWeight.w700
                                          : FontWeight.w400,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CadLoaderPainter extends CustomPainter {
  const _CadLoaderPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final sheetRect = Rect.fromLTWH(16, 12, size.width - 32, size.height - 24);
    canvas.drawRect(
      sheetRect,
      Paint()..color = AppPalette.chromePanelDeep,
    );
    canvas.drawRect(
      sheetRect,
      Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final panePaint = Paint()
      ..color = AppPalette.a(AppPalette.statusAvailable, 0.14)
      ..style = PaintingStyle.fill;
    final paneBorder = Paint()
      ..color = AppPalette.a(AppPalette.statusAvailable, 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final p1 = Rect.fromLTWH(
      sheetRect.left + 8,
      sheetRect.top + 8,
      sheetRect.width * 0.44,
      sheetRect.height * 0.52,
    );
    final p2 = Rect.fromLTWH(
      p1.right + 6,
      sheetRect.top + 8,
      sheetRect.width * 0.36,
      sheetRect.height * 0.52,
    );
    final p3 = Rect.fromLTWH(
      sheetRect.left + 8,
      p1.bottom + 6,
      sheetRect.width * 0.62,
      sheetRect.height * 0.28,
    );
    for (final r in [p1, p2, p3]) {
      canvas.drawRect(r, panePaint);
      canvas.drawRect(r, paneBorder);
    }

    final scanX = sheetRect.left + sheetRect.width * progress;
    final beamRect = Rect.fromLTWH(
      math.max(sheetRect.left, scanX - 24),
      sheetRect.top,
      math.min(24.0, scanX - sheetRect.left),
      sheetRect.height,
    );
    if (beamRect.width > 0) {
      canvas.drawRect(
        beamRect,
        Paint()
          ..shader = LinearGradient(
            colors: [
              Colors.transparent,
              AppPalette.a(AppPalette.primaryContainer, 0.28),
            ],
          ).createShader(beamRect),
      );
    }

    canvas.drawLine(
      Offset(scanX, sheetRect.top - 4),
      Offset(scanX, sheetRect.bottom + 4),
      Paint()
        ..color = AppPalette.primaryContainer
        ..strokeWidth = 2.0,
    );

    final headY = sheetRect.top +
        sheetRect.height * (0.5 + 0.35 * math.sin(progress * math.pi * 4));
    canvas.drawCircle(
      Offset(scanX, headY),
      6.0,
      Paint()
        ..color = AppPalette.a(AppPalette.primaryContainer, 0.35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawCircle(
      Offset(scanX, headY),
      3.0,
      Paint()..color = AppPalette.primary,
    );
  }

  @override
  bool shouldRepaint(_CadLoaderPainter old) => old.progress != progress;
}
