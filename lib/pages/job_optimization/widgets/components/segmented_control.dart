import 'package:flutter/material.dart';

import 'package:glass_alu_workshop_flutter/theme/app_icon_spec.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';
import 'package:glass_alu_workshop_flutter/theme/control_styles.dart';

/// Generic segmented control mirroring the source's CAD-mode switch
/// (`bg-[#09090c] rounded p-0.5 flex` with `.seg-btn-active` children).
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.dense = false,
  });

  final List<SegmentedItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final radii = context.radii;

    return Container(
      padding: const EdgeInsets.all(2), // p-0.5
      decoration: BoxDecoration(
        color: AppPalette.segmentBg,
        borderRadius: BorderRadius.circular(radii.lg),
        border: Border.all(color: AppPalette.glassStroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            _SegmentButton<T>(
              item: item,
              active: item.value == selected,
              dense: dense,
              onTap: () => onChanged(item.value),
            ),
        ],
      ),
    );
  }
}

class SegmentedItem<T> {
  const SegmentedItem({required this.value, this.label, this.icon});

  final T value;
  final String? label;
  final IconData? icon;
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.item,
    required this.active,
    required this.onTap,
    required this.dense,
  });

  final SegmentedItem<T> item;
  final bool active;
  final VoidCallback onTap;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final style = SegmentedStyle.resolve(
      active ? SegmentedState.active : SegmentedState.inactive,
    );
    final spec = context.icons;
    final type = context.type;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: dense
            ? const EdgeInsets.symmetric(horizontal: 6, vertical: 3)
            : const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: style.background ?? Colors.transparent,
          borderRadius: BorderRadius.circular(4),
          boxShadow: active ? style.shadows : const [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.icon != null)
              Icon(
                item.icon,
                size: 13,
                color: style.foreground,
                fill: spec.fill,
                weight: spec.weight,
                grade: spec.grade,
                opticalSize: spec.opticalSize,
              ),
            if (item.icon != null && item.label != null)
              const SizedBox(width: 4),
            if (item.label != null)
              Text(
                item.label!,
                style: (active ? type.mono10Bold : type.mono10).copyWith(
                  color: style.foreground,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Underline tab row — mirrors the source's `flex-wrap` sub-header so tabs
/// wrap instead of overflowing on narrow widths.
class TabRow extends StatelessWidget {
  const TabRow({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 0,
      runSpacing: 0,
      children: [
        for (var i = 0; i < tabs.length; i++)
          NavTabButton(
            label: tabs[i],
            active: i == selected,
            onTap: () => onChanged(i),
          ),
      ],
    );
  }
}

/// Sub-header underline tab — `border-b-2 border-primary-container` when
/// active (NavTabStyle).
class NavTabButton extends StatelessWidget {
  const NavTabButton({
    super.key,
    required this.label,
    required this.active,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final style = NavTabStyle.resolve(
      active ? NavTabState.active : NavTabState.inactive,
    );
    final spec = context.icons;
    final type = context.type;

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: style.background,
          border: Border(
            bottom: BorderSide(color: style.borderColor, width: 2),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 13,
                color: style.foreground,
                fill: spec.fill,
                weight: spec.weight,
                grade: spec.grade,
                opticalSize: spec.opticalSize,
              ),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: (active ? type.mono12Semi : type.mono12).copyWith(
                color: style.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
