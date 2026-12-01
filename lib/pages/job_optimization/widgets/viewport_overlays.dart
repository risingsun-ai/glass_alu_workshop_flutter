import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_event.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/controls.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/icon_button_tool.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/control_styles.dart';
import 'package:glass_alu_workshop_flutter/theme/tool_button_style.dart';
import 'package:glass_alu_workshop_flutter/widgets/responsive_layout.dart';

/// Floating top command bar inside `#cad-viewport` (`G54`, `JUMBO`, `KERF`,
/// `BAND`, `TOOL`, `Clear Callouts`, `Esc`, `Reset Tape`, `Layers`).
class ViewportTopCommandBar extends StatelessWidget {
  const ViewportTopCommandBar({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // Left Group: Bed Datum, Jumbo, Kerf Presets, Band, Tool
        GlassPanel(
          padding: const EdgeInsets.all(4),
          radius: radii.lgBorder,
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.chromePanel, 0.95),
            borderRadius: radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
            boxShadow: context.shadows.lg,
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => bloc.add(const BedOriginReset()),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: _DatumChip(
                      dotColor: AppPalette.statusWarning,
                      label: l10n.g54Label,
                      sublabel: '0.0, 0.0',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => bloc.add(const CadViewReset()),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: _DatumChip(
                      dotColor: AppPalette.statusAvailable,
                      label: l10n.jumboLabel,
                      sublabel: state.activeSheet != null
                          ? '${state.activeSheet!.rawWidthMm.toStringAsFixed(0)}×${state.activeSheet!.rawHeightMm.toStringAsFixed(0)}'
                          : '3210×2250',
                      trailing: state.activeSheet != null
                          ? '${state.activeSheet!.utilizationPct.toStringAsFixed(1)}%'
                          : '97.2%',
                      trailingColor: AppPalette.statusAvailable,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: GlassVDivider(height: 14),
                ),
                const Icon(
                  Icons.tune,
                  size: 13,
                  color: AppPalette.statusWarning,
                ),
                const SizedBox(width: 4),
                Text(
                  l10n.kerfLabel,
                  style: type.mono10Bold.copyWith(color: AppPalette.outline),
                ),
                const SizedBox(width: 4),
                _KerfChip(
                  label: '0.8mm',
                  active: (state.activeKerfWidth - 0.8).abs() < 0.05,
                  onTap: () => bloc.add(const KerfPresetSet(0.8)),
                ),
                _KerfChip(
                  label: '1.2mm',
                  active: (state.activeKerfWidth - 1.2).abs() < 0.05,
                  onTap: () => bloc.add(const KerfPresetSet(1.2)),
                ),
                _KerfChip(
                  label: l10n.kerfStd,
                  active: (state.activeKerfWidth - 1.8).abs() < 0.05,
                  onTap: () => bloc.add(const KerfPresetSet(1.8)),
                ),
                _KerfChip(
                  label: '2.4mm',
                  active: (state.activeKerfWidth - 2.4).abs() < 0.05,
                  onTap: () => bloc.add(const KerfPresetSet(2.4)),
                ),
                _KerfChip(
                  label: l10n.kerfCustom,
                  dashed: true,
                  active: ![0.8, 1.2, 1.8, 2.4]
                      .any((v) => (state.activeKerfWidth - v).abs() < 0.05),
                  onTap: () => bloc.add(const CustomKerfRequested()),
                ),
                const SizedBox(width: 4),
                _BandTogglePill(
                  on: state.kerfBandVisible,
                  label: state.kerfBandVisible ? l10n.bandOn : l10n.bandOff,
                  onTap: () => bloc.add(const KerfBandToggled()),
                ),
                if (context.isDesktop) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: GlassVDivider(height: 14),
                  ),
                  const Icon(
                    Icons.precision_manufacturing,
                    size: 13,
                    color: AppPalette.primaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.toolHeadLabel,
                    style: type.mono10Bold.copyWith(color: AppPalette.outline),
                  ),
                  const SizedBox(width: 4),
                  GestureDetector(
                    onTap: () => bloc.add(const CmmDialogToggled()),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppPalette.primaryContainer,
                          borderRadius: radii.xsBorder,
                          boxShadow: AppShadows.glow(
                            AppPalette.primaryContainer,
                            10,
                            opacity: 0.4,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppPalette.onCyan,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.toolHeadName,
                              style: type.mono10Bold
                                  .copyWith(color: AppPalette.onCyan),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Right Group: Clear Callouts, Esc, Reset Tape, Layers
        GlassPanel(
          padding: const EdgeInsets.all(4),
          radius: radii.lgBorder,
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.chromePanel, 0.95),
            borderRadius: radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
            boxShadow: context.shadows.lg,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _BarActionBtn(
                icon: Icons.playlist_remove,
                iconColor: AppPalette.error,
                label: context.isPhone ? null : l10n.clearCallouts,
                onTap: () => bloc.add(const CalloutsCleared()),
              ),
              _BarActionBtn(
                icon: Icons.backspace_outlined,
                label: l10n.escLabel,
                onTap: () => bloc.add(const MeasureCleared()),
              ),
              _BarActionBtn(
                icon: Icons.refresh,
                iconColor: AppPalette.primaryContainer,
                label: context.isPhone ? null : l10n.resetTape,
                labelColor: AppPalette.primaryContainer,
                onTap: () => bloc.add(const DefaultTapeReset()),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: GlassVDivider(height: 14),
              ),
              GestureDetector(
                onTap: () => bloc.add(const LayersDropdownToggled()),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainer,
                      borderRadius: radii.xsBorder,
                      border: Border.all(
                        color: state.layersMenuOpen
                            ? AppPalette.primaryContainer
                            : AppPalette.glassStroke,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.layers,
                          size: 14,
                          color: AppPalette.primaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.layersButton,
                          style: type.mono11
                              .copyWith(color: AppPalette.onSurface),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.expand_more,
                          size: 12,
                          color: AppPalette.outline,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Floating Layers Dropdown Menu (`cadLayersMenu`).
class LayersDropdownMenu extends StatelessWidget {
  const LayersDropdownMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return GlassPanel(
      width: 240,
      padding: const EdgeInsets.all(10),
      radius: radii.lgBorder,
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromePanelDeep, 0.98),
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: context.shadows.xxl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 6),
            margin: const EdgeInsets.only(bottom: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.viewportLayersTitle.toUpperCase(),
                  style: type.mono10Bold.copyWith(color: AppPalette.outline),
                ),
                Text(
                  l10n.layersActiveCount(state.activeLayersCount),
                  style:
                      type.mono9.copyWith(color: AppPalette.primaryContainer),
                ),
              ],
            ),
          ),
          GlowCheckTile(
            label: l10n.layerSuctionGrid,
            tone: AppPalette.statusAvailable,
            value: state.layerSuction,
            onChanged: (v) =>
                bloc.add(LayerToggled(CadLayer.suction, visible: v ?? false)),
          ),
          GlowCheckTile(
            label: l10n.layerKerfSwath,
            tone: AppPalette.statusWarning,
            value: state.kerfBandVisible,
            onChanged: (v) =>
                bloc.add(LayerToggled(CadLayer.kerf, visible: v ?? false)),
          ),
          GlowCheckTile(
            label: l10n.layerRapidTraverse,
            tone: AppPalette.neonAmber,
            value: state.layerTraverse,
            onChanged: (v) =>
                bloc.add(LayerToggled(CadLayer.traverse, visible: v ?? false)),
          ),
          GlowCheckTile(
            label: l10n.layerRemnants,
            tone: AppPalette.statusAvailable,
            value: state.layerRemnants,
            onChanged: (v) =>
                bloc.add(LayerToggled(CadLayer.remnants, visible: v ?? false)),
          ),
          GlowCheckTile(
            label: l10n.layerDimensionCallouts,
            tone: AppPalette.primaryContainer,
            value: state.calloutsVisible,
            onChanged: (v) =>
                bloc.add(LayerToggled(CadLayer.callouts, visible: v ?? false)),
          ),
          const Divider(color: AppPalette.glassStroke, height: 10),
          GlowCheckTile(
            label: l10n.layerStressHeatmap,
            tone: AppPalette.statusOccupied,
            value: state.stressShaderActive,
            onChanged: (v) =>
                bloc.add(StressLayerToggled(v ?? false)),
          ),
        ],
      ),
    );
  }
}

