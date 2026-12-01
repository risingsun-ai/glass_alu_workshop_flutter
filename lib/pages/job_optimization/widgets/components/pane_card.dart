import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/painters.dart';
import 'package:glass_alu_workshop_flutter/theme/app_icon_spec.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/pane_status_style.dart';

/// A nested pane inside the CAD nest grid — exact port of the source's
/// `#pane-PANE_*` markup:
///   title row (mono bold + status icon / progress chip)
///   dims row (W/H/DIAG, top hairline)
///   footer row (cut time / energy)
/// styling resolved from [PaneStatus] × [CadMode] via [PaneStatusStyle].
class PaneCard extends StatefulWidget {
  const PaneCard({
    super.key,
    required this.id,
    required this.title,
    required this.widthMm,
    required this.heightMm,
    required this.status,
    this.diagMm,
    this.footerLeft,
    this.footerRight,
    this.progress,
    this.mode = CadMode.vector,
    this.selected = false,
    this.guillotineStageColor,
    this.overlayChild,
    this.salvageTitle,
    this.salvageDetail,
    this.salvageBadgeText,
    this.onTap,
  });

  final String id;
  final String title;
  final double widthMm;
  final double heightMm;
  final PaneStatus status;
  final double? diagMm;
  final String? footerLeft;
  final String? footerRight;

  /// 0..1 — shown as `CUTTING NN%` chip when non-null.
  final double? progress;

  final CadMode mode;
  final bool selected;
  final Color? guillotineStageColor;
  final Widget? overlayChild;
  final String? salvageTitle;
  final String? salvageDetail;
  final String? salvageBadgeText;
  final VoidCallback? onTap;

  @override
  State<PaneCard> createState() => _PaneCardState();
}

