import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/models/optimization_models.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_event.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/bloc/workbench_state.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/controls.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/metric_card.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/status_dot.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/control_styles.dart';

/// Right-hand multi-tab Inspector Telemetry Dock (exact 1:1 HTML clone).
class InspectorDock extends StatelessWidget {
  const InspectorDock({
    super.key,
    this.onCollapse,
  });

  final VoidCallback? onCollapse;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WorkbenchBloc>().state;
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return Container(
      color: AppPalette.a(AppPalette.chromePanel, 0.95),
      child: Column(
        children: [
          // Header + 4-Tab Bar
          Container(
            decoration: const BoxDecoration(
              color: AppPalette.chromeHeader,
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Row(
                    children: [
                      if (onCollapse != null) ...[
                        _DockCollapseButton(onTap: onCollapse!),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          l10n.inspectorTelemetryTitle.toUpperCase(),
                          overflow: TextOverflow.ellipsis,
                          style: type.sans12Bold.copyWith(
                            color: AppPalette.onSurface,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      StatusBadge(
                        label: l10n.cncLiveBadge,
                        tone: StatusTone.available,
                        pulse: true,
                      ),
                    ],
                  ),
                ),
                const GlassDivider(),
                Container(
                  color: AppPalette.chromeSubheader,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      _InspectorTabButton(
                        icon: Icons.terminal,
                        label: l10n.tabGCode,
                        active: state.inspectorTab == InspectorTabs.telemetry,
                        showPingDot: true,
                        onTap: () => bloc.add(
                          const InspectorTabsSwitched(InspectorTabs.telemetry),
                        ),
                      ),
                      _InspectorTabButton(
                        icon: Icons.safety_divider,
                        label: l10n.tabCutTree,
                        active: state.inspectorTab == InspectorTabs.guillotine,
                        onTap: () => bloc.add(
                          const InspectorTabsSwitched(InspectorTabs.guillotine),
                        ),
                      ),
                      _InspectorTabButton(
                        icon: Icons.grid_view,
                        label: l10n.tabPanes,
                        active: state.inspectorTab == InspectorTabs.panes,
                        onTap: () => bloc.add(
                          const InspectorTabsSwitched(InspectorTabs.panes),
                        ),
                      ),
                      _InspectorTabButton(
                        icon: Icons.tune,
                        label: l10n.tabSolver,
                        active: state.inspectorTab == InspectorTabs.solver,
                        onTap: () => bloc.add(
                          const InspectorTabsSwitched(InspectorTabs.solver),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Scrollable Tab Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: switch (state.inspectorTab) {
                InspectorTabs.telemetry => _TelemetryTab(state: state),
                InspectorTabs.guillotine => _CutTreeTab(state: state),
                InspectorTabs.panes => _PanesTab(state: state),
                InspectorTabs.solver => _SolverTab(state: state),
              },
            ),
          ),

          // Pinned Footer Actions
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppPalette.chromeFooter,
              border: Border(top: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NeonButton(
                  label: l10n.actionReNestOptimize,
                  icon: Icons.refresh,
                  variant: NeonButtonVariant.primary,
                  expanded: true,
                  onPressed: state.canOptimize
                      ? () => bloc.add(const OptimizationStarted())
                      : null,
                ),
                const SizedBox(height: 8),
                NeonButton(
                  label: l10n.actionExportInspection,
                  icon: Icons.picture_as_pdf,
                  variant: NeonButtonVariant.ghost,
                  expanded: true,
                  onPressed: () => bloc.add(const ExportDxfRequested()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Vertical collapsed tab (`SOLVER PARAMETERS`) pinned to right edge.
class CollapsedInspectorTab extends StatelessWidget {
  const CollapsedInspectorTab({super.key, required this.onExpand});

  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = context.type;

    return GestureDetector(
      onTap: onExpand,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.chromePanel, 0.95),
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
            border: const Border(
              left: BorderSide(color: AppPalette.glassStroke),
              top: BorderSide(color: AppPalette.glassStroke),
              bottom: BorderSide(color: AppPalette.glassStroke),
            ),
            boxShadow: context.shadows.expandTab,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.chevron_left,
                size: 18,
                color: AppPalette.primaryContainer,
              ),
              const SizedBox(height: 8),
              const Icon(Icons.tune, size: 16, color: AppPalette.outline),
              const SizedBox(height: 8),
              RotatedBox(
                quarterTurns: 1,
                child: Text(
                  l10n.solverParametersVertical,
                  style: type.mono10Bold.copyWith(
                    color: AppPalette.outline,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DockCollapseButton extends StatelessWidget {
  const _DockCollapseButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radii = context.radii;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: radii.xsBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: const Icon(
            Icons.chevron_right,
            size: 15,
            color: AppPalette.outline,
          ),
        ),
      ),
    );
  }
}

class _InspectorTabButton extends StatelessWidget {
  const _InspectorTabButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.showPingDot = false,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool showPingDot;

  @override
  Widget build(BuildContext context) {
    final style = InspectorTabStyle.resolve(
      active ? InspectorTabState.active : InspectorTabState.inactive,
    );
    final type = context.type;
    final radii = context.radii;

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            decoration: BoxDecoration(
              color: style.background,
              borderRadius: radii.xsBorder,
              border: style.borderColor != null
                  ? Border.all(color: style.borderColor!)
                  : null,
              boxShadow: active ? context.shadows.cyanSoft : const [],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: style.foreground),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: type.mono9.copyWith(
                          color: style.foreground,
                          fontWeight:
                              active ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (showPingDot) ...[
                      const SizedBox(width: 3),
                      const StatusDot(
                        tone: StatusTone.available,
                        size: 5,
                        pulse: true,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TelemetryTab extends StatelessWidget {
  const _TelemetryTab({required this.state});
  final WorkbenchState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final radii = context.radii;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: l10n.kpiFeedRate,
                value: '42.5',
                unit: 'm/min',
                icon: Icons.speed,
                tone: StatusTone.cyan,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: l10n.kpiSpindle,
                value: '18,200',
                unit: 'RPM',
                icon: Icons.rotate_right,
                tone: StatusTone.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: l10n.kpiBedVacuum,
                value: '-88.4',
                unit: 'kPa',
                icon: Icons.air,
                tone: StatusTone.available,
                valueColor: AppPalette.statusAvailable,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: l10n.kpiWaterjetPressure,
                value: '3,850',
                unit: 'PSI',
                icon: Icons.water_drop_outlined,
                tone: StatusTone.cyan,
                valueColor: AppPalette.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        WearMeter(
          label: l10n.diamondWheelWear,
          valueText: '14.2% (180h / 1200h)',
          fraction: 0.142,
          tint: AppPalette.statusWarning,
        ),
        const SizedBox(height: 12),
        if (state.activeSheet != null) ...[
          _GcodePlaybackBar(state: state),
          const SizedBox(height: 8),
          TerminalBlock(
            header: l10n.gcodeBufferTitle,
            statusLabel:
                '${state.activeGcodeLines.length} LINES • ${l10n.dncBaudLabel}',
            lines: state.activeGcodeLines.isEmpty
                ? const [
                    TerminalLineData(
                      command: 'IDLE',
                      params: 'No G-code generated for this sheet',
                    ),
                  ]
                : [
                    for (var i = 0; i < state.activeGcodeLines.length; i++)
                      TerminalLineData(
                        command: state.activeGcodeLines[i].command,
                        params: state.activeGcodeLines[i].params,
                        comment: i == state.gcodeLineIndex
                            ? '[EXEC]'
                            : state.activeGcodeLines[i].comment,
                        commandColor: i == state.gcodeLineIndex
                            ? AppPalette.primaryContainer
                            : null,
                        isActive: i == state.gcodeLineIndex,
                      ),
                  ],
          ),
        ] else
          TerminalBlock(
            header: l10n.gcodeBufferTitle,
            statusLabel: l10n.dncBaudLabel,
            lines: const [
              TerminalLineData(
                command: 'N139',
                params: 'G00 Z15.000 F60000',
              ),
              TerminalLineData(
                command: 'N140',
                params: 'G00 X720.00 Y1180.00',
              ),
              TerminalLineData(
                command: 'N141',
                params: 'G01 Z-0.120 F1200 M08',
              ),
              TerminalLineData(
                command: 'N142',
                params: 'G01 X742.4 Y1180.0 F42500',
                comment: '[EXEC]',
                commandColor: AppPalette.primaryContainer,
                isActive: true,
              ),
              TerminalLineData(
                command: 'N143',
                params: 'G01 X1180.00 Y1180.00 F42500',
              ),
              TerminalLineData(
                command: 'N144',
                params: 'G00 Z15.000',
              ),
              TerminalLineData(
                command: 'N145',
                params: 'G00 X1180.00 Y0.00',
              ),
              TerminalLineData(
                command: 'N146',
                params: 'M09',
                comment: '(COOLANT VAC STOP)',
              ),
            ],
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.only(top: 8),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppPalette.glassStroke)),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SmallActionBtn(
                  icon: Icons.pause,
                  label: l10n.actionFeedHold,
                  color: AppPalette.statusWarning,
                  radius: radii.xsBorder,
                  onTap: () => bloc.add(const FeedHoldRequested()),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _SmallActionBtn(
                  icon: Icons.lock_outline,
                  label: l10n.actionLockKerf,
                  color: AppPalette.primaryContainer,
                  radius: radii.xsBorder,
                  onTap: () => bloc.add(const KerfBandToggled()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SmallActionBtn extends StatelessWidget {
  const _SmallActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.radius,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final BorderRadius radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
          decoration: BoxDecoration(
            color: AppPalette.surfaceContainer,
            borderRadius: radius,
            border: Border.all(color: AppPalette.a(color, 0.4)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: type.mono10Bold.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GcodePlaybackBar extends StatelessWidget {
  const _GcodePlaybackBar({required this.state});
  final WorkbenchState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final type = context.type;
    final radii = context.radii;
    final lines = state.activeGcodeLines;
    final total = lines.length;
    final current = total == 0 ? 0 : (state.gcodeLineIndex + 1).clamp(1, total);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: AppPalette.chromeCard,
        borderRadius: radii.lgBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(Icons.skip_previous, size: 16),
            color: AppPalette.onSurface,
            onPressed: total > 0 && state.gcodeLineIndex > 0
                ? () => bloc.add(GcodeLineSelected(state.gcodeLineIndex - 1))
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: Icon(
              state.isGcodePlaying ? Icons.pause : Icons.play_arrow,
              size: 16,
            ),
            color: AppPalette.primaryContainer,
            onPressed: total > 0
                ? () => bloc.add(const GcodePlaybackToggled())
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(Icons.skip_next, size: 16),
            color: AppPalette.onSurface,
            onPressed: total > 0 && state.gcodeLineIndex < total - 1
                ? () => bloc.add(GcodeLineSelected(state.gcodeLineIndex + 1))
                : null,
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
            icon: const Icon(Icons.replay, size: 15),
            color: AppPalette.outline,
            onPressed: total > 0
                ? () => bloc.add(const GcodePlaybackReset())
                : null,
          ),
          const Spacer(),
          Text(
            'LINE $current / $total',
            style: type.mono10Bold.copyWith(color: AppPalette.primaryContainer),
          ),
        ],
      ),
    );
  }
}

class _CutTreeTab extends StatelessWidget {
  const _CutTreeTab({required this.state});
  final WorkbenchState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final sheet = state.activeSheet;

    if (sheet != null) {
      final s1Cuts = sheet.orderedCutLines
          .where((c) => c.stage == CutStage.stage1VerticalRip)
          .toList();
      final s2Cuts = sheet.orderedCutLines
          .where((c) => c.stage == CutStage.stage2HorizontalCrosscut)
          .toList();
      final s3Cuts = sheet.orderedCutLines
          .where((c) => c.stage == CutStage.stage3VerticalSubcut)
          .toList();
      final s4Cuts = sheet.orderedCutLines
          .where((c) => c.stage == CutStage.stage4HorizontalTrim)
          .toList();

      String coordFor(List<CutLineModel> cuts, String axis) {
        if (cuts.isEmpty) return 'None';
        if (cuts.length == 1) {
          final v = axis == 'X' ? cuts.first.x1Mm : cuts.first.y1Mm;
          return '$axis = ${v.toStringAsFixed(0)} mm';
        }
        return '${cuts.length} cuts';
      }

      final activeCount = state.visibleCutCount;
      final totalCuts = sheet.orderedCutLines.length;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.account_tree,
                  size: 15,
                  color: AppPalette.primaryContainer,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    state.isCutPlaying
                        ? 'Playing Cut $activeCount / $totalCuts'
                        : l10n.cutTreeActiveStage,
                    overflow: TextOverflow.ellipsis,
                    style: type.mono11Bold.copyWith(color: AppPalette.onSurface),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => bloc.add(const CutPlaybackToggled()),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppPalette.surfaceContainer,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppPalette.a(AppPalette.primaryContainer, 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            state.isCutPlaying ? Icons.pause : Icons.play_circle_outline,
                            size: 12,
                            color: AppPalette.primaryContainer,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            state.isCutPlaying ? 'Pause' : 'Play Cuts ($totalCuts)',
                            style: type.mono10
                                .copyWith(color: AppPalette.primaryContainer),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _StageCard(
            title: AppLocalizations.of(context).optStage1Rip,
            coord: coordFor(s1Cuts, 'X'),
            description:
                'Through-cut vertical rip across ${sheet.guillotineTree.length} strip(s) separating ${sheet.reusableOffcuts.length} offcut(s) and primary nest.',
            meta:
                'Kerf: ${state.activeKerfWidth.toStringAsFixed(3)}mm • ${s1Cuts.length} vertical rip(s)',
            statusLabel: state.visibleCutCount > 0 &&
                    state.cutStageFilter == CutStage.stage1VerticalRip
                ? 'ACTIVE CUT'
                : (s1Cuts.isNotEmpty ? 'READY' : 'NONE'),
            accent: AppPalette.statusWarning,
            isHighlighted: state.visibleCutCount > 0 &&
                state.cutStageFilter == CutStage.stage1VerticalRip,
            onTap: s1Cuts.isNotEmpty
                ? () => bloc.add(
                      const StageCutsPlayRequested(CutStage.stage1VerticalRip),
                    )
                : null,
          ),
          const SizedBox(height: 10),
          _StageCard(
            title: AppLocalizations.of(context).optStage2Crosscut,
            coord: coordFor(s2Cuts, 'Y'),
            description:
                'Full horizontal score bisecting ${sheet.placedParts.length} nested pane(s) into orthogonal blocks.',
            meta: 'Pressure: 3,850 PSI • ${s2Cuts.length} horizontal cut(s)',
            statusLabel: state.visibleCutCount > 0 &&
                    state.cutStageFilter == CutStage.stage2HorizontalCrosscut
                ? 'ACTIVE CUT'
                : (s2Cuts.isNotEmpty ? 'READY' : 'NONE'),
            accent: AppPalette.primaryContainer,
            isHighlighted: state.visibleCutCount > 0 &&
                state.cutStageFilter == CutStage.stage2HorizontalCrosscut,
            onTap: s2Cuts.isNotEmpty
                ? () => bloc.add(
                      const StageCutsPlayRequested(
                        CutStage.stage2HorizontalCrosscut,
                      ),
                    )
                : null,
          ),
          const SizedBox(height: 10),
          _StageCard(
            title: AppLocalizations.of(context).optStage3Subcut,
            coord: coordFor(s3Cuts, 'X'),
            description:
                'Perpendicular vertical bisect separating individual pane units in active blocks.',
            meta: 'Sheet #${sheet.sequenceNum} • ${s3Cuts.length} vertical subcut(s)',
            statusLabel: state.visibleCutCount > 0 &&
                    state.cutStageFilter == CutStage.stage3VerticalSubcut
                ? 'ACTIVE CUT'
                : (s3Cuts.isNotEmpty ? 'READY' : 'NONE'),
            accent: AppPalette.statusAvailable,
            isHighlighted: state.visibleCutCount > 0 &&
                state.cutStageFilter == CutStage.stage3VerticalSubcut,
            onTap: s3Cuts.isNotEmpty
                ? () => bloc.add(
                      const StageCutsPlayRequested(CutStage.stage3VerticalSubcut),
                    )
                : null,
          ),
          const SizedBox(height: 10),
          _StageCard(
            title: AppLocalizations.of(context).optStage4Trim,
            coord: s4Cuts.isEmpty ? 'Border / Cullet' : coordFor(s4Cuts, 'Y'),
            description:
                'Residual border break trims routed to cullet salvage (${(100 - sheet.utilizationPct).toStringAsFixed(1)}% scrap).',
            meta: 'Auto Snap Bar Discharge • ${s4Cuts.length} trim(s)',
            statusLabel: state.visibleCutCount > 0 &&
                    state.cutStageFilter == CutStage.stage4HorizontalTrim
                ? 'ACTIVE CUT'
                : (s4Cuts.isNotEmpty ? 'READY' : 'QUEUED / NEXT STAGE'),
            accent: AppPalette.primary,
            isHighlighted: state.visibleCutCount > 0 &&
                state.cutStageFilter == CutStage.stage4HorizontalTrim,
            onTap: s4Cuts.isNotEmpty
                ? () => bloc.add(
                      const StageCutsPlayRequested(CutStage.stage4HorizontalTrim),
                    )
                : null,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_tree,
                size: 15,
                color: AppPalette.primaryContainer,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.cutTreeActiveStage,
                  overflow: TextOverflow.ellipsis,
                  style: type.mono11Bold.copyWith(color: AppPalette.onSurface),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => bloc.add(const GuillotineStageCycled()),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppPalette.surfaceContainer,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: AppPalette.a(AppPalette.primaryContainer, 0.3),
                      ),
                    ),
                    child: Text(
                      l10n.cycleStageButton,
                      style: type.mono10
                          .copyWith(color: AppPalette.primaryContainer),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _StageCard(
          title: 'STAGE 1: Primary Rip Cut',
          coord: 'X = 2360 mm',
          description:
              'Through-cut separating Remnant #REM-410 (1420×940mm) from active nest cluster.',
          meta: 'Kerf: ${state.activeKerfWidth.toStringAsFixed(3)}mm • Speed: 42.5 m/min',
          statusLabel: 'COMPLETED',
          accent: AppPalette.statusAvailable,
          isHighlighted: state.guillotineStage == 1,
        ),
        const SizedBox(height: 10),
        _StageCard(
          title: 'STAGE 2: Horizontal Crosscut',
          coord: 'Y = 1480 mm',
          description:
              'Full horizontal score bisecting Row A (PANE_A1, PANE_A2) and Row B (PANE_B1, PANE_B2).',
          meta: 'Pressure: 3,850 PSI • ASTM b_min: 92mm',
          statusLabel: 'COMPLETED',
          accent: AppPalette.statusAvailable,
          isHighlighted: state.guillotineStage == 2,
        ),
        const SizedBox(height: 10),
        _StageCard(
          title: 'STAGE 3: Vertical Subcut',
          coord: 'X = 1180 mm',
          description:
              'Perpendicular vertical bisect separates individual pane units (PANE_A1 & PANE_A2) in active row.',
          meta: 'Stream: N142 G01 X742.4 Y1180.0 • 45%',
          statusLabel: 'ACTIVE CUT',
          accent: AppPalette.primaryContainer,
          isHighlighted: state.guillotineStage == 3 || state.guillotineStage == 0,
        ),
        const SizedBox(height: 10),
        const _StageCard(
          title: 'STAGE 4: Perimeter Trim & Breakout',
          coord: 'Border / Cullet',
          description:
              'Residual border break trims routed directly to cullet salvage chute (2.8% Cullet Scrap).',
          meta: 'Auto Snap Bar Discharge',
          statusLabel: 'QUEUED / NEXT STAGE',
          accent: AppPalette.outline,
        ),
      ],
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.title,
    required this.coord,
    required this.description,
    required this.meta,
    required this.statusLabel,
    required this.accent,
    this.isHighlighted = false,
    this.onTap,
  });

  final String title;
  final String coord;
  final String description;
  final String meta;
  final String statusLabel;
  final Color accent;
  final bool isHighlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: onTap != null ? SystemMouseCursors.click : MouseCursor.defer,
        child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.chromeCard,
        borderRadius: radii.lgBorder,
        border: Border.all(
          color: isHighlighted ? accent : AppPalette.a(accent, 0.45),
        ),
        boxShadow: isHighlighted
            ? AppShadows.glow(accent, 14, opacity: 0.28)
            : const [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: type.mono11Bold.copyWith(color: accent),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: AppPalette.a(accent, 0.15),
                  borderRadius: radii.xsBorder,
                  border: Border.all(color: AppPalette.a(accent, 0.4)),
                ),
                child: Text(
                  coord,
                  style: type.mono10Bold.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: type.mono10.copyWith(color: AppPalette.outline, height: 1.4),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    meta,
                    overflow: TextOverflow.ellipsis,
                    style: type.mono9.copyWith(color: AppPalette.outline),
                  ),
                ),
                Text(
                  statusLabel,
                  style: type.mono9.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    ),
    );
  }
}

class _PanesTab extends StatelessWidget {
  const _PanesTab({required this.state});
  final WorkbenchState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final sheet = state.activeSheet;

    if (sheet != null) {
      final totalAreaM2 = sheet.placedParts.fold<double>(
        0.0,
        (sum, p) => sum + (p.widthMm * p.heightMm) / 1000000.0,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.only(bottom: 6),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${sheet.placedParts.length} PARTS • ${sheet.reusableOffcuts.length} OFFCUTS',
                  style: type.sans12.copyWith(color: AppPalette.outline),
                ),
                Text(
                  '${totalAreaM2.toStringAsFixed(2)} m²',
                  style: type.mono10.copyWith(color: AppPalette.primaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          for (final part in sheet.placedParts) ...[
            _PaneRowCard(
              title:
                  '${part.partId} (${part.widthMm.toStringAsFixed(0)}×${part.heightMm.toStringAsFixed(0)})${part.rotated ? ' [90°]' : ''}',
              subtitle:
                  '(${part.xMm.toStringAsFixed(0)}, ${part.yMm.toStringAsFixed(0)}) mm • S${part.stage1StripIdx + 1}→B${part.stage2BlockIdx + 1}',
              accent: state.selectedPane == part.partId
                  ? AppPalette.primaryContainer
                  : AppPalette.statusAvailable,
              selected: state.selectedPane == part.partId,
              trailing: const Icon(
                Icons.check_circle,
                size: 16,
                color: AppPalette.statusAvailable,
              ),
              onTap: () {
                bloc.add(const OffcutSelected(null));
                bloc.add(PaneSelected(part.partId));
              },
            ),
            const SizedBox(height: 8),
          ],
          for (var i = 0; i < sheet.reusableOffcuts.length; i++) ...[
            _PaneRowCard(
              title:
                  'OFFCUT #${i + 1} (${sheet.reusableOffcuts[i].widthMm.toStringAsFixed(0)}×${sheet.reusableOffcuts[i].heightMm.toStringAsFixed(0)})',
              subtitle:
                  '${sheet.reusableOffcuts[i].areaM2.toStringAsFixed(3)} m² • (${sheet.reusableOffcuts[i].xMm.toStringAsFixed(0)}, ${sheet.reusableOffcuts[i].yMm.toStringAsFixed(0)}) mm',
              accent: AppPalette.statusAvailable,
              selected: state.selectedOffcut == sheet.reusableOffcuts[i],
              trailing: const Icon(
                Icons.inventory_2_outlined,
                size: 16,
                color: AppPalette.statusAvailable,
              ),
              onTap: () => bloc.add(OffcutSelected(sheet.reusableOffcuts[i])),
            ),
            const SizedBox(height: 8),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.only(bottom: 6),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppPalette.glassStroke)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.panesListHeader,
                style: type.sans12.copyWith(color: AppPalette.outline),
              ),
              Text(
                l10n.panesTotalArea,
                style: type.mono10.copyWith(color: AppPalette.primaryContainer),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        _PaneRowCard(
          title: 'PANE_A1 (1180×1480)',
          subtitle: '1.746 m² • Finished (01m 42s)',
          accent: AppPalette.statusAvailable,
          selected: state.selectedPane == 'PANE_A1',
          trailing: const Icon(
            Icons.check_circle,
            size: 18,
            color: AppPalette.statusAvailable,
          ),
          onTap: () => bloc.add(const PaneSelected('PANE_A1')),
        ),
        const SizedBox(height: 8),
        _PaneRowCard(
          title: 'PANE_A2 (1180×1480)',
          subtitle: '1.746 m² • Cutting 65% (Active)',
          accent: AppPalette.primaryContainer,
          selected: state.selectedPane == 'PANE_A2',
          trailing: const ChipBadge(
            label: 'IN PROGRESS',
            tone: StatusTone.cyan,
            selected: true,
          ),
          onTap: () => bloc.add(const PaneSelected('PANE_A2')),
        ),
        const SizedBox(height: 8),
        _PaneRowCard(
          title: 'PANE_B1 (1180×1480)',
          subtitle: '1.746 m² • Queued #2',
          accent: AppPalette.outline,
          selected: state.selectedPane == 'PANE_B1',
          trailing: const ChipBadge(label: 'QUEUED', tone: StatusTone.neutral),
          onTap: () => bloc.add(const PaneSelected('PANE_B1')),
        ),
        const SizedBox(height: 8),
        _PaneRowCard(
          title: 'PANE_B2 (1180×1480)',
          subtitle: '1.746 m² • Queued #3',
          accent: AppPalette.outline,
          selected: state.selectedPane == 'PANE_B2',
          trailing: const ChipBadge(label: 'QUEUED', tone: StatusTone.neutral),
          onTap: () => bloc.add(const PaneSelected('PANE_B2')),
        ),
        const SizedBox(height: 8),
        _PaneRowCard(
          title: '#REM-410 Stock Off-Cut',
          subtitle: '1420×940 mm • Grade AAA Salvage',
          accent: AppPalette.statusAvailable,
          selected: state.selectedPane == 'REM_410',
          trailing: const Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: AppPalette.statusAvailable,
          ),
          onTap: () => bloc.add(const PaneSelected('REM_410')),
        ),
      ],
    );
  }
}

class _PaneRowCard extends StatelessWidget {
  const _PaneRowCard({
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.selected,
    required this.trailing,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Color accent;
  final bool selected;
  final Widget trailing;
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
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppPalette.chromeCard,
            borderRadius: radii.lgBorder,
            border: Border.all(
              color: selected
                  ? AppPalette.primaryContainer
                  : AppPalette.a(accent, 0.4),
            ),
            boxShadow: selected
                ? AppShadows.glow(AppPalette.primaryContainer, 12, opacity: 0.25)
                : const [],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: type.mono11Bold.copyWith(color: accent)),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _SolverTab extends StatelessWidget {
  const _SolverTab({required this.state});
  final WorkbenchState state;

  static const _materials = [
    '6mm Clear Float (E=70 GPa, ν=0.22, ρ=2500 kg/m³)',
    'Aluminum 6061-T6 (E=68.9 GPa, ν=0.33, ρ=2700 kg/m³)',
    '8mm Low-Iron Starphire (E=72 GPa, ν=0.22)',
    '10mm Laminated PVB Glass (E=68 GPa, ν=0.24)',
    '12mm Toughened Structural Float (E=74 GPa, ν=0.21)',
  ];

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WorkbenchBloc>();
    final l10n = AppLocalizations.of(context);
    final type = context.type;
    final radii = context.radii;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppPalette.chromeCard,
            borderRadius: radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.solverTargetVolume,
                      style: type.sans12Semi
                          .copyWith(color: AppPalette.onSurface),
                    ),
                  ),
                  ChipBadge(
                    label: '${state.volume.round()}%',
                    tone: StatusTone.cyan,
                    selected: true,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              NeonSlider(
                value: state.volume,
                min: 10,
                max: 80,
                onChanged: (v) => bloc.add(VolumeChanged(v)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '10% (Dense)',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                  Text(
                    '45%',
                    style: type.mono10Bold.copyWith(color: AppPalette.primary),
                  ),
                  Text(
                    '80% (Porous)',
                    style: type.mono10.copyWith(color: AppPalette.outline),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: l10n.solverFilterRadius,
                value: '1.80',
                unit: 'mm',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: l10n.solverPenaltyPower,
                value: '3.00',
                unit: '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: l10n.solverMeshElements,
                value: '42,800',
                unit: 'Q4',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetricCard(
                label: l10n.solverComplianceRem,
                value: '02m 45s',
                unit: '',
                tone: StatusTone.available,
                valueColor: AppPalette.statusAvailable,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppPalette.chromeCard,
            borderRadius: radii.lgBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.solverIterations,
                      overflow: TextOverflow.ellipsis,
                      style: type.sans12Semi
                          .copyWith(color: AppPalette.onSurface),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    state.solverIterLabel,
                    style: type.mono11.copyWith(color: AppPalette.outline),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              NeonProgressBar(
                value: state.solverProgress,
                height: 8,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.solverEquilibriumMet,
                      overflow: TextOverflow.ellipsis,
                      style: type.sans11.copyWith(color: AppPalette.outline),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const StatusDot(
                        tone: StatusTone.available,
                        size: 6,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ΔC < 0.001',
                        style: type.mono11Bold
                            .copyWith(color: AppPalette.statusAvailable),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          l10n.constitutiveMaterial,
          style: type.sans12Semi.copyWith(color: AppPalette.onSurface),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _materials.contains(state.constitutiveMaterial)
              ? state.constitutiveMaterial
              : _materials.first,
          isExpanded: true,
          dropdownColor: AppPalette.chromeCard,
          style: type.mono11.copyWith(color: AppPalette.onSurface),
          items: [
            for (final m in _materials)
              DropdownMenuItem(
                value: m,
                child: Text(m, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            if (v != null) bloc.add(ConstitutiveMaterialChanged(v));
          },
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppPalette.a(AppPalette.surfaceContainer, 0.6),
            borderRadius: radii.xsBorder,
            border: Border.all(color: AppPalette.glassStroke),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      l10n.astmFeasibility,
                      overflow: TextOverflow.ellipsis,
                      style: type.mono10.copyWith(color: AppPalette.outline),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '100% PASS',
                    style: type.mono10Bold
                        .copyWith(color: AppPalette.statusAvailable),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'b_min Breakout Threshold: 75.0mm | Residual: 140mm',
                style: type.mono10.copyWith(color: AppPalette.outline),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
