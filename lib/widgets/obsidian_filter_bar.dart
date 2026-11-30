import 'package:flutter/material.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/glass_panel.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/widgets/components/neon_button.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_radii.dart';
import 'package:glass_alu_workshop_flutter/theme/app_typography.dart';

/// Reusable search + filter chip + refresh bar for all paginated list screens.
class ObsidianFilterBar extends StatelessWidget {
  const ObsidianFilterBar({
    super.key,
    required this.searchHint,
    required this.onSearchChanged,
    this.filterChips = const [],
    this.trailingActions = const [],
    this.onRefresh,
  });

  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final List<Widget> filterChips;
  final List<Widget> trailingActions;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final radii = context.radii;

    return GlassPanel(
      type: GlassPanelType.flat,
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: onSearchChanged,
                  style: type.mono11.copyWith(color: AppPalette.onSurface),
                  decoration: InputDecoration(
                    hintText: searchHint,
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 16,
                      color: AppPalette.outline,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: radii.xsBorder,
                      borderSide:
                          const BorderSide(color: AppPalette.glassStroke),
                    ),
                  ),
                ),
              ),
              if (onRefresh != null) ...[
                const SizedBox(width: 8),
                NeonButton(
                  label: '',
                  icon: Icons.refresh,
                  dense: true,
                  onPressed: onRefresh,
                ),
              ],
              for (final action in trailingActions) ...[
                const SizedBox(width: 8),
                action,
              ],
            ],
          ),
          if (filterChips.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: filterChips,
            ),
          ],
        ],
      ),
    );
  }
}
