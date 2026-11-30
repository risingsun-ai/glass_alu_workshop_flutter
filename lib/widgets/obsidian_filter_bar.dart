import 'package:flutter/material.dart';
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

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppPalette.glassFill,
        borderRadius: radii.defaultBorder,
        border: Border.all(color: AppPalette.glassStroke),
      ),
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
                    filled: true,
                    fillColor: AppPalette.surfaceContainerLowest,
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 16,
                      color: AppPalette.outline,
                    ),
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    border: const UnderlineInputBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                      borderSide: BorderSide(color: AppPalette.glassStroke),
                    ),
                    enabledBorder: const UnderlineInputBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                      borderSide: BorderSide(color: AppPalette.glassStroke),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                      borderSide: BorderSide(
                        color: AppPalette.primaryContainer,
                        width: 1.5,
                      ),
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