/// Left Floating CAD Toolbar Palette (10 interactive tools).
class LeftCadToolPalette extends StatelessWidget {
  const LeftCadToolPalette({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final radii = context.radii;

    return GlassPanel(
      padding: const EdgeInsets.all(6),
      radius: radii.lgBorder,
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromePanel, 0.90),
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: context.shadows.toolbar,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButtonTool(
            icon: Icons.near_me_outlined,
            tooltip: l10n.toolSelectTooltip,
            state: state.activeTool == CadTool.select
                ? ToolButtonState.activeCyan
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const ToolSelected(CadTool.select)),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.pan_tool_outlined,
            tooltip: l10n.toolPanTooltip,
            state: state.activeTool == CadTool.pan
                ? ToolButtonState.activeCyan
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const ToolSelected(CadTool.pan)),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.straighten,
            tooltip: l10n.toolMeasureTooltip,
            state: state.activeTool == CadTool.measure
                ? ToolButtonState.activeCyan
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const ToolSelected(CadTool.measure)),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.content_cut,
            tooltip: l10n.toolKerfTooltip,
            state: state.kerfBandVisible
                ? ToolButtonState.activeAmber
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const KerfBandToggled()),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.safety_divider,
            tooltip: l10n.toolGuillotineTooltip,
            state: switch (state.guillotineStage) {
              1 => ToolButtonState.stageAmber,
              2 => ToolButtonState.stageCyan,
              3 => ToolButtonState.stageGreen,
              _ => ToolButtonState.idle,
            },
            onPressed: () => bloc.add(const GuillotineStageCycled()),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(width: 24, child: GlassDivider()),
          ),
          IconButtonTool(
            icon: Icons.filter_center_focus,
            tooltip: l10n.toolFitExtentsTooltip,
            state: ToolButtonState.idle,
            onPressed: () => bloc.add(const CadViewReset()),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.control_camera,
            tooltip: l10n.toolSnapTooltip,
            state: state.snapEnabled
                ? ToolButtonState.activeSurface
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const SnapToggled()),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.square_foot,
            tooltip: l10n.toolOrthoTooltip,
            state: state.orthoEnabled
                ? ToolButtonState.activeWarningSurface
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const OrthoToggled()),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.colorize,
            tooltip: l10n.toolCmmTooltip,
            state: state.cmmDialogOpen
                ? ToolButtonState.activeCyan
                : ToolButtonState.idle,
            onPressed: () => bloc.add(const CmmDialogToggled()),
          ),
          const SizedBox(height: 4),
          IconButtonTool(
            icon: Icons.my_location,
            tooltip: l10n.toolOriginTooltip,
            state: ToolButtonState.accentCyan,
            onPressed: () => bloc.add(const BedOriginReset()),
          ),
        ],
      ),
    );
  }
}