class _PaneCardState extends State<PaneCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final style = PaneStatusStyle.resolve(widget.status, widget.mode);
    final type = context.type;
    final spec = context.icons;

    // Base background: wireframe is transparent, shaded uses the opaque gradient
    // ladder, and vector/thermal use the translucent /10 tint so the stress
    // heatmap remains visible underneath in thermal mode.
    final Gradient? background = widget.mode == CadMode.wireframe
        ? null
        : widget.mode == CadMode.shaded
            ? PaneStatusStyle.shadedBackground(widget.status)
            : switch (widget.status) {
                PaneStatus.completed => _tint(AppPalette.statusAvailable, 0.10),
                PaneStatus.cutting => _tint(AppPalette.primaryContainer, 0.10),
                PaneStatus.queued => _tint(AppPalette.surfaceContainerHigh, 0.30),
                PaneStatus.salvage => _tint(AppPalette.statusAvailable, 0.05),
              };

    final stageColor = widget.guillotineStageColor;
    final List<BoxShadow> glow = widget.mode == CadMode.wireframe
        ? const []
        : [
            ...style.glow,
            if (widget.mode == CadMode.shaded)
              const BoxShadow(
                color: Color(0x99000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            if (widget.status == PaneStatus.cutting &&
                widget.mode == CadMode.vector)
              ...AppShadows.glow(AppPalette.primaryContainer, 20, opacity: 0.25),
            if (widget.selected) ...[
              const BoxShadow(color: AppPalette.primaryContainer, blurRadius: 1),
              ...AppShadows.glow(AppPalette.primaryContainer, 22, opacity: 0.45),
            ],
            if (stageColor != null)
              ...AppShadows.glow(stageColor, 18, opacity: 0.5),
            if (_hover && widget.status == PaneStatus.completed)
              ...AppShadows.glow(AppPalette.statusAvailable, 20, opacity: 0.3),
          ];

    final shadedBorder = widget.mode == CadMode.shaded
        ? switch (widget.status) {
            PaneStatus.completed => AppPalette.statusAvailable,
            PaneStatus.cutting => AppPalette.primaryContainer,
            _ => style.border,
          }
        : style.border;

    final borderColor = stageColor ??
        (widget.selected
            ? AppPalette.primaryContainer
            : (_hover && widget.status == PaneStatus.completed
                ? AppPalette.statusAvailable
                : shadedBorder));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: BoxDecoration(
            gradient: background,
            borderRadius: BorderRadius.circular(2), // rounded
            border: Border.all(
              color: borderColor,
              width: widget.mode == CadMode.wireframe ? 1.5 : style.borderWidth,
            ),
            boxShadow: glow,
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.status == PaneStatus.salvage &&
                  widget.mode != CadMode.wireframe &&
                  widget.mode != CadMode.shaded)
                const Positioned.fill(
                  child: CustomPaint(painter: HatchPainter()),
                ),
              if (widget.mode == CadMode.shaded)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 1,
                  child: ColoredBox(
                    color: AppPalette.a(AppPalette.onSurface, 0.12),
                  ),
                ),
              Padding(
                padding: widget.status == PaneStatus.salvage
                    ? const EdgeInsets.all(6)
                    : const EdgeInsets.all(12), // p-3
                child: widget.status == PaneStatus.salvage
                    ? _buildSalvageBody(context, style)
                    : _buildStandardBody(context, style, type, spec),
              ),
              if (widget.overlayChild != null) widget.overlayChild!,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSalvageBody(BuildContext context, PaneStatusStyle style) {
    final type = context.type;
    return LayoutBuilder(
      builder: (context, constraints) {
        final minDim = constraints.biggest.shortestSide;
        final iconSize = (minDim * 0.20).clamp(14.0, 24.0);
        final gap = (minDim * 0.04).clamp(2.0, 6.0);
        return Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth > 0 ? constraints.maxWidth : 120,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: iconSize,
                    color: style.titleColor,
                  ),
                  SizedBox(height: gap),
                  Text(
                    widget.salvageTitle ?? widget.title,
                    textAlign: TextAlign.center,
                    style: type.mono11Bold.copyWith(
                      color: style.titleColor,
                      height: 1.15,
                    ),
                  ),
                  if (widget.salvageDetail != null) ...[
                    SizedBox(height: gap * 0.6),
                    Text(
                      widget.salvageDetail!,
                      textAlign: TextAlign.center,
                      style: type.mono9.copyWith(color: style.metaColor),
                    ),
                  ],
                  if (widget.salvageBadgeText != null) ...[
                    SizedBox(height: gap),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.a(AppPalette.statusAvailable, 0.20),
                        borderRadius: BorderRadius.circular(2),
                        border: Border.all(
                          color: AppPalette.a(AppPalette.statusAvailable, 0.40),
                        ),
                      ),
                      child: Text(
                        widget.salvageBadgeText!,
                        style: type.mono9.copyWith(
                          color: AppPalette.statusAvailable,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStandardBody(
    BuildContext context,
    PaneStatusStyle style,
    AppTypography type,
    AppIconSpec spec,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
              // ── Title row ───────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono12Bold.copyWith(color: style.titleColor),
                    ),
                  ),
                  if (widget.progress != null)
                    Flexible(
                      child: _ProgressChip(
                        percent: (widget.progress! * 100).round(),
                        style: style,
                      ),
                    )
                  else if (widget.status == PaneStatus.completed)
                    Icon(
                      WorkbenchSymbols.verified,
                      size: 18,
                      color: style.titleColor,
                      fill: spec.fill,
                      weight: spec.weight,
                      grade: spec.grade,
                      opticalSize: spec.opticalSize,
                    )
                  else if (widget.status == PaneStatus.salvage)
                    Icon(
                      WorkbenchSymbols.playlistRemove,
                      size: 18,
                      color: style.titleColor,
                      fill: spec.fill,
                      weight: spec.weight,
                      grade: spec.grade,
                      opticalSize: spec.opticalSize,
                    ),
                ],
              ),

              // ── Dimensions row (top hairline) ──────────────────────────
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                padding: const EdgeInsets.only(top: 4), // pt-1
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: style.dividerColor, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'W: ${widget.widthMm.toStringAsFixed(0)} mm',
                        overflow: TextOverflow.ellipsis,
                        style: type.mono10.copyWith(color: style.metaColor),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        'H: ${widget.heightMm.toStringAsFixed(0)} mm',
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: type.mono10.copyWith(color: style.metaColor),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        widget.diagMm != null
                            ? 'DIAG: ${widget.diagMm!.toStringAsFixed(0)} mm'
                            : '1.746 m²',
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: type.mono10.copyWith(color: style.metaColor),
                      ),
                    ),
                  ],
                ),
              ),

              // ── Footer row ─────────────────────────────────────────────
              if (widget.footerLeft != null || widget.footerRight != null)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.footerLeft != null)
                      Flexible(
                        child: Text(
                          widget.footerLeft!,
                          overflow: TextOverflow.ellipsis,
                          style: type.mono10.copyWith(
                            color: style.metaColor.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    if (widget.footerLeft != null && widget.footerRight != null)
                      const SizedBox(width: 4),
                    if (widget.footerRight != null)
                      Flexible(
                        child: Text(
                          widget.footerRight!,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.right,
                          style: type.mono10Bold.copyWith(
                            color: style.titleColor,
                          ),
                        ),
                      ),
                  ],
                ),
      ],
    );
  }

  static Gradient _tint(Color c, double a) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppPalette.a(c, a), AppPalette.a(c, a)],
  );
}

class _ProgressChip extends StatelessWidget {
  const _ProgressChip({required this.percent, required this.style});

  final int percent;
  final PaneStatusStyle style;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final isCutting = style.titleColor == AppPalette.primaryContainer;

    final bg = isCutting
        ? AppPalette.a(AppPalette.primaryContainer, 0.20)
        : AppPalette.a(style.titleColor, 0.20);
    final fg = isCutting ? AppPalette.primary : style.titleColor;
    final border = isCutting
        ? AppPalette.a(AppPalette.primaryContainer, 0.40)
        : AppPalette.a(style.titleColor, 0.40);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: border),
      ),
      child: Text(
        'CUTTING $percent%',
        style: type.mono10Bold.copyWith(color: fg),
      ),
    );
  }
}
