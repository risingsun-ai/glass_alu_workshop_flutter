import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_borders.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';

/// Glassmorphic panel — the universal container of the workbench
/// (`bg-[#0e0e13]/75 backdrop-blur-xl border border-glass-stroke rounded-lg`).
///
/// Variants mirror the source's panel recipes:
///  * [GlassPanelType.flat]     — plain glass card (no blur, `bg-[#121216]`)
///  * [GlassPanelType.floating] — header / toolbar (`/75` + blur-xl)
///  * [GlassPanelType.deep]     — bed + right panel (`bg-[#0c0c10]` + left shadow)
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.type = GlassPanelType.floating,
    this.padding,
    this.margin,
    this.radius,
    this.border,
    this.shadows,
    this.clipBehavior = Clip.antiAlias,
    this.alignment,
    this.width,
    this.height,
    this.decoration,
  });

  final Widget child;
  final GlassPanelType type;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? radius;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final Clip clipBehavior;
  final AlignmentGeometry? alignment;
  final double? width;
  final double? height;
  final BoxDecoration? decoration;

  @override
  Widget build(BuildContext context) {
    final radii = context.radii;
    final resolvedBorder = border ?? context.borders.glass;
    final resolvedShadows =
        shadows ?? (type == GlassPanelType.deep ? const [] : const []);

    final BoxDecoration base = switch (type) {
      GlassPanelType.flat => BoxDecoration(
        color: AppPalette.chromeCard,
        borderRadius: radius ?? BorderRadius.circular(radii.lg),
        border: resolvedBorder,
        boxShadow: resolvedShadows,
      ),
      GlassPanelType.floating => BoxDecoration(
        color: AppPalette.a(AppPalette.chromePanel, 0.75),
        borderRadius: radius ?? BorderRadius.circular(radii.lg),
        border: resolvedBorder,
        boxShadow: resolvedShadows,
      ),
      GlassPanelType.deep => BoxDecoration(
        color: AppPalette.chromePanelDeep,
        borderRadius: radius ?? BorderRadius.circular(radii.lg),
        border: resolvedBorder,
        boxShadow: resolvedShadows,
      ),
    };

    return Container(
      width: width,
      height: height,
      margin: margin,
      alignment: alignment,
      clipBehavior: clipBehavior,
      decoration: decoration ?? base,
      padding: padding ?? const EdgeInsets.all(12), // p-3 default
      child: child,
    );
  }
}

/// Which source recipe a [GlassPanel] follows.
enum GlassPanelType {
  /// `bg-[#121216] border border-glass-stroke` — KPI / stage cards.
  flat,

  /// `bg-[#0e0e13]/75 backdrop-blur-xl` — header, toolbar, pills.
  floating,

  /// `bg-[#0c0c10]` — sheet bed, right solver panel.
  deep,
}

/// Shorthand: `GlassPanel(type: GlassPanelType.flat, ...)`.
GlassPanel glassCard({
  required Widget child,
  EdgeInsetsGeometry padding = const EdgeInsets.all(10), // p-2.5
  BorderRadius? radius,
  List<BoxShadow>? shadows,
}) => GlassPanel(
  type: GlassPanelType.flat,
  padding: padding,
  radius: radius,
  shadows: shadows ?? const [], // shadow-sm added by caller if needed
  child: child,
);

/// A divider hairline (`border-t border-glass-stroke`).
class GlassDivider extends StatelessWidget {
  const GlassDivider({super.key, this.height = 1, this.indent = 0});

  final double height;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: EdgeInsets.only(left: indent),
      color: AppPalette.glassStroke,
    );
  }
}

/// Vertical hairline divider (`border-l border-glass-stroke`).
class GlassVDivider extends StatelessWidget {
  const GlassVDivider({super.key, this.width = 1, this.height});

  final double width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: AppPalette.glassStroke,
    );
  }
}

/// The universal spacing token for panel internals (`space-y-3` etc.).
class PanelGap extends StatelessWidget {
  const PanelGap({super.key, this.gap = 12, required this.child});

  final double gap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: gap),
      child: child,
    );
  }
}

/// Exposes [AppShadows] / [AppBorders] shorthand used by panel children.
extension PanelStyleX on BuildContext {
  AppShadows get glow => shadows;
  AppBorders get edge => borders;
}
