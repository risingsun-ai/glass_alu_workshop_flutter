import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_durations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_shadows.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Semantic status of a [StatusDot] / [Badge] — maps to the source's three
/// status colors (`status-available` / `status-warning` / `status-occupied`)
/// plus the cyan "live" accent.
enum StatusTone { available, warning, occupied, cyan, neutral }

/// Resolves a [StatusTone] to its palette color + glow recipe.
extension StatusToneX on StatusTone {
  Color get color => switch (this) {
    StatusTone.available => AppPalette.statusAvailable,
    StatusTone.warning => AppPalette.statusWarning,
    StatusTone.occupied => AppPalette.statusOccupied,
    StatusTone.cyan => AppPalette.primaryContainer,
    StatusTone.neutral => AppPalette.outline,
  };

  /// `shadow-[0_0_6px_<color>]` — the dot glow.
  List<BoxShadow> get dotGlow => switch (this) {
    StatusTone.neutral => const [],
    _ => AppShadows.glow(color, 6),
  };
}

/// Pulsing LED dot — `w-1.5 h-1.5 rounded-full bg-<tone> shadow-[0_0_6px_…]`
/// with `animate-pulse` when [pulse] is true.
class StatusDot extends StatefulWidget {
  const StatusDot({
    super.key,
    this.tone = StatusTone.available,
    this.size = 6,
    this.pulse = false,
    this.glow = true,
  });

  final StatusTone tone;
  final double size;
  final bool pulse;
  final bool glow;

  @override
  State<StatusDot> createState() => _StatusDotState();
}

class _StatusDotState extends State<StatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000), // animate-pulse 2s cycle
  );

  @override
  void initState() {
    super.initState();
    if (widget.pulse) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(StatusDot old) {
    super.didUpdateWidget(old);
    if (widget.pulse && !old.pulse) {
      _controller.repeat(reverse: true);
    } else if (!widget.pulse && old.pulse) {
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dot = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        color: widget.tone.color,
        shape: BoxShape.circle,
        boxShadow: widget.glow ? widget.tone.dotGlow : const [],
      ),
    );

    if (!widget.pulse) return dot;

    return FadeTransition(
      opacity: Tween<double>(
        begin: 1,
        end: 0.35,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut)),
      child: dot,
    );
  }
}

/// Pill badge — `rounded-full border px-1.5 py-0.5 font-mono text-[9px]`.
/// Used for status chips (`ON`/`OFF`, `LIVE`, `65%`…).
///
/// Named [StatusBadge] to avoid colliding with Material's `Badge`.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.neutral,
    this.filled = false,
    this.pulse = false,
    this.leading,
  });

  final String label;
  final StatusTone tone;
  final bool filled;
  final bool pulse;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    final type = context.type;

    final background = filled
        ? color
        : AppPalette.a(color, 0.12); // bg-<tone>/12
    final foreground = filled ? AppPalette.onCyan : color;

    final border = filled ? null : Border.all(color: AppPalette.a(color, 0.4));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999), // rounded-full
        border: border,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 4)],
          if (pulse) ...[
            StatusDot(tone: tone, size: 5, pulse: true),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: type.mono9Bold.copyWith(color: foreground, height: 1.2),
          ),
        ],
      ),
    );
  }
}

/// Square/rect chip used in the sub-header (`bg-<tone>/… border … font-mono`).
class ChipBadge extends StatelessWidget {
  const ChipBadge({
    super.key,
    required this.label,
    this.tone = StatusTone.cyan,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final StatusTone tone;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = tone.color;
    final type = context.type;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? AppPalette.a(color, 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? AppPalette.a(color, 0.4) : color,
            width: selected ? 1 : 0,
          ),
        ),
        child: Text(label, style: selected ? type.mono10Bold : type.mono10),
      ),
    );
  }
}

/// `animate-ping` ring behind a live indicator (the expanding halo).
class PingRing extends StatefulWidget {
  const PingRing({
    super.key,
    required this.color,
    this.size = 8,
    this.duration,
  });

  final Color color;
  final double size;
  final Duration? duration;

  @override
  State<PingRing> createState() => _PingRingState();
}

class _PingRingState extends State<PingRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration ?? const Duration(seconds: 1),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color.withValues(alpha: (1 - t) * 0.6),
            border: Border.all(
              color: widget.color.withValues(alpha: 1 - t),
              width: 1,
            ),
          ),
        );
      },
    );
  }
}

/// Shared pulse duration token.
Duration pulseDuration(BuildContext context) => context.durations.pulse;