/// Bottom-left Origin, Scale & OSNAP/ORTHO/POLAR HUD Pill.
class BottomLeftCoordinateHud extends StatelessWidget {
  const BottomLeftCoordinateHud({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      radius: radii.lgBorder,
      decoration: BoxDecoration(
        color: AppPalette.a(AppPalette.chromePanel, 0.90),
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
        boxShadow: context.shadows.xl,
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RichText(
            text: TextSpan(
              style: type.mono11.copyWith(color: AppPalette.outline),
              children: [
                const TextSpan(text: 'X: '),
                TextSpan(
                  text: '${state.hudMmX.toStringAsFixed(2)} mm',
                  style: const TextStyle(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          RichText(
            text: TextSpan(
              style: type.mono11.copyWith(color: AppPalette.outline),
              children: [
                const TextSpan(text: 'Y: '),
                TextSpan(
                  text: '${state.hudMmY.toStringAsFixed(2)} mm',
                  style: const TextStyle(
                    color: AppPalette.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (!context.isPhone) ...[
            const GlassVDivider(height: 14),
            RichText(
              text: TextSpan(
                style: type.mono11.copyWith(color: AppPalette.outline),
                children: [
                  const TextSpan(text: 'Scale: '),
                  TextSpan(
                    text: state.scalePercent,
                    style: const TextStyle(
                      color: AppPalette.primaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const GlassVDivider(height: 14),
            _HudModeBadge(
              label: state.snapEnabled ? l10n.osnapOn : l10n.osnapOff,
              active: state.snapEnabled,
              activeColor: AppPalette.statusAvailable,
              onTap: () => bloc.add(const SnapToggled()),
            ),
            _HudModeBadge(
              label: state.orthoEnabled ? l10n.orthoOn : l10n.orthoOff,
              active: state.orthoEnabled,
              activeColor: AppPalette.statusWarning,
              onTap: () => bloc.add(const OrthoToggled()),
            ),
            Text(
              'POLAR: ${state.tapeAngle.toStringAsFixed(1)}°',
              style: type.mono10.copyWith(color: AppPalette.primaryContainer),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom-right Stress Legend & Zoom Engine Controls.
class BottomRightControlsHud extends StatelessWidget {
  const BottomRightControlsHud({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // Stress/Yield Heatmap Legend
        if (!context.isPhone)
          GestureDetector(
            onTap: () => bloc.add(const StressLayerToggled()),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GlassPanel(
                width: 224,
                padding: const EdgeInsets.all(10),
                radius: radii.lgBorder,
                decoration: BoxDecoration(
                  color: AppPalette.a(AppPalette.chromePanel, 0.90),
                  borderRadius: radii.lgBorder,
                  border: Border.all(
                    color: state.stressShaderActive
                        ? AppPalette.primaryContainer
                        : AppPalette.glassStroke,
                  ),
                  boxShadow: context.shadows.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            l10n.stressScaleTitle.toUpperCase(),
                            overflow: TextOverflow.ellipsis,
                            style: type.mono10Bold
                                .copyWith(color: AppPalette.outline),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const StatusDot(
                              tone: StatusTone.occupied,
                              size: 6,
                              pulse: true,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              l10n.vonMisesLabel,
                              style: type.mono10.copyWith(
                                color: AppPalette.primaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: const LinearGradient(
                          colors: [
                            AppPalette.primaryContainer,
                            AppPalette.statusWarning,
                            AppPalette.statusOccupied,
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '0 MPa',
                          style: type.mono9.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '110 MPa',
                          style: type.mono9.copyWith(color: AppPalette.outline),
                        ),
                        Text(
                          '220 MPa',
                          style: type.mono9.copyWith(color: AppPalette.outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),

        // Interactive Zoom Engine Controls
        GlassPanel(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          radius: radii.lgBorder,
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.chromePanel, 0.90),
            borderRadius: radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
            boxShadow: context.shadows.xl,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ZoomStepBtn(
                label: '-',
                onTap: () => bloc.add(const CadZoomed(-0.10)),
              ),
              SizedBox(
                width: context.isPhone ? 70 : 96,
                child: NeonSlider(
                  value: (state.cadScale * 100).clamp(35, 250),
                  min: 35,
                  max: 250,
                  height: 4,
                  onChanged: (v) => bloc.add(CadZoomSliderSet(v)),
                ),
              ),
              _ZoomStepBtn(
                label: '+',
                onTap: () => bloc.add(const CadZoomed(0.10)),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  state.scalePercent,
                  textAlign: TextAlign.center,
                  style: type.mono11Bold.copyWith(color: AppPalette.primary),
                ),
              ),
              GestureDetector(
                onTap: () => bloc.add(const CadViewReset()),
                child: const MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: EdgeInsets.all(4),
                    child: Icon(
                      Icons.fit_screen,
                      size: 16,
                      color: AppPalette.outline,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DatumChip extends StatelessWidget {
  const _DatumChip({
    required this.dotColor,
    required this.label,
    required this.sublabel,
    this.trailing,
    this.trailingColor,
  });

  final Color dotColor;
  final String label;
  final String sublabel;
  final String? trailing;
  final Color? trailingColor;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppPalette.chromeInset,
        borderRadius: radii.xsBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusDot(
            tone: dotColor == AppPalette.statusAvailable
                ? StatusTone.available
                : StatusTone.warning,
            size: 6,
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: type.mono10Bold.copyWith(color: AppPalette.onSurface),
          ),
          const SizedBox(width: 4),
          Text(
            sublabel,
            style: type.mono10.copyWith(color: AppPalette.outline),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 5),
            Text(
              trailing!,
              style: type.mono10Bold
                  .copyWith(color: trailingColor ?? AppPalette.onSurface),
            ),
          ],
        ],
      ),
    );
  }
}

class _KerfChip extends StatelessWidget {
  const _KerfChip({
    required this.label,
    required this.active,
    required this.onTap,
    this.dashed = false,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final style = KerfChipStyle.resolve(
      active ? KerfChipState.selected : KerfChipState.idle,
    );
    final type = context.type;
    final radii = context.radii;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          margin: const EdgeInsets.only(right: 2),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: style.background,
            borderRadius: radii.xsBorder,
            border: style.borderColor != null
                ? Border.all(color: style.borderColor!)
                : (dashed ? Border.all(color: AppPalette.glassStroke) : null),
            boxShadow: active
                ? AppShadows.glow(
                    AppPalette.primaryContainer,
                    8,
                    opacity: 0.3,
                  )
                : const [],
          ),
          child: Text(
            label,
            style: (active ? type.mono10Bold : type.mono10)
                .copyWith(color: style.foreground),
          ),
        ),
      ),
    );
  }
}

class _BandTogglePill extends StatelessWidget {
  const _BandTogglePill({
    required this.on,
    required this.label,
    required this.onTap,
  });

  final bool on;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;
    final color = on ? AppPalette.statusWarning : AppPalette.outline;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainer,
            borderRadius: radii.xsBorder,
            border: Border.all(
              color: on ? AppPalette.a(color, 0.4) : AppPalette.glassStroke,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StatusDot(
                tone: on ? StatusTone.warning : StatusTone.neutral,
                size: 6,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: type.mono10Bold.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BarActionBtn extends StatelessWidget {
  const _BarActionBtn({
    required this.icon,
    this.iconColor,
    this.label,
    this.labelColor,
    required this.onTap,
  });

  final IconData icon;
  final Color? iconColor;
  final String? label;
  final Color? labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
          decoration: BoxDecoration(borderRadius: radii.xsBorder),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: iconColor ?? AppPalette.outline),
              if (label != null) ...[
                const SizedBox(width: 4),
                Text(
                  label!,
                  style: type.mono10.copyWith(
                    color: labelColor ?? AppPalette.outline,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HudModeBadge extends StatelessWidget {
  const _HudModeBadge({
    required this.label,
    required this.active,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool active;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;
    final fg = active ? activeColor : AppPalette.outline;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: active
                ? AppPalette.a(activeColor, 0.15)
                : AppPalette.surfaceContainer,
            borderRadius: radii.xsBorder,
            border: Border.all(
              color: active
                  ? AppPalette.a(activeColor, 0.3)
                  : AppPalette.glassStroke,
            ),
          ),
          child: Text(label, style: type.mono10Bold.copyWith(color: fg)),
        ),
      ),
    );
  }
}

class _ZoomStepBtn extends StatelessWidget {
  const _ZoomStepBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          width: 24,
          height: 24,
          child: Center(
            child: Text(
              label,
              style: type.mono12Bold.copyWith(color: AppPalette.outline),
            ),
          ),
        ),
      ),
    );
  }
}
