import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';

/// Exact clone of the Stitch `Sheet Inventory & Offcuts` (`02cbf83160e74e41a0139998c9b7a99f`)
/// Subtle Obsidian Depth Glow background:
/// - `bg-surface` (`#131315`) base
/// - Top-left ambient cyan radial bloom (`#00F0FF` @ ~11% alpha)
/// - Top-right ambient violet radial bloom (`#B600F8` @ ~15% alpha)
class VitreousDepthBackground extends StatelessWidget {
  const VitreousDepthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, box) {
                  final w = box.maxWidth;
                  return Stack(
                    children: [
                      // Left Cyan Glow (`-top-10 left-1/4 w-96 h-32 bg-primary-container/10 blur-3xl`)
                      Positioned(
                        top: -56,
                        left: w * 0.16,
                        width: 460,
                        height: 220,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Color(0x1F00F0FF),
                                Color(0x0A00F0FF),
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),
                      // Right Violet Glow (`-top-6 right-1/4 w-80 h-32 bg-secondary-container/15 blur-3xl`)
                      Positioned(
                        top: -40,
                        right: w * 0.16,
                        width: 420,
                        height: 220,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Color(0x26B600F8),
                                Color(0x0DB600F8),
                                Colors.transparent,
                              ],
                              stops: [0.0, 0.45, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
